import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/post_model.dart';

abstract interface class PostRemoteDataSource {
  Stream<List<PostModel>> watchPosts({required int limit});
  Stream<PostModel?> watchPost(String postId);
  Stream<List<PostModel>> watchUserPosts(String uid);
  String newPostId();
  Future<void> createPost({
    required String postId,
    required Map<String, dynamic> data,
  });
  Stream<bool> watchIsLiked({required String postId, required String uid});
  Future<void> setLike({
    required String postId,
    required String uid,
    required bool liked,
  });
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  PostRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  DocumentReference<Map<String, dynamic>> _likeRef(String postId, String uid) =>
      _posts.doc(postId).collection('likes').doc(uid);

  @override
  Stream<List<PostModel>> watchPosts({required int limit}) {
    return _posts
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(PostModel.fromFirestore).toList());
  }

  @override
  Stream<PostModel?> watchPost(String postId) => _posts
      .doc(postId)
      .snapshots()
      .map((doc) => doc.exists ? PostModel.fromFirestore(doc) : null);

  /// Sadece eşitlik filtresi: ek bir bileşik index gerektirmez.
  /// Sıralama (en yeni önce) Repository'de yapılır.
  @override
  Stream<List<PostModel>> watchUserPosts(String uid) => _posts
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(PostModel.fromFirestore).toList());

  @override
  String newPostId() => _posts.doc().id;

  @override
  Future<void> createPost({
    required String postId,
    required Map<String, dynamic> data,
  }) => _posts.doc(postId).set(data);

  @override
  Stream<bool> watchIsLiked({required String postId, required String uid}) =>
      _likeRef(postId, uid).snapshots().map((doc) => doc.exists);

  /// Beğeni belgesi ve sayaç TEK transaction'da değişir; Rules ikisinin
  /// birlikte değiştiğini (existsAfter / getAfter) kontrol eder.
  @override
  Future<void> setLike({
    required String postId,
    required String uid,
    required bool liked,
  }) => _firestore.runTransaction<void>((transaction) async {
    final likeRef = _likeRef(postId, uid);
    final likeSnapshot = await transaction.get(likeRef);
    if (likeSnapshot.exists == liked) return; // zaten istenen durumda

    transaction.update(_posts.doc(postId), {
      'likeCount': FieldValue.increment(liked ? 1 : -1),
    });
    if (liked) {
      transaction.set(likeRef, {'createdAt': FieldValue.serverTimestamp()});
    } else {
      transaction.delete(likeRef);
    }
  });
}

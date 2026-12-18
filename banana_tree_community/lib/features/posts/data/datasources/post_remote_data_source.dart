import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/post_model.dart';

abstract interface class PostRemoteDataSource {
  Stream<List<PostModel>> watchPosts({required int limit});
  String newPostId();
  Future<void> createPost({
    required String postId,
    required Map<String, dynamic> data,
  });
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  PostRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  @override
  Stream<List<PostModel>> watchPosts({required int limit}) {
    return _posts
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(PostModel.fromFirestore).toList());
  }

  @override
  String newPostId() => _posts.doc().id;

  @override
  Future<void> createPost({
    required String postId,
    required Map<String, dynamic> data,
  }) => _posts.doc(postId).set(data);
}

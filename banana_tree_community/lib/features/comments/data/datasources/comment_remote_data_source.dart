import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/comment_model.dart';

abstract interface class CommentRemoteDataSource {
  Stream<List<CommentModel>> watchComments(String postId, {required int limit});
  Future<void> addComment(String postId, Map<String, dynamic> data);
}

class CommentRemoteDataSourceImpl implements CommentRemoteDataSource {
  CommentRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _comments(String postId) =>
      _firestore.collection('posts').doc(postId).collection('comments');

  @override
  Stream<List<CommentModel>> watchComments(
    String postId, {
    required int limit,
  }) {
    return _comments(postId)
        .orderBy('createdAt') // eskiden yeniye
        .limitToLast(limit) // ...ama sadece en yeni [limit] tanesi
        .snapshots()
        .map((s) => s.docs.map(CommentModel.fromFirestore).toList());
  }

  @override
  Future<void> addComment(String postId, Map<String, dynamic> data) =>
      _comments(postId).add(data);
}

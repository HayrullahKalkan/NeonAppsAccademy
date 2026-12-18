import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/comment.dart';

class CommentModel extends Comment {
  const CommentModel({
    required super.id,
    required super.authorId,
    required super.authorUsername,
    required super.text,
    super.createdAt,
  });

  factory CommentModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const {};
    return CommentModel(
      id: doc.id,
      authorId: data['userId'] as String? ?? '',
      authorUsername: data['username'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> newCommentDocument({
    required String userId,
    required String username,
    required String text,
  }) => {
    'userId': userId,
    'username': username,
    'text': text,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.authorId,
    required super.authorUsername,
    required super.imageUrl,
    required super.description,
    super.createdAt,
  });

  /// M6'da feed'i okurken kullanacağız.
  factory PostModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return PostModel(
      id: doc.id,
      authorId: data['userId'] as String? ?? '',
      authorUsername: data['username'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      description: data['description'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> newPostDocument({
    required String userId,
    required String username,
    required String imageUrl,
    required String description,
  }) => {
    'userId': userId,
    'username': username,
    'imageUrl': imageUrl,
    'description': description,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

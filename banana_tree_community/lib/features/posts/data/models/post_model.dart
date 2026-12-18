import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.authorId,
    required super.authorUsername,
    required super.imageUrl,
    required super.description,
    super.authorPhotoUrl,
    super.likeCount,
    super.createdAt,
  });

  factory PostModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return PostModel(
      id: doc.id,
      authorId: data['userId'] as String? ?? '',
      authorUsername: data['username'] as String? ?? '',
      authorPhotoUrl: data['authorPhotoUrl'] as String?,
      imageUrl: data['imageUrl'] as String? ?? '',
      description: data['description'] as String? ?? '',
      // Eski gönderilerde alan yok: geriye dönük uyumluluk için 0.
      likeCount: (data['likeCount'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> newPostDocument({
    required String userId,
    required String username,
    required String? authorPhotoUrl,
    required String imageUrl,
    required String description,
  }) => {
    'userId': userId,
    'username': username,
    'authorPhotoUrl': authorPhotoUrl,
    'imageUrl': imageUrl,
    'description': description,
    'likeCount': 0,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

import 'package:equatable/equatable.dart';

class Post extends Equatable {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    required this.imageUrl,
    required this.description,
    this.authorPhotoUrl,
    this.likeCount = 0,
    this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorUsername;

  /// Gönderi oluşturulduğu andaki profil fotoğrafı (eski gönderilerde null).
  final String? authorPhotoUrl;

  final String imageUrl;
  final String description;

  /// Firestore'da sayaç olarak tutulur; Rules sadece ±1 değişime izin verir.
  final int likeCount;

  /// Sunucu saati yazılana kadar kısa bir süre null olabilir.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    authorId,
    authorUsername,
    authorPhotoUrl,
    imageUrl,
    description,
    likeCount,
    createdAt,
  ];
}

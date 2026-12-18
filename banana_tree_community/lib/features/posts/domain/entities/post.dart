import 'package:equatable/equatable.dart';

class Post extends Equatable {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    required this.imageUrl,
    required this.description,
    this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorUsername;
  final String imageUrl;
  final String description;

  /// Sunucu saati yazılana kadar kısa bir süre null olabilir.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    authorId,
    authorUsername,
    imageUrl,
    description,
    createdAt,
  ];
}

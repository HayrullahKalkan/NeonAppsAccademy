import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  const Comment({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorUsername;
  final String text;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, authorId, authorUsername, text, createdAt];
}

import '../../../auth/domain/entities/app_user.dart';
import '../entities/comment.dart';

abstract interface class CommentRepository {
  Stream<List<Comment>> watchComments(String postId);

  Future<void> addComment({
    required String postId,
    required AppUser author,
    required String text,
  });
}

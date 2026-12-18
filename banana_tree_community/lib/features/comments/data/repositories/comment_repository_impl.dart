import '../../../../core/errors/guard.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/comment_repository.dart';
import '../datasources/comment_remote_data_source.dart';
import '../models/comment_model.dart';

class CommentRepositoryImpl implements CommentRepository {
  const CommentRepositoryImpl(this._remote);
  final CommentRemoteDataSource _remote;

  static const _limit = 100;

  @override
  Stream<List<Comment>> watchComments(String postId) => guardFirebaseStream(
    _remote
        .watchComments(postId, limit: _limit)
        .map<List<Comment>>((models) => models),
  );

  @override
  Future<void> addComment({
    required String postId,
    required AppUser author,
    required String text,
  }) => guardFirebase(
    () => _remote.addComment(
      postId,
      CommentModel.newCommentDocument(
        userId: author.uid,
        username: author.username,
        text: text,
      ),
    ),
  );
}

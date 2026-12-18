import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/comment_repository.dart';
import '../../domain/usecases/add_comment.dart';
import '../../domain/usecases/watch_comments.dart';

part 'comments_state.dart';

class CommentsCubit extends Cubit<CommentsState> {
  CommentsCubit({
    required WatchComments watchComments,
    required AddComment addComment,
    required String postId,
    required AppUser author,
  }) : _watchComments = watchComments,
       _addComment = addComment,
       _postId = postId,
       _author = author,
       super(const CommentsState()) {
    _subscribe();
  }

  factory CommentsCubit.of(
    CommentRepository repository, {
    required String postId,
    required AppUser author,
  }) => CommentsCubit(
    watchComments: WatchComments(repository),
    addComment: AddComment(repository),
    postId: postId,
    author: author,
  );

  final WatchComments _watchComments;
  final AddComment _addComment;
  final String _postId;
  final AppUser _author;
  StreamSubscription<List<Comment>>? _subscription;

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _watchComments(_postId).listen(
      (comments) => emit(
        state.copyWith(status: CommentsStatus.success, comments: comments),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: CommentsStatus.failure,
          message: error is Failure ? error.message : 'Yorumlar yüklenemedi.',
        ),
      ),
    );
  }

  void retry() {
    emit(state.copyWith(status: CommentsStatus.loading));
    _subscribe();
  }

  Future<void> send(String text) async {
    if (state.isSending) return;
    emit(state.copyWith(isSending: true));
    try {
      await _addComment(postId: _postId, author: _author, text: text);
      if (isClosed) return;
      emit(state.copyWith(isSending: false, sentCount: state.sentCount + 1));
    } on Failure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isSending: false, message: e.message));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

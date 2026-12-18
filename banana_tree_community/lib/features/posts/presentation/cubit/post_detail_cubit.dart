import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/watch_post.dart';

enum PostDetailStatus { loading, success, notFound, failure }

class PostDetailState extends Equatable {
  const PostDetailState({
    this.status = PostDetailStatus.loading,
    this.post,
    this.message,
  });

  final PostDetailStatus status;
  final Post? post;
  final String? message;

  @override
  List<Object?> get props => [status, post, message];
}

/// Tek gönderi (bildirimden ya da ızgaradan açılan detay sayfası).
class PostDetailCubit extends Cubit<PostDetailState> {
  PostDetailCubit({required this._watchPost, required this._postId})
    : super(const PostDetailState()) {
    _subscribe();
  }

  factory PostDetailCubit.of(PostRepository repository, String postId) =>
      PostDetailCubit(watchPost: WatchPost(repository), postId: postId);

  final WatchPost _watchPost;
  final String _postId;
  StreamSubscription<Post?>? _subscription;

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _watchPost(_postId).listen(
      (post) {
        if (isClosed) return;
        emit(
          post == null
              ? const PostDetailState(status: PostDetailStatus.notFound)
              : PostDetailState(status: PostDetailStatus.success, post: post),
        );
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(
          PostDetailState(
            status: PostDetailStatus.failure,
            post: state.post,
            message: error is Failure ? error.message : 'Gönderi yüklenemedi.',
          ),
        );
      },
    );
  }

  void retry() {
    emit(const PostDetailState());
    _subscribe();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

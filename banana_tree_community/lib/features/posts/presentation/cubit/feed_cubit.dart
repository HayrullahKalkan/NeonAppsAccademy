import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/watch_posts.dart';

part 'feed_state.dart';

class FeedCubit extends Cubit<FeedState> {
  FeedCubit({required WatchPosts watchPosts})
    : _watchPosts = watchPosts,
      super(const FeedState()) {
    _subscribe();
  }

  factory FeedCubit.of(PostRepository repository) =>
      FeedCubit(watchPosts: WatchPosts(repository));

  final WatchPosts _watchPosts;
  StreamSubscription<List<Post>>? _subscription;

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _watchPosts().listen(
      (posts) => emit(FeedState(status: FeedStatus.success, posts: posts)),
      onError: (Object error) => emit(
        FeedState(
          status: FeedStatus.failure,
          posts: state.posts, // eldeki listeyi kaybetme
          message: error is Failure ? error.message : 'Akış yüklenemedi.',
        ),
      ),
    );
  }

  /// Firestore dinleyicisi hata verdikten sonra kapanır; yeniden abone olmak gerekir.
  void retry() {
    emit(const FeedState());
    _subscribe();
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

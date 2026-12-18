import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/watch_posts.dart';

part 'feed_state.dart';

/// Akış canlı (Firestore snapshots): yeni gönderiler kendiliğinden gelir.
/// Explore ızgarası da aynı Cubit'i kullanır; ikisi aynı veriyi gösteriyor.
class FeedCubit extends Cubit<FeedState> {
  FeedCubit({required this._watchPosts}) : super(const FeedState()) {
    _subscribe();
  }

  factory FeedCubit.of(PostRepository repository) =>
      FeedCubit(watchPosts: WatchPosts(repository));

  final WatchPosts _watchPosts;
  StreamSubscription<List<Post>>? _subscription;

  void _subscribe({void Function()? onFirstEvent}) {
    _subscription?.cancel();
    var first = true;
    void done() {
      if (!first) return;
      first = false;
      onFirstEvent?.call();
    }

    _subscription = _watchPosts().listen(
      (posts) {
        done();
        if (!isClosed) {
          emit(FeedState(status: FeedStatus.success, posts: posts));
        }
      },
      onError: (Object error) {
        done();
        if (isClosed) return;
        emit(
          FeedState(
            status: FeedStatus.failure,
            posts: state.posts, // eldeki listeyi kaybetme
            message: error is Failure ? error.message : 'Akış yüklenemedi.',
          ),
        );
      },
    );
  }

  /// Firestore dinleyicisi hata verdikten sonra kapanır; yeniden abone olmak gerekir.
  void retry() {
    emit(const FeedState());
    _subscribe();
  }

  /// Aşağı çekip yenileme. Akış zaten canlı; bu, dinleyiciyi baştan kurar
  /// (ör. hatadan sonra) ve ilk cevap gelince göstergeyi kapatır.
  Future<void> refresh() {
    final completer = Completer<void>();
    _subscribe(onFirstEvent: completer.complete);
    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {},
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

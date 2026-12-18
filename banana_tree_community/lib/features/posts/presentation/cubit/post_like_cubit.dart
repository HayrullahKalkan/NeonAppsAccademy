import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/set_post_like.dart';
import '../../domain/usecases/watch_post_like.dart';

/// Tek bir gönderinin "beğendim mi" durumu.
///
/// İyimser güncelleme: kalp dokunulduğu an dolar, sayı ±1 olur; Firestore
/// işlemi başarısız olursa eski hâline döner. Sayının gerçek değeri gönderi
/// akışından (likeCount) gelir; burada sadece bekleyen farkı tutuyoruz.
class PostLikeCubit extends Cubit<PostLikeState> {
  PostLikeCubit({
    required this._watchLike,
    required this._setLike,
    required this._postId,
    required this._uid,
  }) : super(const PostLikeState()) {
    _subscription = _watchLike(postId: _postId, uid: _uid).listen(
      (isLiked) {
        if (!isClosed && !state.isBusy) emit(PostLikeState(isLiked: isLiked));
      },
      onError: (Object _) {}, // beğeni durumu okunamazsa kalp boş kalır
    );
  }

  factory PostLikeCubit.of(
    PostRepository repository, {
    required String postId,
    required String uid,
  }) => PostLikeCubit(
    watchLike: WatchPostLike(repository),
    setLike: SetPostLike(repository),
    postId: postId,
    uid: uid,
  );

  final WatchPostLike _watchLike;
  final SetPostLike _setLike;
  final String _postId;
  final String _uid;
  StreamSubscription<bool>? _subscription;

  /// [serverCount]: gönderi akışındaki likeCount (dokunulduğu andaki değer).
  Future<void> toggle(int serverCount) => _set(!state.isLiked, serverCount);

  /// Çift dokunma: sadece beğenir, beğeniyi geri almaz.
  Future<void> like(int serverCount) async {
    if (!state.isLiked) await _set(true, serverCount);
  }

  Future<void> _set(bool liked, int serverCount) async {
    if (state.isBusy) return;
    final previous = state;
    final next = serverCount + (liked ? 1 : -1);
    emit(
      PostLikeState(
        isLiked: liked,
        isBusy: true,
        baseCount: serverCount,
        optimisticCount: next < 0 ? 0 : next,
      ),
    );
    try {
      await _setLike(postId: _postId, uid: _uid, liked: liked);
      if (!isClosed) emit(state.copyWith(isBusy: false));
    } on Failure catch (e) {
      if (!isClosed) emit(previous.copyWith(message: e.message));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

class PostLikeState extends Equatable {
  const PostLikeState({
    this.isLiked = false,
    this.isBusy = false,
    this.baseCount,
    this.optimisticCount,
    this.message,
  });

  final bool isLiked;
  final bool isBusy;

  /// Dokunulduğu andaki sunucu sayısı ve ekranda gösterdiğimiz tahmin.
  final int? baseCount;
  final int? optimisticCount;
  final String? message;

  /// Sunucu sayısı hâlâ dokunulduğu andakiyle aynıysa tahmini göster;
  /// değiştiyse (işlem yansıdı) gerçeği göster.
  int displayCount(int serverCount) =>
      (optimisticCount != null && serverCount == baseCount)
      ? optimisticCount!
      : serverCount;

  PostLikeState copyWith({bool? isBusy, String? message}) => PostLikeState(
    isLiked: isLiked,
    isBusy: isBusy ?? this.isBusy,
    baseCount: baseCount,
    optimisticCount: optimisticCount,
    message: message,
  );

  @override
  List<Object?> get props => [
    isLiked,
    isBusy,
    baseCount,
    optimisticCount,
    message,
  ];
}

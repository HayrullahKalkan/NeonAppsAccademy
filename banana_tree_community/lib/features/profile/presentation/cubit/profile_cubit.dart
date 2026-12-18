import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../posts/domain/entities/post.dart';
import '../../../posts/domain/repositories/post_repository.dart';
import '../../../posts/domain/usecases/watch_user_posts.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/watch_profile.dart';

enum ProfileStatus { loading, success, notFound, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile,
    this.postsLoading = true,
    this.posts = const [],
    this.postsError,
    this.message,
  });

  final ProfileStatus status;
  final UserProfile? profile;

  /// Gönderiler ayrı bir akış: profil gelip gönderiler gelmeyebilir.
  final bool postsLoading;
  final List<Post> posts;
  final String? postsError;
  final String? message;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    bool? postsLoading,
    List<Post>? posts,
    String? postsError,
    String? message,
  }) => ProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    postsLoading: postsLoading ?? this.postsLoading,
    posts: posts ?? this.posts,
    postsError: postsError,
    message: message,
  );

  @override
  List<Object?> get props => [
    status,
    profile,
    postsLoading,
    posts,
    postsError,
    message,
  ];
}

/// Bir kullanıcının profili + gönderileri (ikisi de canlı).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required this._watchProfile,
    required this._watchUserPosts,
    required this._uid,
  }) : super(const ProfileState()) {
    _subscribe();
  }

  factory ProfileCubit.of({
    required ProfileRepository profiles,
    required PostRepository posts,
    required String uid,
  }) => ProfileCubit(
    watchProfile: WatchProfile(profiles),
    watchUserPosts: WatchUserPosts(posts),
    uid: uid,
  );

  final WatchProfile _watchProfile;
  final WatchUserPosts _watchUserPosts;
  final String _uid;
  StreamSubscription<UserProfile?>? _profileSubscription;
  StreamSubscription<List<Post>>? _postsSubscription;

  void _subscribe() {
    _profileSubscription?.cancel();
    _postsSubscription?.cancel();

    _profileSubscription = _watchProfile(_uid).listen(
      (profile) {
        if (isClosed) return;
        emit(
          profile == null
              ? state.copyWith(status: ProfileStatus.notFound)
              : state.copyWith(status: ProfileStatus.success, profile: profile),
        );
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            message: error is Failure ? error.message : 'Profil yüklenemedi.',
          ),
        );
      },
    );

    _postsSubscription = _watchUserPosts(_uid).listen(
      (posts) {
        if (!isClosed) emit(state.copyWith(postsLoading: false, posts: posts));
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(
          state.copyWith(
            postsLoading: false,
            postsError: error is Failure
                ? error.message
                : 'Gönderiler yüklenemedi.',
          ),
        );
      },
    );
  }

  void retry() {
    emit(const ProfileState());
    _subscribe();
  }

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();
    await _postsSubscription?.cancel();
    return super.close();
  }
}

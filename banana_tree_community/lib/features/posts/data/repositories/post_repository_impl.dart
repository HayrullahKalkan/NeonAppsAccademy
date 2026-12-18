import 'dart:io';

import '../../../../core/errors/guard.dart';
import '../../../../core/storage/storage_paths.dart';
import '../../../../core/storage/storage_remote_data_source.dart';
import '../../../../core/storage/upload_with_rollback.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_remote_data_source.dart';
import '../models/post_model.dart';

class PostRepositoryImpl implements PostRepository {
  const PostRepositoryImpl({required this._remote, required this._storage});

  final PostRemoteDataSource _remote;
  final StorageRemoteDataSource _storage;

  @override
  Stream<List<Post>> watchPosts({required int limit}) => guardFirebaseStream(
    _remote
        .watchPosts(limit: limit)
        // Stream'in gerçek tipini de List<Post> yap.
        .map<List<Post>>((models) => models),
  );

  @override
  Stream<Post?> watchPost(String postId) => guardFirebaseStream(
    _remote.watchPost(postId).map<Post?>((model) => model),
  );

  @override
  Stream<List<Post>> watchUserPosts(String uid) => guardFirebaseStream(
    _remote.watchUserPosts(uid).map<List<Post>>((models) {
      final posts = List<Post>.of(models);
      // createdAt'i henüz yazılmamış (null) gönderi en üstte görünsün.
      posts.sort((a, b) {
        final aTime = a.createdAt ?? DateTime.now();
        final bTime = b.createdAt ?? DateTime.now();
        return bTime.compareTo(aTime);
      });
      return posts;
    }),
  );

  @override
  Future<void> createPost({
    required AppUser author,
    required String imagePath,
    required String description,
    void Function(double progress)? onProgress,
  }) => guardFirebase(() async {
    final postId = _remote.newPostId();
    await uploadThenWrite<void>(
      storage: _storage,
      file: File(imagePath),
      path: StoragePaths.postImage(author.uid, postId),
      onProgress: onProgress,
      write: (imageUrl) => _remote.createPost(
        postId: postId,
        data: PostModel.newPostDocument(
          userId: author.uid,
          username: author.username,
          authorPhotoUrl: author.profileImageUrl,
          imageUrl: imageUrl,
          description: description,
        ),
      ),
    );
  });

  @override
  Stream<bool> watchIsLiked({required String postId, required String uid}) =>
      guardFirebaseStream(_remote.watchIsLiked(postId: postId, uid: uid));

  @override
  Future<void> setLike({
    required String postId,
    required String uid,
    required bool liked,
  }) => guardFirebase(
    () => _remote.setLike(postId: postId, uid: uid, liked: liked),
  );
}

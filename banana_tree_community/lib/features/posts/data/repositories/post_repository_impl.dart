import 'dart:io';

import 'package:banana_tree_community/features/posts/domain/entities/post.dart';

import '../../../../core/errors/guard.dart';
import '../../../../core/storage/storage_paths.dart';
import '../../../../core/storage/storage_remote_data_source.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_remote_data_source.dart';
import '../models/post_model.dart';

class PostRepositoryImpl implements PostRepository {
  const PostRepositoryImpl({
    required PostRemoteDataSource remote,
    required StorageRemoteDataSource storage,
  }) : _remote = remote,
       _storage = storage;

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
  Future<void> createPost({
    required AppUser author,
    required String imagePath,
    required String description,
    void Function(double progress)? onProgress,
  }) => guardFirebase(() async {
    final postId = _remote.newPostId();
    final path = StoragePaths.postImage(author.uid, postId);

    // 1. Önce fotoğraf: URL olmadan gönderi belgesi yazılamaz.
    final imageUrl = await _storage.uploadImage(
      file: File(imagePath),
      path: path,
      onProgress: onProgress,
    );

    // 2. Sonra belge. Başarısız olursa fotoğrafı geri al.
    try {
      await _remote.createPost(
        postId: postId,
        data: PostModel.newPostDocument(
          userId: author.uid,
          username: author.username,
          imageUrl: imageUrl,
          description: description,
        ),
      );
    } catch (_) {
      try {
        await _storage.delete(path);
      } catch (_) {}
      rethrow;
    }
  });
}

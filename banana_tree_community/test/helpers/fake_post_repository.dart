import 'dart:async';

import 'package:banana_tree_community/core/errors/failure.dart';
import 'package:banana_tree_community/features/auth/domain/entities/app_user.dart';
import 'package:banana_tree_community/features/posts/domain/entities/post.dart';
import 'package:banana_tree_community/features/posts/domain/repositories/post_repository.dart';

/// Beğeni akışını elle kontrol edilebilen sahte gönderi deposu.
class FakePostRepository implements PostRepository {
  final likeController = StreamController<bool>.broadcast();
  final setLikeCalls = <bool>[];
  bool failSetLike = false;

  /// Testin bitirmesini istediği ana kadar setLike bekler.
  Completer<void>? setLikeGate;

  @override
  Stream<List<Post>> watchPosts({required int limit}) => const Stream.empty();

  @override
  Stream<Post?> watchPost(String postId) => const Stream.empty();

  @override
  Stream<List<Post>> watchUserPosts(String uid) => const Stream.empty();

  @override
  Future<void> createPost({
    required AppUser author,
    required String imagePath,
    required String description,
    void Function(double progress)? onProgress,
  }) async {}

  @override
  Stream<bool> watchIsLiked({required String postId, required String uid}) =>
      likeController.stream;

  @override
  Future<void> setLike({
    required String postId,
    required String uid,
    required bool liked,
  }) async {
    setLikeCalls.add(liked);
    await setLikeGate?.future;
    if (failSetLike) throw const Failure('Beğeni kaydedilemedi.');
  }
}

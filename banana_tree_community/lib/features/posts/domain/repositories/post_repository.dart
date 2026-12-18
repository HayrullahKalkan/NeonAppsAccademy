import '../../../auth/domain/entities/app_user.dart';
import '../entities/post.dart';

abstract interface class PostRepository {
  Stream<List<Post>> watchPosts({required int limit});

  /// Tek bir gönderi; silinmişse null.
  Stream<Post?> watchPost(String postId);

  /// Bir kullanıcının gönderileri, en yeni önce.
  Stream<List<Post>> watchUserPosts(String uid);

  Future<void> createPost({
    required AppUser author,
    required String imagePath,
    required String description,
    void Function(double progress)? onProgress,
  });

  Stream<bool> watchIsLiked({required String postId, required String uid});

  Future<void> setLike({
    required String postId,
    required String uid,
    required bool liked,
  });
}

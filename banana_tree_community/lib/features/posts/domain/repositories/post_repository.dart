import '../../../auth/domain/entities/app_user.dart';
import '../entities/post.dart';

abstract interface class PostRepository {
  Stream<List<Post>> watchPosts({required int limit});

  Future<void> createPost({
    required AppUser author,
    required String imagePath,
    required String description,
    void Function(double progress)? onProgress,
  });
}

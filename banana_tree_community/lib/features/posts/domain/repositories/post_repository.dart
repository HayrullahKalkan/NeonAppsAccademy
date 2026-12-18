import 'package:banana_tree_community/features/posts/domain/entities/post.dart';

import '../../../auth/domain/entities/app_user.dart';

abstract interface class PostRepository {
  Stream<List<Post>> watchPosts({required int limit});

  Future<void> createPost({
    required AppUser author,
    required String imagePath,
    required String description,
    void Function(double progress)? onProgress,
  });
}

import '../entities/post.dart';
import '../repositories/post_repository.dart';

class WatchPosts {
  const WatchPosts(this._repository);
  final PostRepository _repository;

  /// Feed'de aynı anda en fazla kaç gönderi gösterilecek.
  static const feedLimit = 50;

  Stream<List<Post>> call() => _repository.watchPosts(limit: feedLimit);
}

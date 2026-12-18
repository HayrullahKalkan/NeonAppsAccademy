part of 'feed_cubit.dart';

enum FeedStatus { loading, success, failure }

class FeedState extends Equatable {
  const FeedState({
    this.status = FeedStatus.loading,
    this.posts = const [],
    this.message,
  });

  final FeedStatus status;
  final List<Post> posts;
  final String? message;

  @override
  List<Object?> get props => [status, posts, message];
}

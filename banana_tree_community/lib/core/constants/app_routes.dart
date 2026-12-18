abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const emailLink = '/email-link';
  static const verifyEmail = '/verify-email';
  static const createPost = '/create-post';
  static const commentsPattern = '/posts/:postId/comments';
  static String comments(String postId) => '/posts/$postId/comments';
  static const mascot = '/mascot';
  static const mascotDetail = '/mascot/detail';
  static const developer = '/developer';

  static const feed = '/';
}

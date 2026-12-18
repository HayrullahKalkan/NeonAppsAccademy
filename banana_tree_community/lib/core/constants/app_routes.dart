/// Uygulamadaki tüm adresler. Ekranlarda adres metni yazılmaz.
abstract final class AppRoutes {
  // ── Oturum ──
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const emailLink = '/email-link';
  static const verifyEmail = '/verify-email';

  // ── Alt menü sekmeleri (StatefulShellRoute dalları) ──
  static const feed = '/';
  static const explore = '/explore';
  static const notifications = '/notifications';
  static const profile = '/profile';

  // ── Tam ekran sayfalar (alt menünün üstüne açılır) ──
  static const createPost = '/create-post';
  static const postDetailPattern = '/posts/:postId';
  static String postDetail(String postId) => '/posts/$postId';
  static const userProfilePattern = '/users/:uid';
  static String userProfile(String uid) => '/users/$uid';
  static const editProfile = '/edit-profile';
  static const settings = '/settings';
  static const mascot = '/mascot';
  static const mascotDetail = '/mascot/detail';
  static const developer = '/developer';
}

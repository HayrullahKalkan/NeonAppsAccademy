abstract final class AuthPolicy {
  /// null ise her e-posta kayıt olabilir.
  /// 'neonapps.co' yazarsan sadece o domain kabul edilir.
  static const String? allowedEmailDomain = null;

  static final usernamePattern = RegExp(r'^[a-z0-9_]{3,20}$');
  static const int minPasswordLength = 6;
}

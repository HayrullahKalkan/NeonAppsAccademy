abstract final class AuthPolicy {
  /// null ise her e-posta kayıt olabilir.
  /// Daring Duck: "başka adresler de kayıt olabilir" → kısıt yok.
  static const String? allowedEmailDomain = null;

  /// Daring Duck: "e-posta neonapps.co ile bitmeli". Bu domain'le kayıt olanlar
  /// NeonApps takım üyesi sayılır (karar 1A); diğerleri de kayıt olabilir.
  static const teamEmailDomain = 'neonapps.co';

  /// Basit biçim kontrolü: boşluksuz "ad@alan.uzantı".
  /// Asıl doğrulama, Firebase'in gönderdiği doğrulama e-postasıdır.
  static final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static final usernamePattern = RegExp(r'^[a-z0-9_]{3,20}$');
  static const int minPasswordLength = 6;
}

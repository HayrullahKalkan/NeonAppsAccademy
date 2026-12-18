import '../entities/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> register({
    required String email,
    required String password,
    required String username,
  });

  Future<AppUser> login({required String email, required String password});

  Future<void> logout();
  Future<void> sendEmailVerification();
  Future<bool> reloadAndCheckEmailVerified();
  Future<void> sendPasswordResetEmail(String email);

  /// Daring Duck: sendSignInLinkToEmail ile şifresiz giriş linki gönderir.
  Future<void> sendSignInLink(String email);

  /// E-postadaki linkle girişi tamamlar. Sadece kayıtlı hesaplar için.
  Future<AppUser> signInWithEmailLink({
    required String email,
    required String link,
  });
}

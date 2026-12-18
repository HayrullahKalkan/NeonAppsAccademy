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
}

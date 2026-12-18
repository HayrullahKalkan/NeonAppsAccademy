import 'dart:async';

import 'package:banana_tree_community/features/auth/domain/entities/app_user.dart';
import 'package:banana_tree_community/features/auth/domain/repositories/auth_repository.dart';

/// Testlerde Firebase yerine kullanılan sahte repository.
/// Clean Architecture'ın test edilebilirlik kazancı tam olarak bu:
/// domain ve presentation katmanları Firebase olmadan test edilebiliyor.
class FakeAuthRepository implements AuthRepository {
  final authController = StreamController<AppUser?>.broadcast();

  /// register'a en son hangi değerlerin ulaştığını kaydeder.
  Map<String, String>? lastRegister;
  Map<String, String>? lastEmailLinkSignIn;

  static const testUser = AppUser(
    uid: 'uid-1',
    email: 'filiz@neonapps.co',
    username: 'filiz',
    emailVerified: true,
  );

  @override
  Stream<AppUser?> authStateChanges() => authController.stream;

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    required String username,
  }) async {
    lastRegister = {'email': email, 'password': password, 'username': username};
    return testUser;
  }

  @override
  Future<AppUser> signInWithEmailLink({
    required String email,
    required String link,
  }) async {
    lastEmailLinkSignIn = {'email': email, 'link': link};
    return testUser;
  }

  @override
  Future<AppUser> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}

  @override
  Future<void> sendEmailVerification() => throw UnimplementedError();

  @override
  Future<bool> reloadAndCheckEmailVerified() => throw UnimplementedError();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      throw UnimplementedError();

  @override
  Future<void> sendSignInLink(String email) => throw UnimplementedError();
}

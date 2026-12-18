import 'package:banana_tree_community/core/errors/exceptions.dart';
import 'package:banana_tree_community/core/errors/guard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Stream<AppUser?> authStateChanges() => _remote.authStateChanges();

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    required String username,
  }) => _guard(
    () =>
        _remote.register(email: email, password: password, username: username),
  );

  @override
  Future<AppUser> login({required String email, required String password}) =>
      _guard(() => _remote.login(email: email, password: password));

  @override
  Future<void> logout() => _guard(_remote.logout);

  @override
  Future<void> sendEmailVerification() => _guard(_remote.sendEmailVerification);

  @override
  Future<bool> reloadAndCheckEmailVerified() =>
      _guard(_remote.reloadAndCheckEmailVerified);

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _guard(() => _remote.sendPasswordResetEmail(email));

  /// Firebase hatalarını yakalayıp kullanıcıya gösterilecek Failure'a çevirir.
  Future<T> _guard<T>(Future<T> Function() action) => guardFirebase(() async {
      try {
        return await action();
      } on UsernameTakenException {
        throw const Failure('Bu kullanıcı adı alınmış, başka bir tane dene.');
      }
    });

  String _authMessage(String code) => switch (code) {
    'email-already-in-use' => 'Bu e-posta adresi zaten kayıtlı.',
    'invalid-email' => 'Geçersiz e-posta adresi.',
    'weak-password' => 'Şifre çok zayıf.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'E-posta veya şifre hatalı.',
    'user-disabled' => 'Bu hesap devre dışı bırakılmış.',
    'too-many-requests' => 'Çok fazla deneme yaptın, biraz bekle.',
    'network-request-failed' => 'İnternet bağlantını kontrol et.',
    _ => 'Giriş işlemi başarısız oldu ($code).',
  };
}

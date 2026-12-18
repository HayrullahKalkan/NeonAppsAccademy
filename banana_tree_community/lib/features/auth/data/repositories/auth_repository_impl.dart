import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/guard.dart';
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

  @override
  Future<void> sendSignInLink(String email) =>
      _guard(() => _remote.sendSignInLink(email));

  @override
  Future<AppUser> signInWithEmailLink({
    required String email,
    required String link,
  }) => _guard(() => _remote.signInWithEmailLink(email: email, link: link));

  /// Firebase hatalarını guardFirebase çevirir; Auth'a özgü hataları burada.
  Future<T> _guard<T>(Future<T> Function() action) => guardFirebase(() async {
    try {
      return await action();
    } on UsernameTakenException {
      throw const Failure('Bu kullanıcı adı alınmış, başka bir tane dene.');
    } on InvalidSignInLinkException {
      throw const Failure(
        'Yapıştırdığın metin bir giriş linki değil. '
        'E-postadaki linki uzun basıp "Bağlantıyı kopyala" de.',
      );
    } on AccountNotFoundException {
      throw const Failure(
        'Bu e-postayla kayıtlı bir hesap yok. Önce kayıt olmalısın.',
      );
    }
  });
}

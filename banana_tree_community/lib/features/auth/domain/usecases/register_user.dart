import '../../../../core/constants/auth_policy.dart';
import '../../../../core/errors/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class RegisterUser {
  const RegisterUser(this._repository);
  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
    required String username,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanUsername = username.trim().toLowerCase();

    if (!AuthPolicy.usernamePattern.hasMatch(cleanUsername)) {
      throw const Failure(
        'Kullanıcı adı 3-20 karakter olmalı; sadece küçük harf, rakam ve _ içerebilir.',
      );
    }
    if (password.length < AuthPolicy.minPasswordLength) {
      throw const Failure(
        'Şifre en az ${AuthPolicy.minPasswordLength} karakter olmalı.',
      );
    }
    const domain = AuthPolicy.allowedEmailDomain;
    if (domain != null && !cleanEmail.endsWith('@$domain')) {
      throw const Failure('Sadece @$domain adresleriyle kayıt olunabilir.');
    }

    return _repository.register(
      email: cleanEmail,
      password: password,
      username: cleanUsername,
    );
  }
}

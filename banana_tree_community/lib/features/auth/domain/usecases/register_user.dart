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
    required String passwordConfirmation,
    required String username,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanUsername = username.trim().toLowerCase();

    if (!AuthPolicy.usernamePattern.hasMatch(cleanUsername)) {
      throw const Failure(
        'Kullanıcı adı 3-20 karakter olmalı; sadece küçük harf, rakam ve _ içerebilir.',
      );
    }
    // Daring Duck: "email must be a valid email address"
    if (!AuthPolicy.emailPattern.hasMatch(cleanEmail)) {
      throw const Failure('Geçerli bir e-posta adresi gir.');
    }
    if (password.length < AuthPolicy.minPasswordLength) {
      throw const Failure(
        'Şifre en az ${AuthPolicy.minPasswordLength} karakter olmalı.',
      );
    }
    // Daring Duck: "password and verification password must be equal"
    if (password != passwordConfirmation) {
      throw const Failure('Şifreler birbiriyle aynı değil.');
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

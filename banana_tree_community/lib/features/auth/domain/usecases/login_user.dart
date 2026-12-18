import 'package:banana_tree_community/core/errors/failure.dart';
import 'package:banana_tree_community/features/auth/domain/entities/app_user.dart';
import 'package:banana_tree_community/features/auth/domain/repositories/auth_repository.dart';

class LoginUser {
  const LoginUser(this._repository);
  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      throw const Failure('E-posta ve şifre boş bırakılamaz.');
    }
    return _repository.login(email: cleanEmail, password: password);
  }
}

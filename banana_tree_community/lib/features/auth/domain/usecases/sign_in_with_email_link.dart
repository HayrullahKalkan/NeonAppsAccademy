import '../../../../core/constants/auth_policy.dart';
import '../../../../core/errors/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailLink {
  const SignInWithEmailLink(this._repository);
  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String link}) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanLink = link.trim();
    if (!AuthPolicy.emailPattern.hasMatch(cleanEmail)) {
      throw const Failure('Linki istediğin e-posta adresini gir.');
    }
    if (cleanLink.isEmpty) {
      throw const Failure('E-postadaki giriş linkini yapıştır.');
    }
    return _repository.signInWithEmailLink(email: cleanEmail, link: cleanLink);
  }
}

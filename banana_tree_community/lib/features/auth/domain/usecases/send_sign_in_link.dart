import '../../../../core/constants/auth_policy.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/auth_repository.dart';

class SendSignInLink {
  const SendSignInLink(this._repository);
  final AuthRepository _repository;

  Future<void> call(String email) async {
    final clean = email.trim().toLowerCase();
    if (!AuthPolicy.emailPattern.hasMatch(clean)) {
      throw const Failure('Geçerli bir e-posta adresi gir.');
    }
    return _repository.sendSignInLink(clean);
  }
}

import '../../../../core/errors/failure.dart';
import '../repositories/auth_repository.dart';

class SendPasswordReset {
  const SendPasswordReset(this._repository);
  final AuthRepository _repository;

  Future<void> call(String email) {
    final clean = email.trim();
    if (clean.isEmpty) throw const Failure('Lütfen e-posta adresini gir.');
    return _repository.sendPasswordResetEmail(clean);
  }
}

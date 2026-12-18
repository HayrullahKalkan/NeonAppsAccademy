import 'package:banana_tree_community/features/auth/domain/repositories/auth_repository.dart';

class CheckEmailVerified {
  const CheckEmailVerified(this._repository);
  final AuthRepository _repository;
  Future<bool> call() => _repository.reloadAndCheckEmailVerified();
}

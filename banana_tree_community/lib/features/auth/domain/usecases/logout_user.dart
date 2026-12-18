import 'package:banana_tree_community/features/auth/domain/repositories/auth_repository.dart';

class LogoutUser {
  const LogoutUser(this._repository);
  final AuthRepository _repository;
  Future<void> call() => _repository.logout();
}

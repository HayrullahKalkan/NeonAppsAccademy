import 'package:banana_tree_community/features/auth/domain/entities/app_user.dart';
import 'package:banana_tree_community/features/auth/domain/repositories/auth_repository.dart';

class WatchAuthState {
  const WatchAuthState(this._repository);
  final AuthRepository _repository;
  Stream<AppUser?> call() => _repository.authStateChanges();
}

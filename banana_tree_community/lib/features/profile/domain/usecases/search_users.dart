import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class SearchUsers {
  const SearchUsers(this._repository);
  final ProfileRepository _repository;

  /// Kullanıcı adları küçük harfle saklanıyor; aramayı da normalize ediyoruz.
  Future<List<UserProfile>> call(String query) {
    final prefix = query.trim().toLowerCase().replaceFirst('@', '');
    if (prefix.isEmpty) return Future.value(const []);
    return _repository.searchByUsername(prefix);
  }
}

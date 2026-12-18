import 'package:banana_tree_community/features/profile/domain/entities/user_profile.dart';
import 'package:banana_tree_community/features/profile/domain/repositories/profile_repository.dart';

/// Firebase olmadan profil usecase'lerini test etmek için.
class FakeProfileRepository implements ProfileRepository {
  final updateCalls = <Map<String, Object?>>[];
  final searchCalls = <String>[];
  List<UserProfile> searchResult = const [];

  /// Ekran testleri için gösterilecek profil.
  UserProfile? profile;

  @override
  Stream<UserProfile?> watchProfile(String uid) => Stream.value(profile);

  @override
  Future<List<UserProfile>> searchByUsername(String prefix) async {
    searchCalls.add(prefix);
    return searchResult;
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String currentUsername,
    required String username,
    required String? displayName,
    required String? bio,
  }) async {
    updateCalls.add({
      'uid': uid,
      'currentUsername': currentUsername,
      'username': username,
      'displayName': displayName,
      'bio': bio,
    });
  }

  @override
  Future<void> updateProfilePhoto({
    required String uid,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) async {}
}

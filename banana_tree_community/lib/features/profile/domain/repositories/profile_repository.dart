import '../entities/user_profile.dart';

abstract interface class ProfileRepository {
  /// Profil silinmişse ya da hiç yoksa null.
  Stream<UserProfile?> watchProfile(String uid);

  /// Kullanıcı adının ön ekine göre arama (en fazla 20 sonuç).
  Future<List<UserProfile>> searchByUsername(String prefix);

  /// Kullanıcı adı değiştiyse benzersizliği transaction içinde korur.
  Future<void> updateProfile({
    required String uid,
    required String currentUsername,
    required String username,
    required String? displayName,
    required String? bio,
  });

  /// Yeni fotoğrafı yükler, profile yazar, eskisini siler.
  Future<void> updateProfilePhoto({
    required String uid,
    required String imagePath,
    void Function(double progress)? onProgress,
  });
}

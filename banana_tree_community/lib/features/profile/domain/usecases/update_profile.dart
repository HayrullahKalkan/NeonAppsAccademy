import '../../../../core/constants/auth_policy.dart';
import '../../../../core/errors/failure.dart';
import '../entities/profile_limits.dart';
import '../repositories/profile_repository.dart';

class UpdateProfile {
  const UpdateProfile(this._repository);
  final ProfileRepository _repository;

  Future<void> call({
    required String uid,
    required String currentUsername,
    required String username,
    required String displayName,
    required String bio,
  }) async {
    final cleanUsername = username.trim().toLowerCase();
    final cleanDisplayName = displayName.trim();
    final cleanBio = bio.trim();

    if (!AuthPolicy.usernamePattern.hasMatch(cleanUsername)) {
      throw const Failure(
        'Kullanıcı adı 3-20 karakter olmalı; sadece küçük harf, rakam ve _.',
      );
    }
    if (cleanDisplayName.length > ProfileLimits.displayNameMaxLength) {
      throw const Failure(
        'Görünen ad en fazla ${ProfileLimits.displayNameMaxLength} karakter olabilir.',
      );
    }
    if (cleanBio.length > ProfileLimits.bioMaxLength) {
      throw const Failure(
        'Biyografi en fazla ${ProfileLimits.bioMaxLength} karakter olabilir.',
      );
    }

    return _repository.updateProfile(
      uid: uid,
      currentUsername: currentUsername,
      username: cleanUsername,
      displayName: cleanDisplayName.isEmpty ? null : cleanDisplayName,
      bio: cleanBio.isEmpty ? null : cleanBio,
    );
  }
}

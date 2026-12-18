import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.uid,
    required super.username,
    super.displayName,
    super.bio,
    super.photoUrl,
  });

  /// users/{uid}. Kayıtta yazılan alan adı `profileImageUrl` korunuyor
  /// (AppUser da onu okuyor); displayName ve bio sonradan eklenen,
  /// eski belgelerde olmayan alanlar.
  factory UserProfileModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const {};
    return UserProfileModel(
      uid: doc.id,
      username: data['username'] as String? ?? '',
      displayName: data['displayName'] as String?,
      bio: data['bio'] as String?,
      photoUrl: data['profileImageUrl'] as String?,
    );
  }
}

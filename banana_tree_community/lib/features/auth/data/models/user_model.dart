import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';

class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.email,
    required super.username,
    required super.emailVerified,
    super.profileImageUrl,
  });

  /// Auth'tan gelen User + Firestore'daki users/{uid} belgesi → tek model
  factory UserModel.fromFirebase(User user, Map<String, dynamic>? data) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '', // artık sadece Auth'tan
      username: (data?['username'] as String?) ?? user.displayName ?? '',
      emailVerified: user.emailVerified,
      profileImageUrl: data?['profileImageUrl'] as String?,
    );
  }

  static Map<String, dynamic> newUserDocument({required String username}) => {
    'username': username,
    'profileImageUrl': null,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

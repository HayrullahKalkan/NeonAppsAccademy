import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/user_profile_model.dart';

abstract interface class ProfileRemoteDataSource {
  Stream<UserProfileModel?> watchProfile(String uid);
  Future<List<UserProfileModel>> searchByUsername(String prefix, int limit);
  Future<void> updateProfile({
    required String uid,
    required String currentUsername,
    required String username,
    required String? displayName,
    required String? bio,
  });

  /// Şu an kayıtlı fotoğrafın Storage yolu (eskisini silmek için).
  Future<String?> currentPhotoPath(String uid);
  Future<void> savePhoto({
    required String uid,
    required String url,
    required String path,
  });

  /// Oturumdaki kullanıcıyı (AppUser) yeniden okutur.
  Future<void> refreshSessionUser();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _usernames =>
      _firestore.collection('usernames');

  @override
  Stream<UserProfileModel?> watchProfile(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? UserProfileModel.fromFirestore(doc) : null);

  /// Firestore'da "içerir" araması yok; ön ek araması tek alan index'iyle
  /// (otomatik) yapılabiliyor: [prefix, prefix + '\uf8ff'] aralığı.
  @override
  Future<List<UserProfileModel>> searchByUsername(
    String prefix,
    int limit,
  ) async {
    final snapshot = await _users
        .orderBy('username')
        .startAt([prefix])
        .endAt(['$prefix\uf8ff'])
        .limit(limit)
        .get();
    return snapshot.docs.map(UserProfileModel.fromFirestore).toList();
  }

  /// Kullanıcı adı değişiyorsa: yeni adı al + eskisini bırak + profili güncelle
  /// TEK transaction'da. Kayıttaki (M2) benzersizlik garantisi korunur.
  @override
  Future<void> updateProfile({
    required String uid,
    required String currentUsername,
    required String username,
    required String? displayName,
    required String? bio,
  }) async {
    final usernameChanged = username != currentUsername;

    await _firestore.runTransaction<void>((transaction) async {
      if (usernameChanged) {
        final newRef = _usernames.doc(username);
        final snapshot = await transaction.get(newRef);
        if (snapshot.exists && snapshot.data()?['uid'] != uid) {
          throw const UsernameTakenException();
        }
        transaction.set(newRef, {'uid': uid});
        if (currentUsername.isNotEmpty) {
          transaction.delete(_usernames.doc(currentUsername));
        }
      }
      transaction.update(_users.doc(uid), {
        'username': username,
        'displayName': displayName,
        'bio': bio,
      });
    });

    // Auth'taki displayName kullanıcı adının yedeği (UserModel); senkron tut.
    if (usernameChanged) await _auth.currentUser?.updateDisplayName(username);
  }

  @override
  Future<String?> currentPhotoPath(String uid) async {
    final doc = await _users.doc(uid).get();
    return doc.data()?['profileImagePath'] as String?;
  }

  @override
  Future<void> savePhoto({
    required String uid,
    required String url,
    required String path,
  }) => _users.doc(uid).update({
    'profileImageUrl': url,
    'profileImagePath': path,
  });

  /// reload() userChanges akışını tetikler; AuthRemoteDataSource users
  /// belgesini yeniden okur ve AppUser (kullanıcı adı, fotoğraf) güncellenir.
  @override
  Future<void> refreshSessionUser() async => _auth.currentUser?.reload();
}

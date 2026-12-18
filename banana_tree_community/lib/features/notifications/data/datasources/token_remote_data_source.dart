import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// FCM token'larını kullanıcıya bağlar: users/{uid}/fcmTokens/{token}
/// Bir kullanıcının birden fazla cihazı olabilir; belge ID'si token olduğu için
/// aynı token iki kez kaydedilmez.
abstract interface class TokenRemoteDataSource {
  Future<void> saveToken({required String uid, required String token});
}

class TokenRemoteDataSourceImpl implements TokenRemoteDataSource {
  TokenRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tokens(String uid) =>
      _firestore.collection('users').doc(uid).collection('fcmTokens');

  @override
  Future<void> saveToken({required String uid, required String token}) =>
      _tokens(uid).doc(token).set({
        'token': token,
        'platform': defaultTargetPlatform.name,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
}

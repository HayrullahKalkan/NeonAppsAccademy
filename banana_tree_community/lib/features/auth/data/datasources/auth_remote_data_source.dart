import 'package:banana_tree_community/core/errors/exceptions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Stream<UserModel?> authStateChanges();
  Future<UserModel> register({
    required String email,
    required String password,
    required String username,
  });
  Future<UserModel> login({required String email, required String password});
  Future<void> logout();
  Future<void> sendEmailVerification();
  Future<bool> reloadAndCheckEmailVerified();
  Future<void> sendPasswordResetEmail(String email);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _usernames =>
      _firestore.collection('usernames');
  @override
  Stream<UserModel?> authStateChanges() {
    // userChanges: giriş/çıkışa ek olarak reload() sonrası
    // emailVerified değişince de tetiklenir.
    return _auth.userChanges().asyncMap(
      (user) async => user == null ? null : _buildUser(user),
    );
  }

  Future<UserModel> _buildUser(User user) async {
    try {
      final doc = await _users.doc(user.uid).get();
      return UserModel.fromFirebase(user, doc.data());
    } on FirebaseException {
      // Profil okunamadı (offline, izin hatası...). Oturumun kaynağı Auth,
      // bu yüzden kullanıcıyı dışarı atmıyoruz; ad displayName'den gelir.
      return UserModel.fromFirebase(user, null);
    }
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String username,
  }) async {
    final usernameRef = _usernames.doc(username);

    // 1. Ön kontrol: isim alınmışsa hesap hiç açılmasın.
    final existing = await usernameRef.get();
    if (existing.exists) throw const UsernameTakenException();

    // 2. Auth hesabı
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;

    try {
      await user.updateDisplayName(username);

      // 3. İsmi ve profili tek atomik işlemde yaz.
      final claimed = await _firestore.runTransaction<bool>((
        transaction,
      ) async {
        final snapshot = await transaction.get(usernameRef);
        if (snapshot.exists) return false;

        transaction.set(usernameRef, {'uid': user.uid});
        transaction.set(
          _users.doc(user.uid),
          UserModel.newUserDocument(username: username),
        );
        return true;
      });

      if (!claimed) throw const UsernameTakenException();
    } catch (_) {
      // 4. Rollback: profil oluşturulamadıysa yetim hesap bırakma.
      try {
        await user.delete();
      } catch (_) {
        // Silme de başarısız olursa asıl hatayı gizlemeyelim.
      }
      rethrow;
    }

    // 5. Buraya geldiysek profil kesin olarak yazıldı.
    await user.sendEmailVerification();
    return UserModel.fromFirebase(user, {'username': username});
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _buildUser(credential.user!);
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();
    final refreshed = _auth.currentUser!;

    if (refreshed.emailVerified) {
      // Güvenlik kuralları ID token'a bakar; reload() token'ı yenilemez.
      // true parametresi "önbellekteki token'ı kullanma, yenisini al" demek.
      await refreshed.getIdToken(true);
    }
    return refreshed.emailVerified;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}

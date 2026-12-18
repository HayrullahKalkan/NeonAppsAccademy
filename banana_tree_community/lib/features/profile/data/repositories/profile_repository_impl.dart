import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/guard.dart';
import '../../../../core/storage/storage_paths.dart';
import '../../../../core/storage/storage_remote_data_source.dart';
import '../../../../core/storage/upload_with_rollback.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl({required this._remote, required this._storage});

  final ProfileRemoteDataSource _remote;
  final StorageRemoteDataSource _storage;

  static const _searchLimit = 20;

  @override
  Stream<UserProfile?> watchProfile(String uid) => guardFirebaseStream(
    _remote.watchProfile(uid).map<UserProfile?>((model) => model),
  );

  @override
  Future<List<UserProfile>> searchByUsername(String prefix) =>
      guardFirebase(() => _remote.searchByUsername(prefix, _searchLimit));

  @override
  Future<void> updateProfile({
    required String uid,
    required String currentUsername,
    required String username,
    required String? displayName,
    required String? bio,
  }) => guardFirebase(() async {
    try {
      await _remote.updateProfile(
        uid: uid,
        currentUsername: currentUsername,
        username: username,
        displayName: displayName,
        bio: bio,
      );
    } on UsernameTakenException {
      throw const Failure('Bu kullanıcı adı alınmış.');
    }
    await _refreshSession();
  });

  @override
  Future<void> updateProfilePhoto({
    required String uid,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) => guardFirebase(() async {
    final oldPath = await _remote.currentPhotoPath(uid);
    final fileId = DateTime.now().millisecondsSinceEpoch.toString();
    final newPath = StoragePaths.profileImage(uid, fileId);

    await uploadThenWrite<void>(
      storage: _storage,
      file: File(imagePath),
      path: newPath,
      onProgress: onProgress,
      write: (url) => _remote.savePhoto(uid: uid, url: url, path: newPath),
    );

    // Yeni fotoğraf kaydedildi; eskisini temizle. Başarısız olursa kullanıcıyı
    // hatayla rahatsız etmeyiz, sadece Storage'da yetim bir dosya kalır.
    if (oldPath != null && oldPath != newPath) {
      try {
        await _storage.delete(oldPath);
      } catch (e) {
        debugPrint('Eski profil fotoğrafı silinemedi: $e');
      }
    }
    await _refreshSession();
  });

  /// Profil kaydedildi; oturumdaki kullanıcının yenilenmemesi işlemi
  /// başarısız saymak için bir sebep değil.
  Future<void> _refreshSession() async {
    try {
      await _remote.refreshSessionUser();
    } catch (e) {
      debugPrint('Oturum kullanıcısı yenilenemedi: $e');
    }
  }
}

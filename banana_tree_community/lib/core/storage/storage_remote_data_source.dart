import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

abstract interface class StorageRemoteDataSource {
  Future<String> uploadImage({
    required File file,
    required String path,
    void Function(double progress)? onProgress,
  });

  /// [path]'teki dosyayı Storage SDK ile belleğe indirir.
  Future<Uint8List> downloadBytes(String path);

  Future<void> delete(String path);
}

class StorageRemoteDataSourceImpl implements StorageRemoteDataSource {
  StorageRemoteDataSourceImpl({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  /// Bellekte tutulacak en büyük dosya. Fotoğrafları zaten 1440 px'e küçültüyoruz.
  static const _maxDownloadBytes = 10 * 1024 * 1024;

  @override
  Future<String> uploadImage({
    required File file,
    required String path,
    void Function(double progress)? onProgress,
  }) async {
    final ref = _storage.ref(path);
    final task = ref.putFile(
      file,
      SettableMetadata(contentType: _contentTypeOf(file.path)),
    );

    final subscription = onProgress == null
        ? null
        : task.snapshotEvents.listen((snapshot) {
            if (snapshot.totalBytes > 0) {
              onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
            }
          }, onError: (_) {});

    try {
      await task;
      return await ref.getDownloadURL();
    } finally {
      await subscription?.cancel();
    }
  }

  @override
  Future<Uint8List> downloadBytes(String path) async {
    final bytes = await _storage.ref(path).getData(_maxDownloadBytes);
    if (bytes == null) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'object-not-found',
      );
    }
    return bytes;
  }

  @override
  Future<void> delete(String path) => _storage.ref(path).delete();

  String _contentTypeOf(String filePath) {
    final lower = filePath.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }
}

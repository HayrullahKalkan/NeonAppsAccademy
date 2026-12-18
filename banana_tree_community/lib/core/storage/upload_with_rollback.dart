import 'dart:io';

import 'storage_remote_data_source.dart';

/// "Önce dosyayı yükle, sonra belgeyi yaz; yazma başarısızsa dosyayı geri al."
///
/// Bu akış gönderi (M5) ve maskotta (M8) ayrı ayrı yazılmıştı. Profil
/// fotoğrafı üçüncü kullanım oldu; "üç kuralı" gereği ortak yere çıkarıldı.
Future<T> uploadThenWrite<T>({
  required StorageRemoteDataSource storage,
  required File file,
  required String path,
  required Future<T> Function(String downloadUrl) write,
  void Function(double progress)? onProgress,
}) async {
  final downloadUrl = await storage.uploadImage(
    file: file,
    path: path,
    onProgress: onProgress,
  );
  try {
    return await write(downloadUrl);
  } catch (_) {
    try {
      await storage.delete(path);
    } catch (_) {
      // Silme de başarısız olursa asıl hatayı gizlemeyelim.
    }
    rethrow;
  }
}

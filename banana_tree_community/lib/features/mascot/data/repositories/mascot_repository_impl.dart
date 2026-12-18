import 'dart:io';

import 'package:gal/gal.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/guard.dart';
import '../../../../core/gallery/gallery_local_data_source.dart';
import '../../../../core/storage/storage_paths.dart';
import '../../../../core/storage/storage_remote_data_source.dart';
import '../../../../core/storage/upload_with_rollback.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/mascot.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../datasources/mascot_remote_data_source.dart';
import '../models/mascot_model.dart';

class MascotRepositoryImpl implements MascotRepository {
  const MascotRepositoryImpl({
    required this._remote,
    required this._storage,
    required this._gallery,
  });

  final MascotRemoteDataSource _remote;
  final StorageRemoteDataSource _storage;
  final GalleryLocalDataSource _gallery;

  @override
  Future<Mascot> uploadMascot({
    required AppUser owner,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) => guardFirebase(() async {
    final mascotId = _remote.newMascotId();
    final path = StoragePaths.mascotImage(owner.uid, mascotId);

    // Yükle → downloadURL'yi kaydet → başarısızsa dosyayı geri al (ortak akış).
    return uploadThenWrite<Mascot>(
      storage: _storage,
      file: File(imagePath),
      path: path,
      onProgress: onProgress,
      write: (imageUrl) async {
        await _remote.saveMascot(
          mascotId: mascotId,
          data: MascotModel.newMascotDocument(
            userId: owner.uid,
            imageUrl: imageUrl,
            storagePath: path,
          ),
        );
        return Mascot(
          id: mascotId,
          ownerId: owner.uid,
          imageUrl: imageUrl,
          storagePath: path,
        );
      },
    );
  });

  @override
  Future<void> saveMascotToGallery(Mascot mascot) => guardFirebase(() async {
    // 1. Görev maddesi 7a: Firebase Storage'dan indir
    final bytes = await _storage.downloadBytes(mascot.storagePath);

    // 2. Görev maddesi 7b: galeriye kaydet
    try {
      await _gallery.saveImage(bytes, name: 'banana_mascot_${mascot.id}');
    } on GalleryPermissionDeniedException {
      throw const Failure(_permissionMessage);
    } on GalException catch (e) {
      throw Failure(switch (e.type) {
        GalExceptionType.permissionDenied => _permissionMessage,
        GalExceptionType.notEnoughSpace => 'Cihazında yeterli boş alan yok.',
        GalExceptionType.notSupportedFormat =>
          'Bu görsel biçimi galeriye kaydedilemiyor.',
        _ => 'Fotoğraf galeriye kaydedilemedi.',
      });
    }
  });

  static const _permissionMessage =
      'Fotoğrafı kaydetmek için galeri izni gerekiyor. '
      'Telefonunun ayarlarından izin verebilirsin.';
}

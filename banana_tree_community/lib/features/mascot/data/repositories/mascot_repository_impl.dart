import 'dart:io';

import 'package:banana_tree_community/features/mascot/data/datasource/mascot_remote_data_source.dart';
import 'package:gal/gal.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/guard.dart';
import '../../../../core/gallery/gallery_local_data_source.dart';
import '../../../../core/storage/storage_paths.dart';
import '../../../../core/storage/storage_remote_data_source.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/mascot.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../models/mascot_model.dart';

class MascotRepositoryImpl implements MascotRepository {
  const MascotRepositoryImpl({
    required MascotRemoteDataSource remote,
    required StorageRemoteDataSource storage,
    required GalleryLocalDataSource gallery,
  }) : _remote = remote,
       _storage = storage,
       _gallery = gallery;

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

    final imageUrl = await _storage.uploadImage(
      file: File(imagePath),
      path: path,
      onProgress: onProgress,
    );

    try {
      await _remote.saveMascot(
        mascotId: mascotId,
        data: MascotModel.newMascotDocument(
          userId: owner.uid,
          imageUrl: imageUrl,
          storagePath: path,
        ),
      );
    } catch (_) {
      try {
        await _storage.delete(path);
      } catch (_) {}
      rethrow;
    }

    return Mascot(
      id: mascotId,
      ownerId: owner.uid,
      imageUrl: imageUrl,
      storagePath: path,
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

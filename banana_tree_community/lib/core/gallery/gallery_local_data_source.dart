import 'dart:typed_data';

import 'package:gal/gal.dart';

import '../errors/exceptions.dart';

abstract interface class GalleryLocalDataSource {
  /// Görseli cihazın galerisine kaydeder; gerekiyorsa izin ister.
  Future<void> saveImage(Uint8List bytes, {required String name});
}

class GalleryLocalDataSourceImpl implements GalleryLocalDataSource {
  @override
  Future<void> saveImage(Uint8List bytes, {required String name}) async {
    // Önce izin var mı bak; yoksa iste. || kısa devre yapar:
    // izin zaten varsa requestPermission hiç çağrılmaz.
    final granted = await Gal.hasPermission() || await Gal.requestPermission();
    if (!granted) throw const GalleryPermissionDeniedException();

    await Gal.putImageBytes(bytes, name: name);
  }
}

import 'package:flutter/foundation.dart';

import '../../domain/entities/home_banner.dart';
import '../../domain/repositories/home_banner_repository.dart';
import '../datasources/remote_config_data_source.dart';

class HomeBannerRepositoryImpl implements HomeBannerRepository {
  const HomeBannerRepositoryImpl(this._remote);
  final RemoteConfigDataSource _remote;

  @override
  Stream<HomeBanner> watchHomeBanner() async* {
    await _remote.setup();

    // 1. Hemen: varsayılan ya da önceki açılıştan kalan değerler
    yield _remote.readHomeBanner();

    // 2. Sunucudan güncelini çek. Hata olursa eldekiyle devam.
    try {
      await _remote.fetchAndActivate();
      yield _remote.readHomeBanner();
    } catch (e) {
      debugPrint(
        '⚙️ Remote Config alınamadı, mevcut değerler kullanılıyor: $e',
      );
    }

    // 3. Console'daki her değişikliği canlı olarak yansıt.
    yield* _remote.onUpdated
        .handleError(
          (Object e) =>
              debugPrint('⚙️ Remote Config canlı güncelleme hatası: $e'),
        )
        .map((_) => _remote.readHomeBanner());
  }
}

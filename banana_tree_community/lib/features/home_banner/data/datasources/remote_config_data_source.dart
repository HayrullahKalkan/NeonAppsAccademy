import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/home_banner.dart';

/// Console'daki parametre adlarıyla BİREBİR aynı olmalı.
abstract final class RemoteConfigKeys {
  static const homeTitle = 'home_title';
  static const homeYear = 'home_year';
  static const bannerImageUrl = 'banner_image_url';
  static const isBannerHidden = 'is_banner_hidden';
}

abstract interface class RemoteConfigDataSource {
  /// Ayarları ve varsayılan değerleri yükler (ağ gerektirmez).
  Future<void> setup();

  /// Sunucudan yeni değerleri çeker ve etkinleştirir.
  Future<void> fetchAndActivate();

  /// Şu an etkin olan değerleri okur.
  HomeBanner readHomeBanner();

  /// Console'da yayınlanan her değişiklikte (etkinleştirildikten sonra) tetiklenir.
  Stream<void> get onUpdated;
}

class RemoteConfigDataSourceImpl implements RemoteConfigDataSource {
  RemoteConfigDataSourceImpl({FirebaseRemoteConfig? remoteConfig})
    : _rc = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _rc;

  static const _defaults = <String, dynamic>{
    RemoteConfigKeys.homeTitle: 'Banana Tree Community',
    RemoteConfigKeys.homeYear: 2026,
    RemoteConfigKeys.bannerImageUrl: '',
    RemoteConfigKeys.isBannerHidden: false, // görev: varsayılan false
  };

  @override
  Future<void> setup() async {
    await _rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        // Geliştirirken her açılışta çek; canlıda en fazla saatte bir.
        minimumFetchInterval: kDebugMode
            ? Duration.zero
            : const Duration(hours: 1),
      ),
    );
    await _rc.setDefaults(_defaults);
  }

  @override
  Future<void> fetchAndActivate() => _rc.fetchAndActivate();

  @override
  HomeBanner readHomeBanner() => HomeBanner(
    title: _rc.getString(RemoteConfigKeys.homeTitle),
    year: _rc.getInt(RemoteConfigKeys.homeYear),
    imageUrl: _rc.getString(RemoteConfigKeys.bannerImageUrl),
    isImageHidden: _rc.getBool(RemoteConfigKeys.isBannerHidden),
  );

  @override
  Stream<void> get onUpdated => _rc.onConfigUpdated
      // Gelen güncelleme önce etkinleştirilmeli, yoksa get* eski değeri verir.
      .asyncMap((_) => _rc.activate())
      .map((_) {});
}

import '../entities/home_banner.dart';

abstract interface class HomeBannerRepository {
  /// Önce varsayılan/önbellekteki değeri, sonra her güncellemeyi yayınlar.
  Stream<HomeBanner> watchHomeBanner();
}

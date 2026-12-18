import '../entities/home_banner.dart';
import '../repositories/home_banner_repository.dart';

class WatchHomeBanner {
  const WatchHomeBanner(this._repository);
  final HomeBannerRepository _repository;

  Stream<HomeBanner> call() => _repository.watchHomeBanner();
}
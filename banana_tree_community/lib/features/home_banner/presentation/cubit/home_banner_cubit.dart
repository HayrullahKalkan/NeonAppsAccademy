import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/home_banner.dart';
import '../../domain/repositories/home_banner_repository.dart';
import '../../domain/usecases/watch_home_banner.dart';

/// State: null = henüz yüklenmedi, HomeBanner = gösterilecek banner.
class HomeBannerCubit extends Cubit<HomeBanner?> {
  HomeBannerCubit({required WatchHomeBanner watchHomeBanner}) : super(null) {
    _subscription = watchHomeBanner().listen(emit, onError: (_) {});
  }

  factory HomeBannerCubit.of(HomeBannerRepository repository) =>
      HomeBannerCubit(watchHomeBanner: WatchHomeBanner(repository));

  late final StreamSubscription<HomeBanner> _subscription;

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}

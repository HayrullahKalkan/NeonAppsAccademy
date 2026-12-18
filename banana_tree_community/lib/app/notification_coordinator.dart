import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/notifications/domain/entities/beacon_notification.dart';
import '../features/notifications/domain/repositories/notification_repository.dart';
import '../features/notifications/domain/usecases/get_launch_notification.dart';
import '../features/notifications/domain/usecases/register_for_notifications.dart';
import '../features/notifications/domain/usecases/unregister_from_notifications.dart';
import '../features/notifications/domain/usecases/watch_notification_taps.dart';

/// Bildirimleri oturum ve navigasyonla buluşturan uygulama düzeyi sınıf.
///
/// Neden ayrı bir sınıf? Bu iş üç şeyi birden bilmeyi gerektiriyor: oturum
/// (AuthCubit), navigasyon (GoRouter) ve bildirimler. Hiçbir feature diğerini
/// bilmemeli; onları bir araya getiren tek yer app katmanı. app.dart'ı
/// şişirmemek için bu sorumluluğu buraya ayırdık.
class NotificationCoordinator {
  NotificationCoordinator({
    required this._authCubit,
    required this._router,
    required NotificationRepository repository,
  }) : _register = RegisterForNotifications(repository),
       _unregister = UnregisterFromNotifications(repository),
       _watchTaps = WatchNotificationTaps(repository),
       _getLaunchNotification = GetLaunchNotification(repository);

  final AuthCubit _authCubit;
  final GoRouter _router;
  final RegisterForNotifications _register;
  final UnregisterFromNotifications _unregister;
  final WatchNotificationTaps _watchTaps;
  final GetLaunchNotification _getLaunchNotification;

  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<BeaconNotification>? _tapSubscription;
  AuthStatus _status = AuthStatus.unknown;

  /// Oturum henüz hazır değilken dokunulan bildirimin hedefi.
  String? _pendingRoute;

  void start() {
    _authSubscription = _authCubit.stream.listen(_onAuthChanged);
    _tapSubscription = _watchTaps().listen(_open);

    // Terminated: uygulamayı bir bildirim mi açtı?
    _getLaunchNotification()
        .then((notification) {
          if (notification != null) _open(notification);
        })
        .catchError((Object e) {
          debugPrint('🔔 Açılış bildirimi okunamadı: $e');
        });
  }

  void _onAuthChanged(AuthState state) {
    final wasAuthenticated = _status == AuthStatus.authenticated;
    final isAuthenticated = state.status == AuthStatus.authenticated;
    _status = state.status;

    if (isAuthenticated && !wasAuthenticated) {
      // Giriş yapıldı ya da oturum geri yüklendi: cihazı kaydet.
      _register(state.user!.uid)
          .then((granted) {
            if (!granted) debugPrint('🔔 Bildirim izni verilmedi.');
          })
          .catchError((Object e) {
            debugPrint('🔔 Bildirim kaydı başarısız: $e');
          });

      final pending = _pendingRoute;
      if (pending != null) {
        _pendingRoute = null;
        _navigate(pending);
      }
    } else if (wasAuthenticated &&
        state.status == AuthStatus.unauthenticated) {
      _unregister().catchError((Object e) {
        debugPrint('🔔 Bildirim kaydı silinemedi: $e');
      });
    }
  }

  void _open(BeaconNotification notification) {
    final postId = notification.postId;
    final route = postId != null
        ? AppRoutes.postDetail(postId)
        : AppRoutes.notifications;

    if (_status == AuthStatus.authenticated) {
      _navigate(route);
    } else {
      // Uygulama yeni açılıyor ya da kullanıcı giriş yapmamış: girişten sonra git.
      _pendingRoute = route;
    }
  }

  /// Router, oturum değişikliğinde kendi yönlendirmesini (splash → feed) bir
  /// sonraki karede yapar. Bizim gidişimiz onun ÜSTÜNE eklensin diye o kare
  /// bittikten sonra çalışıyoruz.
  void _navigate(String route) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Sekmeye "go" (alt menüye geçiş), detay sayfasına "push" (geri dönülebilir).
      if (route == AppRoutes.notifications) {
        _router.go(route);
      } else {
        _router.push(route);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> dispose() async {
    await _authSubscription?.cancel();
    await _tapSubscription?.cancel();
  }
}

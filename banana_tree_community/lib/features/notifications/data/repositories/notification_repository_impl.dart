import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/guard.dart';
import '../../domain/entities/beacon_notification.dart';
import '../../domain/entities/inbox_item.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_channels.dart';
import '../datasources/notification_inbox_local_data_source.dart';
import '../datasources/push_notification_data_source.dart';
import '../datasources/token_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({
    required this._push,
    required this._tokens,
    required this._inbox,
  }) {
    // Uygulama ömrü boyunca yaşayan tek örnek (main.dart); abonelikler
    // kapatılmıyor çünkü kaynakları da uygulamayla birlikte yaşıyor.
    _push.receivedNotifications.listen((n) => _inbox.add(n, isRead: false));
    _push.openedNotifications.listen((n) => _inbox.add(n, isRead: true));
  }

  final PushNotificationDataSource _push;
  final TokenRemoteDataSource _tokens;
  final NotificationInboxLocalDataSource _inbox;
  StreamSubscription<String>? _tokenRefreshSubscription;

  @override
  Future<bool> registerDevice(String uid) => guardFirebase(() async {
    final granted = await _push.requestPermission();
    if (!granted) return false;

    final token = await _push.getToken();
    if (token != null) await _tokens.saveToken(uid: uid, token: token);

    // Etheria: "tüm vatandaşlar" = bu topic'e abone olan tüm cihazlar.
    await _push.subscribeToTopic(NotificationChannels.allCitizensTopic);

    // Token değişirse (uygulama verisi silindi, yeniden yüklendi...) güncelle.
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = _push.onTokenRefresh.listen(
      (newToken) => _tokens
          .saveToken(uid: uid, token: newToken)
          .catchError((Object e) => debugPrint('🔔 Token kaydedilemedi: $e')),
    );
    return true;
  });

  /// Çıkışta Firestore'daki token belgesini silmiyoruz: oturum kapandıktan sonra
  /// Rules buna izin vermez. Bunun yerine token'ı FCM tarafında geçersiz kılıyoruz;
  /// Firestore'da kalan eski token'a gönderim yapılamaz.
  @override
  Future<void> unregisterDevice() => guardFirebase(() async {
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
    await _push.unsubscribeFromTopic(NotificationChannels.allCitizensTopic);
    await _push.deleteToken();
  });

  @override
  Stream<BeaconNotification> watchNotificationTaps() =>
      _push.openedNotifications;

  @override
  Future<BeaconNotification?> getLaunchNotification() async {
    final notification = await _push.launchNotification();
    if (notification != null) _inbox.add(notification, isRead: true);
    return notification;
  }

  @override
  Stream<List<InboxItem>> watchInbox() => _inbox.watch();

  @override
  void markInboxRead() => _inbox.markAllRead();

  @override
  Future<String?> currentToken() => _push.getToken();
}

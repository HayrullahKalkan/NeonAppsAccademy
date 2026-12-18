import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/entities/beacon_notification.dart';
import '../models/beacon_notification_model.dart';
import 'notification_channels.dart';

/// FCM ve cihazın bildirim sistemiyle konuşan TEK sınıf.
abstract interface class PushNotificationDataSource {
  /// Kanalları oluşturur ve FCM dinleyicilerini kurar. main() içinde bir kez.
  Future<void> initialize();

  Future<bool> requestPermission();
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
  Future<void> deleteToken();

  /// Ön planda ya da arka planda dokunulan bildirimler.
  Stream<BeaconNotification> get openedNotifications;

  /// Uygulama AÇIKKEN gelen bildirimler (bildirim kutusu için).
  Stream<BeaconNotification> get receivedNotifications;

  /// Uygulama kapalıyken dokunulup uygulamayı açan bildirim.
  Future<BeaconNotification?> launchNotification();
}

class PushNotificationDataSourceImpl implements PushNotificationDataSource {
  PushNotificationDataSourceImpl({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _local = localNotifications ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  final _openedController = StreamController<BeaconNotification>.broadcast();
  final _receivedController =
      StreamController<BeaconNotification>.broadcast();

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> initialize() async {
    // 1. Yerel bildirim eklentisi: ön planda gösterdiğimiz bildirimlere
    //    dokunulduğunda payload'ı geri alırız.
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // İzni FCM istiyor; burada ikinci kez sormasın.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final notification = BeaconNotificationModel.fromPayload(
          response.payload,
        );
        if (notification != null) _openedController.add(notification);
      },
    );

    // 2. Kanalları uygulama ilk açıldığında oluştur. Arka planda ve uygulama
    //    kapalıyken gelen bildirimleri SİSTEM gösterir ve bu kanalları kullanır.
    final android = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(NotificationChannels.general);
    await android?.createNotificationChannel(NotificationChannels.alerts);

    // 3. iOS ön planda bildirimi kendisi gösterebilir; Android gösteremez.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // 4. Ön plan: FCM Android'de bildirimi göstermez, biz gösteririz.
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    // 5. Arka plan: sistemin gösterdiği bildirime dokunuldu.
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _openedController.add(
        BeaconNotificationModel.fromRemoteMessage(message),
      ),
    );
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    debugPrint('🔔 Ön planda bildirim: ${message.messageId}');
    final notification = BeaconNotificationModel.fromRemoteMessage(message);
    _receivedController.add(notification);
    if (!_isAndroid) return; // iOS'ta sistem gösteriyor (adım 3)

    await _local.show(
      id: (message.messageId ?? '${DateTime.now()}').hashCode & 0x7fffffff,
      title: notification.isHighPriority
          ? '⚠️ ${notification.title}'
          : notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: notification.isHighPriority
            ? _alertDetails(notification)
            : _generalDetails,
      ),
      payload: BeaconNotificationModel.toPayload(notification),
    );
  }

  static final _generalDetails = AndroidNotificationDetails(
    NotificationChannels.general.id,
    NotificationChannels.general.name,
    channelDescription: NotificationChannels.general.description,
  );

  /// Etheria görevi: yüksek öncelikli uyarılar diğerlerinden ayrışmalı.
  AndroidNotificationDetails _alertDetails(BeaconNotification notification) =>
      AndroidNotificationDetails(
        NotificationChannels.alerts.id,
        NotificationChannels.alerts.name,
        channelDescription: NotificationChannels.alerts.description,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        color: NotificationChannels.alertColor,
        ticker: 'Beacon uyarısı',
        styleInformation: BigTextStyleInformation(
          notification.body,
          summaryText: 'Yüksek öncelikli uyarı',
        ),
      );

  @override
  Future<bool> requestPermission() async {
    // Android 13+ için POST_NOTIFICATIONS iznini de bu çağrı ister.
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  // firebase_messaging 17, token API'lerini Firebase Installation ID (FID)
  // tabanlı register()/onRegistered lehine kullanımdan kaldırdı. Bu bir ad
  // değişikliği değil: FID modu Android'de manifest ayarı gerektiriyor ve
  // açıldığında getToken() çalışmıyor. Token API'leri hâlâ çalıştığı için
  // BİLİNÇLİ olarak kullanmaya devam ediyoruz (karar defterine bakın).

  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Future<void> subscribeToTopic(String topic) =>
      _messaging.subscribeToTopic(topic);

  @override
  Future<void> unsubscribeFromTopic(String topic) =>
      _messaging.unsubscribeFromTopic(topic);

  @override
  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  Stream<BeaconNotification> get openedNotifications =>
      _openedController.stream;

  @override
  Stream<BeaconNotification> get receivedNotifications =>
      _receivedController.stream;

  @override
  Future<BeaconNotification?> launchNotification() async {
    // a) Sistemin gösterdiği FCM bildirimi uygulamayı açtı (terminated).
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      return BeaconNotificationModel.fromRemoteMessage(initial);
    }
    // b) Bizim gösterdiğimiz yerel bildirim uygulamayı açtı.
    final details = await _local.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      return BeaconNotificationModel.fromPayload(
        details!.notificationResponse?.payload,
      );
    }
    return null;
  }
}

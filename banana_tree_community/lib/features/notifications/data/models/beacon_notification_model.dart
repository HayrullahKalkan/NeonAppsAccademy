import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/entities/beacon_notification.dart';
import '../datasources/notification_channels.dart';

/// FCM mesajı ⇄ BeaconNotification ⇄ yerel bildirim payload'ı dönüşümleri.
abstract final class BeaconNotificationModel {
  /// Console'da "Additional options → Custom data" ile gönderilen anahtarlar.
  static const priorityKey = 'priority';
  static const postIdKey = 'postId';

  static BeaconNotification fromRemoteMessage(RemoteMessage message) {
    final data = message.data;
    final channelId = message.notification?.android?.channelId;
    return BeaconNotification(
      title:
          message.notification?.title ??
          data['title'] as String? ??
          'Banana Tree',
      body: message.notification?.body ?? data['body'] as String? ?? '',
      // İki yoldan biri yeterli: veri alanı ya da Console'da seçilen kanal.
      isHighPriority:
          data[priorityKey] == 'high' ||
          channelId == NotificationChannels.alerts.id,
      postId: _nonEmpty(data[postIdKey] as String?),
      id: message.messageId,
    );
  }

  /// Yerel bildirime dokununca geri almak için bildirimi metne çevirir.
  static String toPayload(BeaconNotification notification) => jsonEncode({
    'title': notification.title,
    'body': notification.body,
    priorityKey: notification.isHighPriority ? 'high' : 'normal',
    postIdKey: notification.postId,
    'id': notification.id,
  });

  static BeaconNotification? fromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return BeaconNotification(
        title: map['title'] as String? ?? '',
        body: map['body'] as String? ?? '',
        isHighPriority: map[priorityKey] == 'high',
        postId: _nonEmpty(map[postIdKey] as String?),
        id: map['id'] as String?,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  static String? _nonEmpty(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();
}

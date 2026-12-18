import 'package:banana_tree_community/features/notifications/data/models/beacon_notification_model.dart';
import 'package:banana_tree_community/features/notifications/domain/entities/beacon_notification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fromRemoteMessage', () {
    test('Console\'dan gelen normal bildirim', () {
      const message = RemoteMessage(
        notification: RemoteNotification(title: 'Duyuru', body: 'Merhaba'),
      );
      expect(
        BeaconNotificationModel.fromRemoteMessage(message),
        const BeaconNotification(title: 'Duyuru', body: 'Merhaba'),
      );
    });

    test('priority=high verisi yüksek öncelikli sayılır ve postId taşınır', () {
      const message = RemoteMessage(
        data: {'priority': 'high', 'postId': 'abc123'},
        notification: RemoteNotification(
          title: 'Danger: Storm Approaching the Southern Isles!',
          body: 'Güvenli bir yere geç.',
        ),
      );
      final result = BeaconNotificationModel.fromRemoteMessage(message);
      expect(result.isHighPriority, isTrue);
      expect(result.postId, 'abc123');
    });

    test('Console\'da beacon_alerts kanalı seçilirse yüksek öncelikli sayılır', () {
      const message = RemoteMessage(
        notification: RemoteNotification(
          title: 'Uyarı',
          body: '...',
          android: AndroidNotification(channelId: 'beacon_alerts'),
        ),
      );
      expect(
        BeaconNotificationModel.fromRemoteMessage(message).isHighPriority,
        isTrue,
      );
    });

    test('boş postId yok sayılır', () {
      const message = RemoteMessage(
        data: {'postId': '  '},
        notification: RemoteNotification(title: 't', body: 'b'),
      );
      expect(BeaconNotificationModel.fromRemoteMessage(message).postId, isNull);
    });
  });

  group('payload', () {
    test('toPayload → fromPayload aynı bildirimi geri verir', () {
      const original = BeaconNotification(
        title: 'Fırtına',
        body: 'Güney adaları',
        isHighPriority: true,
        postId: 'p1',
      );
      final payload = BeaconNotificationModel.toPayload(original);
      expect(BeaconNotificationModel.fromPayload(payload), original);
    });

    test('bozuk ya da boş payload null döner, uygulama çökmez', () {
      expect(BeaconNotificationModel.fromPayload(null), isNull);
      expect(BeaconNotificationModel.fromPayload(''), isNull);
      expect(BeaconNotificationModel.fromPayload('bu json değil'), isNull);
      expect(BeaconNotificationModel.fromPayload('[1,2,3]'), isNull);
    });
  });
}

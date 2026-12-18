import 'package:banana_tree_community/features/notifications/data/datasources/notification_inbox_local_data_source.dart';
import 'package:banana_tree_community/features/notifications/domain/entities/beacon_notification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late NotificationInboxLocalDataSource inbox;

  setUp(() => inbox = NotificationInboxLocalDataSource());

  const storm = BeaconNotification(
    title: 'Danger: Storm Approaching the Southern Isles!',
    body: 'Güvenli bir yere geç.',
    isHighPriority: true,
    id: 'm1',
  );
  const news = BeaconNotification(title: 'Duyuru', body: 'Merhaba', id: 'm2');

  test('en yeni bildirim en üstte', () {
    inbox
      ..add(storm, isRead: false)
      ..add(news, isRead: false);
    expect(inbox.items.map((i) => i.notification), [news, storm]);
  });

  test('ön planda gelip sonra dokunulan bildirim iki kez eklenmez', () {
    inbox
      ..add(storm, isRead: false)
      ..add(storm, isRead: true);
    expect(inbox.items, hasLength(1));
    expect(inbox.items.single.isRead, isTrue);
  });

  test('kimliği olmayan bildirimler ayrı ayrı eklenir', () {
    const noId = BeaconNotification(title: 't', body: 'b');
    inbox
      ..add(noId, isRead: false)
      ..add(noId, isRead: false);
    expect(inbox.items, hasLength(2));
  });

  test('markAllRead hepsini okundu yapar ve akışa yayınlar', () async {
    inbox.add(news, isRead: false);
    final next = inbox.watch().skip(1).first;
    inbox.markAllRead();
    expect((await next).every((i) => i.isRead), isTrue);
  });

  test('watch önce mevcut listeyi verir', () async {
    inbox.add(news, isRead: false);
    expect(await inbox.watch().first, hasLength(1));
  });

  test('en fazla 50 bildirim tutulur', () {
    for (var i = 0; i < 60; i++) {
      inbox.add(BeaconNotification(title: '$i', body: '', id: '$i'), isRead: false);
    }
    expect(inbox.items, hasLength(50));
    expect(inbox.items.first.notification.title, '59');
  });
}

import 'dart:async';

import '../../domain/entities/beacon_notification.dart';
import '../../domain/entities/inbox_item.dart';

/// Bu oturumda uygulamanın gördüğü bildirimler (bellekte).
///
/// Neden bellekte? Bildirimler FCM ile topic'e gönderiliyor; sunucuda
/// kullanıcıya ait bir bildirim listesi YOK. Olmayan bir arka ucu taklit etmek
/// yerine uygulamanın gerçekten aldığı bildirimleri gösteriyoruz.
/// Sınır: uygulama kapanınca liste sıfırlanır; arka planda gelip dokunulmayan
/// bildirimler (Dart koduna hiç ulaşmadığı için) listede yer almaz.
class NotificationInboxLocalDataSource {
  static const _maxItems = 50;

  final _controller = StreamController<List<InboxItem>>.broadcast();
  List<InboxItem> _items = const [];

  List<InboxItem> get items => _items;

  /// Önce mevcut listeyi, sonra her değişikliği verir. Dinlemeye başlandığı
  /// AN değişikliklere abone olur; arada gelen bir bildirim kaçmaz.
  Stream<List<InboxItem>> watch() {
    StreamSubscription<List<InboxItem>>? subscription;
    late final StreamController<List<InboxItem>> output;
    output = StreamController<List<InboxItem>>(
      onListen: () {
        output.add(_items);
        subscription = _controller.stream.listen(output.add);
      },
      onCancel: () => subscription?.cancel(),
    );
    return output.stream;
  }

  void add(BeaconNotification notification, {required bool isRead}) {
    final id = notification.id;
    final existingIndex = id == null
        ? -1
        : _items.indexWhere((item) => item.notification.id == id);

    if (existingIndex != -1) {
      // Ön planda gelmiş, şimdi dokunuldu: yenisini ekleme, okundu yap.
      if (isRead && !_items[existingIndex].isRead) {
        _emit([
          for (var i = 0; i < _items.length; i++)
            i == existingIndex ? _items[i].markRead() : _items[i],
        ]);
      }
      return;
    }

    final item = InboxItem(
      notification: notification,
      receivedAt: DateTime.now(),
      isRead: isRead,
    );
    _emit([item, ..._items].take(_maxItems).toList());
  }

  void markAllRead() {
    if (_items.every((item) => item.isRead)) return;
    _emit([for (final item in _items) item.markRead()]);
  }

  void _emit(List<InboxItem> items) {
    _items = List.unmodifiable(items);
    _controller.add(_items);
  }
}

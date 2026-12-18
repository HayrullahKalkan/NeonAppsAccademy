import 'package:equatable/equatable.dart';

import 'beacon_notification.dart';

/// Bildirimler ekranındaki bir satır.
///
/// Bildirimin kendisinden (BeaconNotification) ayrı tutuldu: "ne zaman geldi"
/// ve "okundu mu" bilgisi bildirime değil, kutuya ait.
class InboxItem extends Equatable {
  const InboxItem({
    required this.notification,
    required this.receivedAt,
    this.isRead = false,
  });

  final BeaconNotification notification;
  final DateTime receivedAt;
  final bool isRead;

  InboxItem markRead() =>
      InboxItem(notification: notification, receivedAt: receivedAt, isRead: true);

  @override
  List<Object?> get props => [notification, receivedAt, isRead];
}

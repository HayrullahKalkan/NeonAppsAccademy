import '../entities/beacon_notification.dart';
import '../entities/inbox_item.dart';

abstract interface class NotificationRepository {
  /// İzin ister, cihaz token'ını kullanıcıya bağlar ve topluluk topic'ine abone olur.
  /// Kullanıcı izin vermezse false döner.
  Future<bool> registerDevice(String uid);

  /// Çıkışta: topic aboneliğini bırakır ve cihaz token'ını geçersiz kılar.
  Future<void> unregisterDevice();

  /// Uygulama açıkken ya da arka plandayken dokunulan bildirimler.
  Stream<BeaconNotification> watchNotificationTaps();

  /// Uygulama KAPALIYKEN dokunulup uygulamayı açan bildirim (yoksa null).
  Future<BeaconNotification?> getLaunchNotification();

  /// Bu oturumda alınan bildirimler, en yeni önce.
  Stream<List<InboxItem>> watchInbox();

  void markInboxRead();

  /// Geliştirici araçları: Console'dan tek cihaza test göndermek için.
  Future<String?> currentToken();
}

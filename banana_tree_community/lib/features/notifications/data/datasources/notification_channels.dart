import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Android 8+ bildirim kanalları. Önem düzeyi, ses ve titreşim KANALA aittir
/// ve kanal oluşturulduktan sonra uygulama tarafından değiştirilemez.
abstract final class NotificationChannels {
  /// Varsayılan kanal. AndroidManifest'teki
  /// default_notification_channel_id değeriyle AYNI olmalı.
  static const general = AndroidNotificationChannel(
    'beacon_general',
    'Topluluk bildirimleri',
    description: 'Duyurular ve genel topluluk bildirimleri',
    importance: Importance.defaultImportance,
  );

  /// Etheria görevi: yüksek öncelikli uyarılar (fırtına uyarısı gibi).
  /// Importance.max → ekranın üstünde açılır (heads-up), ses ve titreşimle.
  static const alerts = AndroidNotificationChannel(
    'beacon_alerts',
    'Beacon uyarıları',
    description: 'Fırtına uyarısı gibi acil ve yüksek öncelikli bildirimler',
    importance: Importance.max,
  );

  /// Yüksek öncelikli uyarıların rengi (açık hâldeyken gösterilen bildirimde).
  static const alertColor = Color(0xFFD32F2F);

  /// Her cihazın abone olduğu topic: "tüm vatandaşlara" gönderim.
  static const allCitizensTopic = 'all_citizens';
}

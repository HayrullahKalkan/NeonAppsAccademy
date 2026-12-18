import 'package:equatable/equatable.dart';

/// Etheria görevi: uygulamanın tanıdığı bildirim.
/// FCM'in RemoteMessage sınıfı burada yok; domain Firebase'i tanımaz.
class BeaconNotification extends Equatable {
  const BeaconNotification({
    required this.title,
    required this.body,
    this.isHighPriority = false,
    this.postId,
    this.id,
  });

  final String title;
  final String body;

  /// Fırtına uyarısı gibi öne çıkması gereken bildirimler.
  final bool isHighPriority;

  /// Doluysa bildirime dokununca o gönderinin detay sayfası açılır.
  final String? postId;

  /// FCM mesaj kimliği. Aynı bildirimin kutuya iki kez girmesini önler
  /// (ön planda gelir + sonra dokunulur). Console testlerinde de dolu gelir.
  final String? id;

  @override
  List<Object?> get props => [title, body, isHighPriority, postId, id];
}

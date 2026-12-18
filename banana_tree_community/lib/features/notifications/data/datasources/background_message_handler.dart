import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../../firebase_options.dart';

/// Uygulama arka plandayken ya da KAPALIYKEN gelen mesajlar için.
///
/// Bu fonksiyon uygulamanın arayüzünden bağımsız, ayrı bir Dart isolate'inde
/// çalışır; bu yüzden:
///  - sınıf metodu değil, en üst düzey (top-level) bir fonksiyon olmalı,
///  - @pragma('vm:entry-point') ile işaretlenmeli (release derlemesinde
///    "kullanılmıyor" diye silinmesin),
///  - Firebase'i kendisi başlatmalı.
///
/// "notification" içeren mesajları zaten SİSTEM gösterir; burada gösterim
/// yapmıyoruz. Bu fonksiyon sadece veri işlemek için bir kanca.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('🔔 Arka planda bildirim alındı: ${message.messageId}');
}

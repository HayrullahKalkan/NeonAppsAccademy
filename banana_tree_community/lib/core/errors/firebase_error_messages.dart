import 'package:firebase_core/firebase_core.dart';

/// Auth, Firestore ve Storage hatalarını kullanıcı mesajına çevirir.
/// FirebaseAuthException da bir FirebaseException olduğu için hepsi buradan geçer.
String firebaseErrorMessage(FirebaseException e) => switch (e.code) {
  // Auth
  'email-already-in-use' => 'Bu e-posta adresi zaten kayıtlı.',
  'invalid-email' => 'Geçersiz e-posta adresi.',
  'weak-password' => 'Şifre çok zayıf.',
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'E-posta veya şifre hatalı.',
  'user-disabled' => 'Bu hesap devre dışı bırakılmış.',
  'too-many-requests' => 'Çok fazla deneme yaptın, biraz bekle.',
  // Ortak (Firestore + Storage)
  'permission-denied' || 'unauthorized' => 'Bu işlem için yetkin yok.',
  'unavailable' || 'network-request-failed' =>
    'Sunucuya ulaşılamıyor. İnternet bağlantını kontrol et.',
  'canceled' => 'İşlem iptal edildi.',
  'quota-exceeded' => 'Depolama kotası doldu.',
  'object-not-found' => 'Dosya bulunamadı.',
  _ => 'Bir hata oluştu (${e.code}).',
};

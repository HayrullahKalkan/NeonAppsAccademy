import 'package:flutter/material.dart';

/// Banana Tree Community renk paleti. Ekranlarda renk kodu yazılmaz;
/// renkler buradan ya da Theme.of(context).colorScheme'dan okunur.
abstract final class AppColors {
  // Marka
  static const primary = Color(0xFF2F6B3B); // botanik yeşil
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFDCEBD9);
  static const onPrimaryContainer = Color(0xFF173A1F);
  static const secondary = Color(0xFFD9A93B); // olgun muz sarısı (vurgu)
  static const onSecondary = Color(0xFF2B2108);

  // Yüzeyler
  static const background = Color(0xFFFAF8F3); // sıcak kırık beyaz
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF1EEE6); // görsel yer tutucu, alan dolgusu

  // Metin
  static const textPrimary = Color(0xFF1C1F1A);
  static const textSecondary = Color(0xFF6B7166);

  // Çizgiler
  static const divider = Color(0xFFE7E3D9);

  // Durum
  static const error = Color(0xFFB3261E);
  static const like = Color(0xFFE0475B);
  static const alert = Color(0xFFD32F2F); // yüksek öncelikli bildirim
}

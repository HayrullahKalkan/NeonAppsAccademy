import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tipografi ölçeği. Sistem yazı tipi kullanılır (ek paket yok);
/// hiyerarşi boyut ve kalınlıkla kurulur.
abstract final class AppTypography {
  static const _base = TextStyle(color: AppColors.textPrimary, height: 1.35);

  static final textTheme = TextTheme(
    headlineSmall: _base.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
    titleLarge: _base.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
    titleMedium: _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    bodyLarge: _base.copyWith(fontSize: 16),
    bodyMedium: _base.copyWith(fontSize: 14),
    bodySmall: _base.copyWith(fontSize: 12, color: AppColors.textSecondary),
    labelLarge: _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
    labelSmall: _base.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
  );

  /// Uygulama başlığındaki marka yazısı.
  static const brand = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.primary,
  );
}

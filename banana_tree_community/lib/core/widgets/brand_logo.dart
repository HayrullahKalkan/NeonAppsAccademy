import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Uygulamanın marka işareti: yaprak ikonu + "Banana Tree".
/// Açılış, giriş ekranları ve ana sayfa başlığı aynı işareti kullanır.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.large = false});

  /// Açılış ekranında büyük ve dikey; diğer yerlerde satır içi.
  final bool large;

  static const _iconSizeLarge = 56.0;

  @override
  Widget build(BuildContext context) {
    if (large) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.eco, size: _iconSizeLarge, color: AppColors.primary),
          SizedBox(height: AppSpacing.lg),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Banana Tree', style: AppTypography.brand),
          ),
        ],
      );
    }
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.eco, color: AppColors.primary),
        SizedBox(width: AppSpacing.sm),
        // Büyük yazı boyutunda dar ekrana sığmazsa logo küçülür; taşmaz ve
        // kesilmez (bir logonun "Banana Tr…" diye kesilmesi kötü görünür).
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Banana Tree', style: AppTypography.brand),
          ),
        ),
      ],
    );
  }
}

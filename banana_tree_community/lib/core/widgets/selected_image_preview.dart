import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Galeriden seçilen fotoğrafın kare önizlemesi. Fotoğraf yoksa dokunulunca
/// seçim başlatan bir alan gösterir. Gönderi ve maskot ekranları kullanır.
class SelectedImagePreview extends StatelessWidget {
  const SelectedImagePreview({
    super.key,
    required this.imagePath,
    required this.onTap,
    this.placeholderLabel = 'Galeriden fotoğraf seç',
  });

  final String? imagePath;

  /// Yükleme sırasında null verilir; alan dokunulmaz olur.
  final VoidCallback? onTap;
  final String placeholderLabel;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: path == null
              ? _placeholder(context)
              : Image.file(File(path), fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.add_photo_alternate_outlined,
          size: 48,
          color: AppColors.primary,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(placeholderLabel, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}

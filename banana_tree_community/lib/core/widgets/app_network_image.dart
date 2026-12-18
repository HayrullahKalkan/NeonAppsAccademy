import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Önbellekli ağ görseli: yükleniyor ve hata durumları tek yerde.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final String url;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // Boş adres (ör. Remote Config'te görsel yok) ağ isteğine gitmesin.
    if (url.isEmpty) return const ColoredBox(color: AppColors.surfaceMuted);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 200),
        placeholder: (context, url) =>
            const ColoredBox(color: AppColors.surfaceMuted),
        errorWidget: (context, url, error) => const ColoredBox(
          color: AppColors.surfaceMuted,
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

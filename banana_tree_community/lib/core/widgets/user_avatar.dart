import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_network_image.dart';

/// Profil fotoğrafı; fotoğraf yoksa kullanıcı adının baş harfi.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.size = 36,
  });

  final String name;
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return Semantics(
      label: '$name profil fotoğrafı',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: (url == null || url.isEmpty)
              ? ColoredBox(
                  color: AppColors.primaryContainer,
                  child: Center(
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: size * 0.42,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                )
              : AppNetworkImage(url: url),
        ),
      ),
    );
  }
}

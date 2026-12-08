import 'package:flutter/material.dart';
import 'package:melody_maker/core/theme/app_theme.dart';

class MusicCover extends StatelessWidget {
  final String imageUrl;
  final double size;
  final double borderRadius;

  const MusicCover({
    super.key,
    required this.imageUrl,
    this.size = 64,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: imageUrl.isEmpty
            ? _buildPlaceholder()
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return _buildPlaceholder();
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) {
                    return child;
                  }

                  return _buildPlaceholder();
                },
              ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return const ColoredBox(
      color: AppTheme.surface,
      child: Center(
        child: Icon(Icons.music_note_rounded, color: AppTheme.primary),
      ),
    );
  }
}

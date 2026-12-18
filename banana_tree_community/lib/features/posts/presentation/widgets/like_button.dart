import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Kalp ikonu: durum değişince küçük bir "pop" animasyonu yapar.
class LikeButton extends StatelessWidget {
  const LikeButton({super.key, required this.isLiked, required this.onPressed});

  final bool isLiked;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isLiked ? 'Beğeniyi geri al' : 'Beğen',
      onPressed: onPressed,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isLiked ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(isLiked),
          color: isLiked ? AppColors.like : AppColors.textPrimary,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import 'like_button.dart';

/// Görselin altındaki eylem satırı. Sadece çalışan eylemler var:
/// beğen ve yorumlar (paylaş yok, çünkü gerçek bir paylaşım akışı yok).
class PostActions extends StatelessWidget {
  const PostActions({
    super.key,
    required this.isLiked,
    required this.onLikePressed,
    this.onCommentsPressed,
  });

  final bool isLiked;
  final VoidCallback onLikePressed;
  final VoidCallback? onCommentsPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          LikeButton(isLiked: isLiked, onPressed: onLikePressed),
          IconButton(
            tooltip: 'Yorumlar',
            onPressed: onCommentsPressed,
            icon: const Icon(Icons.mode_comment_outlined),
          ),
        ],
      ),
    );
  }
}

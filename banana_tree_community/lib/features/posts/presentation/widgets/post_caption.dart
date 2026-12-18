import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_ago.dart';
import '../../domain/entities/post.dart';

/// Eylem satırının altı: beğeni sayısı, açıklama, yorumlara bağlantı, zaman.
class PostCaption extends StatelessWidget {
  const PostCaption({
    super.key,
    required this.post,
    required this.likeCount,
    this.onCommentsTap,
    this.showCommentsLink = true,
  });

  final Post post;

  /// İyimser güncelleme dahil ekranda gösterilecek sayı (PostLikeState).
  final int likeCount;
  final VoidCallback? onCommentsTap;
  final bool showCommentsLink;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (likeCount > 0)
            Text('$likeCount beğeni', style: textTheme.titleSmall),
          if (post.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${post.authorUsername} ',
                    style: textTheme.titleSmall,
                  ),
                  TextSpan(text: post.description),
                ],
              ),
              style: textTheme.bodyMedium,
            ),
          ],
          if (showCommentsLink)
            InkWell(
              onTap: onCommentsTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  'Yorumları gör',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(timeAgo(post.createdAt), style: textTheme.labelSmall),
        ],
      ),
    );
  }
}

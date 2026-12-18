import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../domain/entities/post.dart';

/// Gönderinin üst satırı: yazarın fotoğrafı ve kullanıcı adı.
class PostHeader extends StatelessWidget {
  const PostHeader({super.key, required this.post, this.onTap});

  final Post post;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            UserAvatar(name: post.authorUsername, photoUrl: post.authorPhotoUrl),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                post.authorUsername,
                style: Theme.of(context).textTheme.titleSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

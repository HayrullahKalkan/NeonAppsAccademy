import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../domain/entities/user_profile.dart';

/// Profil üst bölümü. Sadece GERÇEK veri: gönderi sayısı var; takipçi gibi
/// uygulamada olmayan özellikler için sayı gösterilmez.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.postCount,
    this.isTeamMember = false,
    this.action,
  });

  final UserProfile profile;
  final int? postCount;
  final bool isTeamMember;

  /// Kendi profilinde "Profili düzenle"; başkasınınkinde yok.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bio = profile.bio;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                name: profile.username,
                photoUrl: profile.photoUrl,
                size: 84,
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.nameToShow,
                      style: theme.textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Görünen ad varsa kullanıcı adı altında ayrıca görünür;
                    // yoksa üstteki ad zaten kullanıcı adıdır.
                    if (profile.nameToShow != profile.username) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '@${profile.username}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      postCount == null ? '' : '$postCount gönderi',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isTeamMember) ...[
            const SizedBox(height: AppSpacing.md),
            const Chip(
              avatar: Icon(Icons.verified_outlined, size: 18),
              label: Text('NeonApps takım üyesi'),
              visualDensity: VisualDensity.compact,
            ),
          ],
          if (bio != null && bio.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(bio, style: theme.textTheme.bodyMedium),
          ],
          if (action != null) ...[
            const SizedBox(height: AppSpacing.lg),
            SizedBox(width: double.infinity, child: action),
          ],
        ],
      ),
    );
  }
}

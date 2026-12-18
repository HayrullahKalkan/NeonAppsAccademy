import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_ago.dart';
import '../../domain/entities/inbox_item.dart';

/// Bildirimler listesindeki bir satır. Yüksek öncelikli uyarılar (Etheria)
/// kırmızı ikon ve başlıkla ayrışır.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.item, this.onTap});

  final InboxItem item;
  final VoidCallback? onTap;

  static const _iconSize = 40.0;
  static const _unreadDotSize = 8.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notification = item.notification;
    final isAlert = notification.isHighPriority;
    final accent = isAlert ? AppColors.alert : AppColors.primary;

    // ListTile yerine kendi satırımız: gövde metni birkaç satır olabiliyor ve
    // büyük yazı boyutunda ListTile'ın sabit yükseklikleri taşabiliyor.
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _iconSize,
              height: _iconSize,
              decoration: BoxDecoration(
                color: isAlert
                    ? AppColors.alert.withValues(alpha: 0.12)
                    : AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isAlert ? Icons.warning_amber_rounded : Icons.campaign_outlined,
                color: accent,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isAlert ? AppColors.alert : null,
                    ),
                  ),
                  if (notification.body.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(notification.body, style: theme.textTheme.bodyMedium),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    timeAgo(item.receivedAt),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            if (!item.isRead)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.sm,
                  top: AppSpacing.xs,
                ),
                child: Semantics(
                  label: 'Okunmadı',
                  child: Container(
                    width: _unreadDotSize,
                    height: _unreadDotSize,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

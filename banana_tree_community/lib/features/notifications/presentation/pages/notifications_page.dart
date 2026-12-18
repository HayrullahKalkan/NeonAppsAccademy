import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/inbox_item.dart';
import '../cubit/notifications_cubit.dart';

/// Bildirimler sekmesi: bu oturumda alınan FCM bildirimleri.
/// Uydurma bildirim yok; liste boşsa boş durum gösterilir.
/// Okunmamışlar, kullanıcı bu sekmeden AYRILIRKEN okundu sayılır (AppShell);
/// böylece sekmedeyken hangilerinin yeni olduğu görülebilir.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  void _open(BuildContext context, InboxItem item) {
    final postId = item.notification.postId;
    if (postId != null) context.push(AppRoutes.postDetail(postId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: [
          BlocBuilder<NotificationsCubit, List<InboxItem>>(
            builder: (context, items) => TextButton(
              onPressed: items.any((item) => !item.isRead)
                  ? context.read<NotificationsCubit>().markAllRead
                  : null,
              child: const Text('Tümünü okundu say'),
            ),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, List<InboxItem>>(
        builder: (context, items) {
          if (items.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.notifications_none_outlined,
              title: 'Henüz bildirim yok',
              message:
                  'Topluluk duyuruları geldiğinde burada görünecek. '
                  'Liste bu oturumda alınan bildirimleri gösterir.',
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final item = items[index];
              return _NotificationTile(
                key: ValueKey(item.notification.id ?? item.receivedAt),
                item: item,
                onTap: item.notification.postId == null
                    ? null
                    : () => _open(context, item),
              );
            },
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({super.key, required this.item, this.onTap});

  final InboxItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notification = item.notification;
    final isAlert = notification.isHighPriority;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screen,
        vertical: AppSpacing.xs,
      ),
      leading: CircleAvatar(
        backgroundColor: isAlert
            ? AppColors.alert.withValues(alpha: 0.12)
            : AppColors.primaryContainer,
        foregroundColor: isAlert ? AppColors.alert : AppColors.primary,
        child: Icon(
          isAlert ? Icons.warning_amber_rounded : Icons.campaign_outlined,
        ),
      ),
      title: Text(
        notification.title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: isAlert ? AppColors.alert : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notification.body.isNotEmpty) Text(notification.body),
          const SizedBox(height: AppSpacing.xxs),
          Text(timeAgo(item.receivedAt), style: theme.textTheme.labelSmall),
        ],
      ),
      trailing: item.isRead
          ? null
          : const Icon(Icons.circle, size: 10, color: AppColors.primary),
    );
  }
}

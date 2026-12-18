import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../domain/entities/inbox_item.dart';
import '../cubit/notifications_cubit.dart';
import '../widgets/notification_tile.dart';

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
            // Metin düğmesi dar ekranda ve büyük yazıda başlığı eziyordu.
            builder: (context, items) => IconButton(
              tooltip: 'Tümünü okundu say',
              icon: const Icon(Icons.done_all),
              onPressed: items.any((item) => !item.isRead)
                  ? context.read<NotificationsCubit>().markAllRead
                  : null,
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
              return NotificationTile(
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../posts/presentation/cubit/feed_cubit.dart';
import '../../../posts/presentation/widgets/post_grid.dart';

/// Arama yokken Keşfet'te görünen son gönderiler ızgarası.
class RecentPostsGrid extends StatelessWidget {
  const RecentPostsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, state) {
        final feed = context.read<FeedCubit>();

        if (state.status == FeedStatus.loading) return const LoadingIndicator();
        if (state.status == FeedStatus.failure && state.posts.isEmpty) {
          return ErrorStateWidget(
            message: state.message ?? 'Gönderiler yüklenemedi.',
            onRetry: feed.retry,
          );
        }
        if (state.posts.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.grid_view_outlined,
            title: 'Keşfedilecek gönderi yok',
            message: 'Topluluk paylaştıkça burada görünecek.',
          );
        }
        return RefreshIndicator(
          onRefresh: feed.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              PostGridSliver(
                posts: state.posts,
                onTap: (post) => context.push(AppRoutes.postDetail(post.id)),
              ),
            ],
          ),
        );
      },
    );
  }
}

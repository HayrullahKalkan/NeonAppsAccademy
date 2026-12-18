import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../home_banner/domain/repositories/home_banner_repository.dart';
import '../../../home_banner/presentation/cubit/home_banner_cubit.dart';
import '../../../home_banner/presentation/widgets/home_banner_card.dart';
import '../../domain/repositories/post_repository.dart';
import '../cubit/feed_cubit.dart';
import '../widgets/post_card.dart';

/// Ana sayfa sekmesi: Remote Config banner'ı + canlı gönderi akışı.
class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => FeedCubit.of(context.read<PostRepository>()),
        ),
        // Eurovision görevi: Remote Config'ten gelen banner
        BlocProvider(
          create: (context) =>
              HomeBannerCubit.of(context.read<HomeBannerRepository>()),
        ),
      ],
      child: const _FeedView(),
    );
  }
}

class _FeedView extends StatelessWidget {
  const _FeedView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco),
            SizedBox(width: AppSpacing.sm),
            Text('Banana Tree', style: AppTypography.brand),
          ],
        ),
      ),
      body: BlocBuilder<FeedCubit, FeedState>(
        builder: (context, state) {
          final cubit = context.read<FeedCubit>();
          return RefreshIndicator(
            onRefresh: cubit.refresh,
            child: CustomScrollView(
              // Liste kısa olsa bile aşağı çekip yenilemek mümkün olsun.
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: HomeBannerCard()),
                ..._content(context, state, cubit),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    FeedState state,
    FeedCubit cubit,
  ) {
    if (state.status == FeedStatus.loading) {
      return const [SliverFillRemaining(child: LoadingIndicator())];
    }
    if (state.status == FeedStatus.failure && state.posts.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorStateWidget(
            message: state.message ?? 'Akış yüklenemedi.',
            onRetry: cubit.retry,
          ),
        ),
      ];
    }
    if (state.posts.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyStateWidget(
            icon: Icons.spa_outlined,
            title: 'Henüz paylaşım yok',
            message: 'İlk filizini paylaşan sen ol.',
            action: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.createPost),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Gönderi oluştur'),
            ),
          ),
        ),
      ];
    }
    return [
      SliverList.builder(
        itemCount: state.posts.length,
        itemBuilder: (context, index) {
          final post = state.posts[index];
          return PostCard(
            key: ValueKey(post.id),
            post: post,
            onAuthorTap: () => context.push(AppRoutes.userProfile(post.authorId)),
            onCommentsTap: () => context.push(AppRoutes.postDetail(post.id)),
          );
        },
      ),
    ];
  }
}

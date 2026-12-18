import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../home_banner/presentation/widgets/home_banner_card.dart';
import '../cubit/feed_cubit.dart';
import 'post_card.dart';

/// Ana sayfa gövdesi: Remote Config banner'ı + gönderi akışı.
/// Aşağı çekince akış yeniden bağlanır.
class FeedBody extends StatelessWidget {
  const FeedBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, state) => RefreshIndicator(
        onRefresh: context.read<FeedCubit>().refresh,
        child: CustomScrollView(
          // Liste kısa olsa bile aşağı çekip yenilemek mümkün olsun.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: HomeBannerCard()),
            _postsSliver(context, state),
          ],
        ),
      ),
    );
  }

  /// Akışın durumuna göre tek bir sliver: yükleniyor, hata, boş ya da liste.
  Widget _postsSliver(BuildContext context, FeedState state) {
    final hasNoPosts = state.posts.isEmpty;

    if (state.status == FeedStatus.loading) {
      return const SliverFillRemaining(child: LoadingIndicator());
    }
    if (state.status == FeedStatus.failure && hasNoPosts) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorStateWidget(
          message: state.message ?? 'Akış yüklenemedi.',
          onRetry: context.read<FeedCubit>().retry,
        ),
      );
    }
    if (hasNoPosts) {
      return SliverFillRemaining(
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
      );
    }
    return SliverList.builder(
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
    );
  }
}

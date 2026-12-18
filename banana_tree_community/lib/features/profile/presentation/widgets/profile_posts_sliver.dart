import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../posts/presentation/widgets/post_grid.dart';
import '../cubit/profile_cubit.dart';

/// Profildeki gönderi ızgarası ve onun yükleniyor/boş/hata durumları.
class ProfilePostsSliver extends StatelessWidget {
  const ProfilePostsSliver({super.key, required this.isMe});

  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;

    if (state.postsLoading) {
      return const SliverToBoxAdapter(child: LoadingIndicator());
    }
    final postsError = state.postsError;
    if (postsError != null && state.posts.isEmpty) {
      return SliverToBoxAdapter(
        child: ErrorStateWidget(
          message: postsError,
          onRetry: context.read<ProfileCubit>().retry,
        ),
      );
    }
    if (state.posts.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _emptyState(context),
      );
    }
    return PostGridSliver(
      posts: state.posts,
      onTap: (post) => context.push(AppRoutes.postDetail(post.id)),
    );
  }

  Widget _emptyState(BuildContext context) {
    if (!isMe) {
      return const EmptyStateWidget(
        icon: Icons.photo_camera_outlined,
        title: 'Henüz gönderi yok',
      );
    }
    return EmptyStateWidget(
      icon: Icons.photo_camera_outlined,
      title: 'İlk gönderini paylaş',
      action: FilledButton.icon(
        onPressed: () => context.push(AppRoutes.createPost),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Gönderi oluştur'),
      ),
    );
  }
}

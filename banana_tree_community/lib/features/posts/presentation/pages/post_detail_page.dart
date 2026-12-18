import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../comments/domain/repositories/comment_repository.dart';
import '../../../comments/presentation/cubit/comments_cubit.dart';
import '../../../comments/presentation/widgets/comment_input.dart';
import '../../../comments/presentation/widgets/comment_tile.dart';
import '../../domain/repositories/post_repository.dart';
import '../cubit/post_detail_cubit.dart';
import '../widgets/post_card.dart';

/// Gönderi + yorumlar tek sayfada. Akıştaki yorum ikonu, Keşfet/Profil
/// ızgarası ve FCM bildirimi (postId) bu sayfayı açar.
///
/// Bağımlılık yönü: posts → comments. Comments özelliği gönderiyi tanımaz,
/// sadece postId ile çalışır.
class PostDetailPage extends StatelessWidget {
  const PostDetailPage({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    final author = context.read<AuthCubit>().state.user!;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              PostDetailCubit.of(context.read<PostRepository>(), postId),
        ),
        BlocProvider(
          create: (context) => CommentsCubit.of(
            context.read<CommentRepository>(),
            postId: postId,
            author: author,
          ),
        ),
      ],
      child: const _PostDetailView(),
    );
  }
}

class _PostDetailView extends StatelessWidget {
  const _PostDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostDetailCubit, PostDetailState>(
      builder: (context, state) {
        final post = state.post;
        return Scaffold(
          appBar: AppBar(title: const Text('Gönderi')),
          body: switch (state.status) {
            PostDetailStatus.loading => const LoadingIndicator(),
            PostDetailStatus.notFound => const EmptyStateWidget(
              icon: Icons.image_not_supported_outlined,
              title: 'Bu gönderi artık yok',
              message: 'Gönderi silinmiş olabilir.',
            ),
            PostDetailStatus.failure when post == null => ErrorStateWidget(
              message: state.message ?? 'Gönderi yüklenemedi.',
              onRetry: context.read<PostDetailCubit>().retry,
            ),
            _ => Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverToBoxAdapter(
                        child: PostCard(
                          post: post!,
                          showCommentsLink: false,
                          onAuthorTap: () => context.push(
                            AppRoutes.userProfile(post.authorId),
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: Divider()),
                      const _CommentsSliver(),
                    ],
                  ),
                ),
                const CommentInput(),
              ],
            ),
          },
        );
      },
    );
  }
}

class _CommentsSliver extends StatelessWidget {
  const _CommentsSliver();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CommentsCubit, CommentsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.comments != current.comments,
      builder: (context, state) {
        final comments = state.comments;
        if (state.status == CommentsStatus.loading) {
          return const SliverToBoxAdapter(child: LoadingIndicator());
        }
        if (state.status == CommentsStatus.failure && comments.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: TextButton.icon(
                onPressed: context.read<CommentsCubit>().retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Yorumlar yüklenemedi, tekrar dene'),
              ),
            ),
          );
        }
        if (comments.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                'Henüz yorum yok. İlk yorumu sen yaz.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          sliver: SliverList.builder(
            itemCount: comments.length,
            itemBuilder: (context, index) {
              final comment = comments[index];
              return CommentTile(
                key: ValueKey(comment.id),
                comment: comment,
                onAuthorTap: () =>
                    context.push(AppRoutes.userProfile(comment.authorId)),
              );
            },
          ),
        );
      },
    );
  }
}

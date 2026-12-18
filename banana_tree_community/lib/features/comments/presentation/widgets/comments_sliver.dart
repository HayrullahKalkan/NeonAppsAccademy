import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../cubit/comments_cubit.dart';
import 'comment_tile.dart';

/// Bir gönderinin yorumları (en eski üstte), CustomScrollView içinde.
class CommentsSliver extends StatelessWidget {
  const CommentsSliver({super.key});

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
          return SliverToBoxAdapter(child: _retryButton(context));
        }
        if (comments.isEmpty) {
          return SliverToBoxAdapter(child: _emptyMessage(context));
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

  Widget _retryButton(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: context.read<CommentsCubit>().retry,
        icon: const Icon(Icons.refresh),
        label: const Text('Yorumlar yüklenemedi, tekrar dene'),
      ),
    );
  }

  Widget _emptyMessage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Text(
        'Henüz yorum yok. İlk yorumu sen yaz.',
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

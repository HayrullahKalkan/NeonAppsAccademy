import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../comments/presentation/widgets/comment_input.dart';
import '../../../comments/presentation/widgets/comments_sliver.dart';
import '../../domain/entities/post.dart';
import '../cubit/post_detail_cubit.dart';
import 'post_card.dart';

/// Gönderi detayının gövdesi: gönderi durumu + yorumlar + altta yorum alanı.
class PostDetailBody extends StatelessWidget {
  const PostDetailBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostDetailCubit, PostDetailState>(
      builder: (context, state) {
        final post = state.post;
        if (post != null) return _postWithComments(context, post);

        return switch (state.status) {
          PostDetailStatus.notFound => const EmptyStateWidget(
            icon: Icons.image_not_supported_outlined,
            title: 'Bu gönderi artık yok',
            message: 'Gönderi silinmiş olabilir.',
          ),
          PostDetailStatus.failure => ErrorStateWidget(
            message: state.message ?? 'Gönderi yüklenemedi.',
            onRetry: context.read<PostDetailCubit>().retry,
          ),
          _ => const LoadingIndicator(),
        };
      },
    );
  }

  /// Klavye açılınca Scaffold gövdeyi küçültür: liste kısalır, yorum alanı
  /// klavyenin hemen üstünde kalır.
  Widget _postWithComments(BuildContext context, Post post) {
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: PostCard(
                  post: post,
                  showCommentsLink: false,
                  onAuthorTap: () =>
                      context.push(AppRoutes.userProfile(post.authorId)),
                ),
              ),
              const SliverToBoxAdapter(child: Divider()),
              const CommentsSliver(),
            ],
          ),
        ),
        const CommentInput(),
      ],
    );
  }
}

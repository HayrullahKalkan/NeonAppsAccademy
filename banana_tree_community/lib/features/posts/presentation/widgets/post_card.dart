import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../cubit/post_like_cubit.dart';
import 'likeable_post_image.dart';
import 'post_actions.dart';
import 'post_caption.dart';
import 'post_header.dart';

/// Akıştaki ve detay sayfasındaki gönderi. Parçaları ayrı dosyalarda;
/// bu sınıf sadece onları birleştirir ve kartın beğeni Cubit'ini kurar.
/// Navigasyonu kendisi yapmaz: "yazara / yorumlara dokunuldu" der.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    this.onAuthorTap,
    this.onCommentsTap,
    this.showCommentsLink = true,
  });

  final Post post;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onCommentsTap;

  /// Detay sayfasında yorumlar zaten altta olduğu için gizlenir.
  final bool showCommentsLink;

  void _showLikeError(BuildContext context, PostLikeState state) =>
      showAppSnackBar(context, state.message!, isError: true);

  @override
  Widget build(BuildContext context) {
    // Router bu ekranlara sadece giriş yapmış kullanıcıyı alır.
    final uid = context.read<AuthCubit>().state.user?.uid ?? '';

    return BlocProvider(
      create: (context) => PostLikeCubit.of(
        context.read<PostRepository>(),
        postId: post.id,
        uid: uid,
      ),
      child: BlocConsumer<PostLikeCubit, PostLikeState>(
        listenWhen: (previous, current) => current.message != null,
        listener: _showLikeError,
        builder: (context, like) {
          final likeCubit = context.read<PostLikeCubit>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PostHeader(post: post, onTap: onAuthorTap),
              LikeablePostImage(
                post: post,
                onDoubleTap: () => likeCubit.like(post.likeCount),
              ),
              PostActions(
                isLiked: like.isLiked,
                onLikePressed: () => likeCubit.toggle(post.likeCount),
                onCommentsPressed: onCommentsTap,
              ),
              PostCaption(
                post: post,
                likeCount: like.displayCount(post.likeCount),
                onCommentsTap: onCommentsTap,
                showCommentsLink: showCommentsLink,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          );
        },
      ),
    );
  }
}

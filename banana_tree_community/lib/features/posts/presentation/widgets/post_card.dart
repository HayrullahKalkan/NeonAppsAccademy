import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../cubit/post_like_cubit.dart';
import 'like_button.dart';

/// Akıştaki ve detay sayfasındaki gönderi. Navigasyonu kendisi yapmaz;
/// "yazara / yorumlara dokunuldu" der, kararı sayfa verir.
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
      child: _PostCardView(
        post: post,
        onAuthorTap: onAuthorTap,
        onCommentsTap: onCommentsTap,
        showCommentsLink: showCommentsLink,
      ),
    );
  }
}

class _PostCardView extends StatelessWidget {
  const _PostCardView({
    required this.post,
    required this.onAuthorTap,
    required this.onCommentsTap,
    required this.showCommentsLink,
  });

  final Post post;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onCommentsTap;
  final bool showCommentsLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<PostLikeCubit, PostLikeState>(
      listenWhen: (previous, current) => current.message != null,
      listener: (context, state) =>
          showAppSnackBar(context, state.message!, isError: true),
      builder: (context, like) {
        final cubit = context.read<PostLikeCubit>();
        final likeCount = like.displayCount(post.likeCount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PostHeader(post: post, onTap: onAuthorTap),
            _LikeableImage(
              post: post,
              onDoubleTap: () => cubit.like(post.likeCount),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                children: [
                  LikeButton(
                    isLiked: like.isLiked,
                    onPressed: () => cubit.toggle(post.likeCount),
                  ),
                  IconButton(
                    tooltip: 'Yorumlar',
                    onPressed: onCommentsTap,
                    icon: const Icon(Icons.mode_comment_outlined),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (likeCount > 0)
                    Text(
                      '$likeCount beğeni',
                      style: theme.textTheme.titleSmall,
                    ),
                  if (post.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${post.authorUsername} ',
                            style: theme.textTheme.titleSmall,
                          ),
                          TextSpan(text: post.description),
                        ],
                      ),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  if (showCommentsLink)
                    InkWell(
                      onTap: onCommentsTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Text(
                          'Yorumları gör',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    timeAgo(post.createdAt),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        );
      },
    );
  }
}

class _PostHeader extends StatelessWidget {
  const _PostHeader({required this.post, required this.onTap});

  final Post post;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            UserAvatar(name: post.authorUsername, photoUrl: post.authorPhotoUrl),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                post.authorUsername,
                style: Theme.of(context).textTheme.titleSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gönderi görseli; çift dokunuşta beğenir ve büyüyüp sönen bir kalp gösterir.
class _LikeableImage extends StatefulWidget {
  const _LikeableImage({required this.post, required this.onDoubleTap});

  final Post post;
  final VoidCallback onDoubleTap;

  @override
  State<_LikeableImage> createState() => _LikeableImageState();
}

class _LikeableImageState extends State<_LikeableImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.1), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 20),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    widget.onDoubleTap();
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _handleDoubleTap,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              url: widget.post.imageUrl,
              semanticLabel: '${widget.post.authorUsername} gönderisi',
            ),
            Center(
              child: FadeTransition(
                opacity: _opacity,
                child: ScaleTransition(
                  scale: _scale,
                  child: const Icon(
                    Icons.favorite,
                    size: 96,
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 12, color: Colors.black26)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

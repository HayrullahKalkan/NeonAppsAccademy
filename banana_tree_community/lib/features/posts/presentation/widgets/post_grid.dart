import 'package:flutter/material.dart';

import '../../../../core/widgets/app_network_image.dart';
import '../../domain/entities/post.dart';

/// Profil ve Keşfet'teki 3 sütunlu gönderi ızgarası (CustomScrollView içinde).
class PostGridSliver extends StatelessWidget {
  const PostGridSliver({super.key, required this.posts, required this.onTap});

  final List<Post> posts;
  final ValueChanged<Post> onTap;

  static const _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: _gap,
        crossAxisSpacing: _gap,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return Stack(
          key: ValueKey(post.id),
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              url: post.imageUrl,
              semanticLabel: '${post.authorUsername} gönderisi',
            ),
            // Dokunma efekti görselin üstünde görünsün diye ayrı katman.
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: () => onTap(post)),
            ),
          ],
        );
      },
    );
  }
}

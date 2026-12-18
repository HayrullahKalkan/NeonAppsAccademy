import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/time_ago.dart';
import '../../domain/entities/post.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, this.onCommentsTap});

  final Post post;

  /// Kart navigasyonu kendisi yapmaz; sadece "tıklandım" der.
  final VoidCallback? onCommentsTap;

  @override
  Widget build(BuildContext context) {
    final initial = post.authorUsername.isEmpty
        ? '?'
        : post.authorUsername[0].toUpperCase();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(child: Text(initial)),
            title: Text(
              post.authorUsername,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(timeAgo(post.createdAt)),
          ),
          AspectRatio(
            aspectRatio: 1,
            child: CachedNetworkImage(
              imageUrl: post.imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => const Center(
                child: Icon(Icons.broken_image_outlined, size: 48),
              ),
            ),
          ),
          if (post.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(post.description),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: TextButton.icon(
              onPressed: onCommentsTap,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Yorumlar'),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/home_banner.dart';
import '../cubit/home_banner_cubit.dart';

class HomeBannerCard extends StatelessWidget {
  const HomeBannerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBannerCubit, HomeBanner?>(
      builder: (context, banner) {
        if (banner == null) return const SizedBox.shrink();

        final theme = Theme.of(context);
        final onColor = theme.colorScheme.onPrimaryContainer;

        return Card(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          color: theme.colorScheme.primaryContainer,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Görev: isHidden true ise görsel gizlenir
                  if (banner.showImage) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: banner.imageUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => const SizedBox(
                          width: 64,
                          height: 64,
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          banner.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: onColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${banner.year}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: onColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

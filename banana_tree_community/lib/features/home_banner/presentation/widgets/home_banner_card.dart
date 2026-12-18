import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../domain/entities/home_banner.dart';
import '../cubit/home_banner_cubit.dart';

/// Hidden Image of Eurovision: başlık, yıl ve görsel Remote Config'ten gelir;
/// is_banner_hidden true olunca görsel animasyonla gizlenir.
class HomeBannerCard extends StatelessWidget {
  const HomeBannerCard({super.key});

  static const _imageSize = 56.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBannerCubit, HomeBanner?>(
      builder: (context, banner) {
        if (banner == null) return const SizedBox.shrink();
        final theme = Theme.of(context);

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: AppRadius.lgAll,
            ),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    if (banner.showImage) ...[
                      ClipRRect(
                        borderRadius: AppRadius.mdAll,
                        child: SizedBox.square(
                          dimension: _imageSize,
                          child: AppNetworkImage(url: banner.imageUrl),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            banner.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            '${banner.year}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

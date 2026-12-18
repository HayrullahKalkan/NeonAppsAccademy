import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../home_banner/domain/repositories/home_banner_repository.dart';
import '../../../home_banner/presentation/cubit/home_banner_cubit.dart';
import '../../../home_banner/presentation/widgets/home_banner_card.dart';
import '../../domain/repositories/post_repository.dart';
import '../cubit/feed_cubit.dart';
import '../widgets/post_card.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => FeedCubit.of(context.read<PostRepository>()),
        ),
        // Eurovision görevi: Remote Config'ten gelen banner
        BlocProvider(
          create: (context) =>
              HomeBannerCubit.of(context.read<HomeBannerRepository>()),
        ),
      ],
      child: const _FeedView(),
    );
  }
}

class _FeedView extends StatelessWidget {
  const _FeedView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Banana Tree 🌱'),
        actions: [
          if (AppConfig.showDeveloperTools)
            IconButton(
              tooltip: 'Geliştirici araçları',
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => context.push(AppRoutes.developer),
            ),
          IconButton(
            tooltip: 'Takım maskotu',
            icon: const Icon(Icons.pets),
            onPressed: () => context.push(AppRoutes.mascot),
          ),
          IconButton(
            tooltip: 'Çıkış yap',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createPost),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Paylaş'),
      ),
      body: Column(
        children: [
          const HomeBannerCard(),
          Expanded(
            child: BlocBuilder<FeedCubit, FeedState>(
              builder: (context, state) {
                if (state.status == FeedStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == FeedStatus.failure &&
                    state.posts.isEmpty) {
                  return _FeedMessage(
                    icon: Icons.cloud_off_outlined,
                    text: state.message ?? 'Akış yüklenemedi.',
                    action: FilledButton(
                      onPressed: context.read<FeedCubit>().retry,
                      child: const Text('Tekrar dene'),
                    ),
                  );
                }

                if (state.posts.isEmpty) {
                  return const _FeedMessage(
                    icon: Icons.eco_outlined,
                    text: 'Henüz gönderi yok.\nİlk filizi sen paylaş! 🌱',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 96),
                  itemCount: state.posts.length,
                  itemBuilder: (context, index) {
                    final post = state.posts[index];
                    return PostCard(
                      key: ValueKey(post.id),
                      post: post,
                      onCommentsTap: () =>
                          context.push(AppRoutes.comments(post.id)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedMessage extends StatelessWidget {
  const _FeedMessage({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

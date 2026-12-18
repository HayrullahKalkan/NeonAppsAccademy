import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../posts/domain/repositories/post_repository.dart';
import '../../../posts/presentation/cubit/feed_cubit.dart';
import '../../../posts/presentation/widgets/post_grid.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../cubit/user_search_cubit.dart';

/// Keşfet sekmesi: kullanıcı araması + son gönderilerin ızgarası.
class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => FeedCubit.of(context.read<PostRepository>()),
        ),
        BlocProvider(
          create: (context) =>
              UserSearchCubit.of(context.read<ProfileRepository>()),
        ),
      ],
      child: const _ExploreView(),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView();

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() {
    _query.clear();
    context.read<UserSearchCubit>().queryChanged('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = context.select(
      (UserSearchCubit c) => c.state.isSearching,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.screen,
        title: TextField(
          controller: _query,
          onChanged: context.read<UserSearchCubit>().queryChanged,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: 'Kullanıcı adıyla ara',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: isSearching
                ? IconButton(
                    tooltip: 'Aramayı temizle',
                    icon: const Icon(Icons.close),
                    onPressed: _clear,
                  )
                : null,
            isDense: true,
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isSearching
            ? const _SearchResults(key: ValueKey('search'))
            : const _RecentPostsGrid(key: ValueKey('grid')),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserSearchCubit, UserSearchState>(
      builder: (context, state) {
        switch (state.status) {
          case UserSearchStatus.idle || UserSearchStatus.loading:
            return const Align(
              alignment: Alignment.topCenter,
              child: LoadingIndicator(),
            );
          case UserSearchStatus.failure:
            return ErrorStateWidget(
              message: state.message ?? 'Arama yapılamadı.',
              onRetry: () =>
                  context.read<UserSearchCubit>().queryChanged(state.query),
            );
          case UserSearchStatus.success when state.results.isEmpty:
            return const EmptyStateWidget(
              icon: Icons.person_search_outlined,
              title: 'Kullanıcı bulunamadı',
              message: 'Arama, kullanıcı adının başına göre yapılır.',
            );
          case UserSearchStatus.success:
            return ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: state.results.length,
              itemBuilder: (context, index) {
                final profile = state.results[index];
                return ListTile(
                  key: ValueKey(profile.uid),
                  leading: UserAvatar(
                    name: profile.username,
                    photoUrl: profile.photoUrl,
                    size: 44,
                  ),
                  title: Text(profile.username),
                  subtitle: profile.displayName == null
                      ? null
                      : Text(profile.displayName!),
                  onTap: () =>
                      context.push(AppRoutes.userProfile(profile.uid)),
                );
              },
            );
        }
      },
    );
  }
}

class _RecentPostsGrid extends StatelessWidget {
  const _RecentPostsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, state) {
        final cubit = context.read<FeedCubit>();
        if (state.status == FeedStatus.loading) return const LoadingIndicator();
        if (state.status == FeedStatus.failure && state.posts.isEmpty) {
          return ErrorStateWidget(
            message: state.message ?? 'Gönderiler yüklenemedi.',
            onRetry: cubit.retry,
          );
        }
        if (state.posts.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.grid_view_outlined,
            title: 'Keşfedilecek gönderi yok',
            message: 'Topluluk paylaştıkça burada görünecek.',
          );
        }
        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              PostGridSliver(
                posts: state.posts,
                onTap: (post) => context.push(AppRoutes.postDetail(post.id)),
              ),
            ],
          ),
        );
      },
    );
  }
}

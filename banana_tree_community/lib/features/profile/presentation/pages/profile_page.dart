import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../posts/domain/repositories/post_repository.dart';
import '../../../posts/presentation/widgets/post_grid.dart';
import '../../domain/repositories/profile_repository.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/profile_header.dart';

/// Hem "Profil" sekmesi (kendi profilin) hem de /users/:uid (başkasının
/// profili) bu sayfayı kullanır. Fark sadece gösterilen eylemlerde.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileCubit.of(
        profiles: context.read<ProfileRepository>(),
        posts: context.read<PostRepository>(),
        uid: uid,
      ),
      child: _ProfileView(uid: uid),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final me = context.select((AuthCubit c) => c.state.user);
    final isMe = me?.uid == uid;

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        return Scaffold(
          appBar: AppBar(
            title: Text(profile == null ? 'Profil' : '@${profile.username}'),
            actions: [
              if (isMe)
                IconButton(
                  tooltip: 'Ayarlar',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push(AppRoutes.settings),
                ),
            ],
          ),
          body: switch (state.status) {
            ProfileStatus.loading => const LoadingIndicator(),
            ProfileStatus.notFound => const EmptyStateWidget(
              icon: Icons.person_off_outlined,
              title: 'Kullanıcı bulunamadı',
            ),
            ProfileStatus.failure when profile == null => ErrorStateWidget(
              message: state.message ?? 'Profil yüklenemedi.',
              onRetry: context.read<ProfileCubit>().retry,
            ),
            _ => CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ProfileHeader(
                    profile: profile!,
                    postCount: state.postsLoading ? null : state.posts.length,
                    isTeamMember: isMe && (me?.isTeamMember ?? false),
                    action: isMe
                        ? OutlinedButton(
                            onPressed: () => context.push(
                              AppRoutes.editProfile,
                              extra: profile,
                            ),
                            child: const Text('Profili düzenle'),
                          )
                        : null,
                  ),
                ),
                const SliverToBoxAdapter(child: Divider()),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.xxs),
                ),
                ..._posts(context, state, isMe),
              ],
            ),
          },
        );
      },
    );
  }

  List<Widget> _posts(BuildContext context, ProfileState state, bool isMe) {
    if (state.postsLoading) {
      return const [SliverToBoxAdapter(child: LoadingIndicator())];
    }
    if (state.postsError != null && state.posts.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: ErrorStateWidget(
            message: state.postsError!,
            onRetry: context.read<ProfileCubit>().retry,
          ),
        ),
      ];
    }
    if (state.posts.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyStateWidget(
            icon: Icons.photo_camera_outlined,
            title: isMe ? 'İlk gönderini paylaş' : 'Henüz gönderi yok',
            action: isMe
                ? FilledButton.icon(
                    onPressed: () => context.push(AppRoutes.createPost),
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: const Text('Gönderi oluştur'),
                  )
                : null,
          ),
        ),
      ];
    }
    return [
      PostGridSliver(
        posts: state.posts,
        onTap: (post) => context.push(AppRoutes.postDetail(post.id)),
      ),
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/user_profile.dart';
import '../cubit/profile_cubit.dart';
import 'profile_header.dart';
import 'profile_posts_sliver.dart';

/// Profil gövdesi: başlık (fotoğraf, ad, biyografi, gönderi sayısı) + ızgara.
class ProfileBody extends StatelessWidget {
  const ProfileBody({
    super.key,
    required this.isMe,
    this.isTeamMember = false,
  });

  /// Kendi profilin mi? "Profili düzenle" ve boş durum metni buna göre.
  final bool isMe;
  final bool isTeamMember;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        if (profile != null) return _content(context, state, profile);

        return switch (state.status) {
          ProfileStatus.notFound => const EmptyStateWidget(
            icon: Icons.person_off_outlined,
            title: 'Kullanıcı bulunamadı',
          ),
          ProfileStatus.failure => ErrorStateWidget(
            message: state.message ?? 'Profil yüklenemedi.',
            onRetry: context.read<ProfileCubit>().retry,
          ),
          _ => const LoadingIndicator(),
        };
      },
    );
  }

  Widget _content(
    BuildContext context,
    ProfileState state,
    UserProfile profile,
  ) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ProfileHeader(
            profile: profile,
            postCount: state.postsLoading ? null : state.posts.length,
            isTeamMember: isTeamMember,
            action: isMe ? _editButton(context, profile) : null,
          ),
        ),
        const SliverToBoxAdapter(child: Divider()),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxs)),
        ProfilePostsSliver(isMe: isMe),
      ],
    );
  }

  Widget _editButton(BuildContext context, UserProfile profile) {
    return OutlinedButton(
      onPressed: () => context.push(AppRoutes.editProfile, extra: profile),
      child: const Text('Profili düzenle'),
    );
  }
}

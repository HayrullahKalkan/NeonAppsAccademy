import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../cubit/user_search_cubit.dart';

/// Kullanıcı araması sonuçları.
class UserSearchResults extends StatelessWidget {
  const UserSearchResults({super.key});

  static const _avatarSize = 44.0;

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
                final displayName = profile.displayName;
                return ListTile(
                  key: ValueKey(profile.uid),
                  leading: UserAvatar(
                    name: profile.username,
                    photoUrl: profile.photoUrl,
                    size: _avatarSize,
                  ),
                  title: Text(profile.username),
                  subtitle: displayName == null ? null : Text(displayName),
                  onTap: () => context.push(AppRoutes.userProfile(profile.uid)),
                );
              },
            );
        }
      },
    );
  }
}

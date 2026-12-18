import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../cubit/profile_cubit.dart';

/// Profilin üst çubuğu: kullanıcı adı ve (kendi profilinde) Ayarlar.
class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileAppBar({super.key, required this.isMe});

  final bool isMe;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final username = context.select(
      (ProfileCubit c) => c.state.profile?.username,
    );
    return AppBar(
      title: Text(username ?? 'Profil'),
      actions: [
        if (isMe)
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
      ],
    );
  }
}

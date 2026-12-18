import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../posts/domain/repositories/post_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/profile_app_bar.dart';
import '../widgets/profile_body.dart';

/// Hem "Profil" sekmesi (kendi profilin) hem de /users/:uid (başkasının
/// profili) bu sayfayı kullanır. Fark sadece gösterilen eylemlerde.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final me = context.select((AuthCubit c) => c.state.user);
    final isMe = me?.uid == uid;

    return BlocProvider(
      create: (context) => ProfileCubit.of(
        profiles: context.read<ProfileRepository>(),
        posts: context.read<PostRepository>(),
        uid: uid,
      ),
      child: Scaffold(
        appBar: ProfileAppBar(isMe: isMe),
        body: ProfileBody(
          isMe: isMe,
          // Takım üyeliği e-postadan gelir; başkasının e-postasını bilmeyiz.
          isTeamMember: isMe && (me?.isTeamMember ?? false),
        ),
      ),
    );
  }
}

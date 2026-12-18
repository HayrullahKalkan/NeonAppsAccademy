import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../posts/domain/repositories/post_repository.dart';
import '../../../posts/presentation/cubit/feed_cubit.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../cubit/user_search_cubit.dart';
import '../widgets/explore_body.dart';
import '../widgets/explore_search_field.dart';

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
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: AppSpacing.screen,
          title: const ExploreSearchField(),
        ),
        body: const ExploreBody(),
      ),
    );
  }
}

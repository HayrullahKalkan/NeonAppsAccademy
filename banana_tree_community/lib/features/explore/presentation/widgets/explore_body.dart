import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/user_search_cubit.dart';
import 'recent_posts_grid.dart';
import 'user_search_results.dart';

/// Arama kutusu doluysa sonuçlar, boşsa son gönderiler.
class ExploreBody extends StatelessWidget {
  const ExploreBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isSearching = context.select(
      (UserSearchCubit c) => c.state.isSearching,
    );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: isSearching
          ? const UserSearchResults(key: ValueKey('search'))
          : const RecentPostsGrid(key: ValueKey('grid')),
    );
  }
}

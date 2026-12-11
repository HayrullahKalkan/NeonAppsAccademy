import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';
import '../widgets/archive_header.dart';
import '../widgets/category_filter.dart';
import '../widgets/fragment_list.dart';
import '../widgets/fragment_search_field.dart';
import 'fragment_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.waves),
            SizedBox(width: 10),
            Text('Aqualis', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: context.read<CoralCubit>().loadFragments,
          child: const CustomScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ArchiveHeader(),
                      SizedBox(height: 24),
                      FragmentSearchField(),
                      SizedBox(height: 16),
                      CategoryFilter(),
                      SizedBox(height: 24),
                      Text(
                        'Memory Fragments',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: FragmentList(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: BlocSelector<CoralCubit, CoralState, bool>(
        selector: (state) => state.isMutating,
        builder: (context, isMutating) {
          return FloatingActionButton.extended(
            onPressed: isMutating
                ? null
                : () {
                    Navigator.of(context).push<bool>(
                      FragmentFormScreen.route(
                        coralCubit: context.read<CoralCubit>(),
                      ),
                    );
                  },
            icon: const Icon(Icons.add),
            label: const Text('New Fragment'),
          );
        },
      ),
    );
  }
}

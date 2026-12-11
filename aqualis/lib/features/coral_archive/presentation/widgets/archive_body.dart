import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/coral_cubit.dart';
import '../navigation/fragment_navigation.dart';
import 'archive_header.dart';
import 'category_filter.dart';
import 'fragment_list.dart';
import 'fragment_search_field.dart';

class ArchiveBody extends StatelessWidget {
  const ArchiveBody({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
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
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
    );
  }
}

class NewFragmentButton extends StatelessWidget {
  const NewFragmentButton({super.key});

  @override
  Widget build(BuildContext context) {
    final disabled = context.select(
      (CoralCubit cubit) => cubit.state.isMutating,
    );
    return FloatingActionButton.extended(
      onPressed: disabled ? null : () => openFragmentForm(context),
      icon: const Icon(Icons.add),
      label: const Text('New Fragment'),
    );
  }
}

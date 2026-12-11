import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/coral_repository.dart';

import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';
import '../screens/fragment_detail_screen.dart';
import 'empty_fragments.dart';
import 'fragment_card.dart';

class FragmentList extends StatelessWidget {
  const FragmentList({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CoralCubit>();

    return BlocBuilder<CoralCubit, CoralState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.fragments != current.fragments ||
          previous.hasMore != current.hasMore ||
          previous.isLoadingMore != current.isLoadingMore ||
          previous.isMutating != current.isMutating ||
          previous.errorMessage != current.errorMessage,
      builder: (context, state) {
        switch (state.status) {
          case CoralStatus.initial:
          case CoralStatus.loading:
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Loading fragments',
                ),
              ),
            );

          case CoralStatus.failure:
            return SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage ?? 'An error occurred.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: cubit.loadFragments,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );

          case CoralStatus.success:
            if (state.fragments.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyFragments(),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index == state.fragments.length) {
                  return _PaginationFooter(state: state);
                }

                final fragment = state.fragments[index];

                return FragmentCard(
                  key: ValueKey(fragment.id),
                  fragment: fragment,
                  onTap: () {
                    final repository = context.read<CoralRepository>();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RepositoryProvider.value(
                          value: repository,
                          child: BlocProvider.value(
                            value: cubit,
                            child: FragmentDetailScreen(fragment: fragment),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }, childCount: state.fragments.length + (state.hasMore ? 1 : 0)),
            );
        }
      },
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  final CoralState state;

  const _PaginationFooter({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: OutlinedButton.icon(
        onPressed: state.isMutating
            ? null
            : context.read<CoralCubit>().loadMore,
        icon: const Icon(Icons.expand_more),
        label: Text(
          state.errorMessage == null ? 'Load more' : 'Retry loading more',
        ),
      ),
    );
  }
}

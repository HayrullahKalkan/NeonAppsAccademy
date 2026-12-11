import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/citizen_cubit.dart';
import '../cubit/citizen_state.dart';
import '../navigation/citizen_navigation.dart';
import 'citizen_card.dart';
import 'citizen_empty_view.dart';
import 'citizen_search_bar.dart';
import 'citizen_summary_card.dart';

class CitizenListBody extends StatelessWidget {
  const CitizenListBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CitizenCubit, CitizenState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) => switch (state.status) {
        CitizenStatus.initial || CitizenStatus.loading => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading citizens'),
        ),
        CitizenStatus.failure => _buildError(context, state),
        CitizenStatus.success => _buildContent(context),
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverToBoxAdapter(child: CitizenSummaryCard()),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverToBoxAdapter(child: CitizenSearchBar()),
        ),
        const _CitizenResults(),
      ],
    );
  }

  Widget _buildError(BuildContext context, CitizenState state) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              state.errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                context.read<CitizenCubit>().loadCitizens();
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CitizenResults extends StatelessWidget {
  const _CitizenResults();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CitizenCubit, CitizenState>(
      buildWhen: (previous, current) =>
          previous.citizens != current.citizens ||
          previous.searchQuery != current.searchQuery ||
          previous.isMutating != current.isMutating,
      builder: (context, state) {
        final citizens = state.filteredCitizens;
        return SliverMainAxisGroup(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Citizens',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        '${citizens.length} records',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (citizens.isEmpty)
              SliverToBoxAdapter(
                child: CitizenEmptyView(
                  isSearching: state.searchQuery.trim().isNotEmpty,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((_, index) {
                    final citizen = citizens[index];

                    return Padding(
                      key: ValueKey(citizen.id),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CitizenCard(
                        citizen: citizen,
                        enabled: !state.isMutating,
                        onEdit: () {
                          openCitizenForm(context, citizen: citizen);
                        },
                        onDelete: () {
                          confirmCitizenDeletion(context, citizen);
                        },
                      ),
                    );
                  }, childCount: citizens.length),
                ),
              ),
          ],
        );
      },
    );
  }
}

class RegisterCitizenButton extends StatelessWidget {
  const RegisterCitizenButton({super.key});

  @override
  Widget build(BuildContext context) {
    final enabled = context.select(
      (CitizenCubit cubit) =>
          cubit.state.status == CitizenStatus.success &&
          !cubit.state.isMutating,
    );
    return ElevatedButton.icon(
      onPressed: enabled ? () => openCitizenForm(context) : null,
      icon: const Icon(Icons.person_add_outlined),
      label: const Text('Register Citizen'),
    );
  }
}

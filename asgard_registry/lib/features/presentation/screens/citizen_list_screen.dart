import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/citizen.dart';
import '../cubit/citizen_cubit.dart';
import '../cubit/citizen_state.dart';
import '../widgets/citizen_card.dart';
import '../widgets/citizen_empty_view.dart';
import '../widgets/citizen_search_bar.dart';
import '../widgets/citizen_summary_card.dart';
import 'citizen_form_screen.dart';

class CitizenListScreen extends StatelessWidget {
  const CitizenListScreen({super.key});

  Future<void> _openForm(BuildContext context, {Citizen? citizen}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CitizenFormScreen(citizen: citizen)),
    );

    if (!context.mounted || result != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          citizen == null
              ? 'Citizen registered successfully.'
              : 'Citizen updated successfully.',
        ),
      ),
    );
  }

  Future<void> _deleteCitizen(BuildContext context, Citizen citizen) async {
    final id = citizen.id;

    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Citizen'),
          content: Text(
            'Are you sure you want to delete '
            '${citizen.fullName}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    final cubit = context.read<CitizenCubit>();

    final success = await cubit.deleteCitizen(id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Citizen deleted successfully.'
              : cubit.state.errorMessage ?? 'Unable to delete citizen.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ASGARD',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            Text('Citizen Registry', style: theme.textTheme.bodySmall),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.shield_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: BlocBuilder<CitizenCubit, CitizenState>(
          builder: (context, state) {
            switch (state.status) {
              case CitizenStatus.initial:
              case CitizenStatus.loading:
                return const Center(child: CircularProgressIndicator());

              case CitizenStatus.failure:
                return _buildError(context, state);

              case CitizenStatus.success:
                return _buildContent(context, state);
            }
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(20),
        child: BlocSelector<CitizenCubit, CitizenState, bool>(
          selector: (state) =>
              state.status == CitizenStatus.success && !state.isMutating,
          builder: (context, canRegister) {
            return ElevatedButton.icon(
              onPressed: canRegister ? () => _openForm(context) : null,
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Register Citizen'),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, CitizenState state) {
    final citizens = state.filteredCitizens;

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
                Text('${citizens.length} records'),
              ],
            ),
          ),
        ),
        if (citizens.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: CitizenEmptyView(
              isSearching: state.searchQuery.trim().isNotEmpty,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final citizen = citizens[index];

                return Padding(
                  key: ValueKey(citizen.id),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CitizenCard(
                    citizen: citizen,
                    enabled: !state.isMutating,
                    onEdit: () {
                      _openForm(context, citizen: citizen);
                    },
                    onDelete: () {
                      _deleteCitizen(context, citizen);
                    },
                  ),
                );
              }, childCount: citizens.length),
            ),
          ),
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
            const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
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

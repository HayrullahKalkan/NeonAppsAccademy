import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/coral_fragment.dart';
import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';
import '../navigation/fragment_navigation.dart';

class FragmentDetailActions extends StatelessWidget {
  final CoralFragment fragment;

  const FragmentDetailActions({super.key, required this.fragment});

  Future<void> _edit(BuildContext context) async {
    final saved = await openFragmentForm(context, fragment: fragment);
    if (saved && context.mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          title: const Text('Delete fragment?'),
          content: Text(
            'Are you sure you want to delete '
            '${fragment.title}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    final cubit = context.read<CoralCubit>();
    final success = await cubit.deleteFragment(fragment.id);

    if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cubit.state.actionError ?? 'Failed to delete fragment.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CoralCubit, CoralState, bool>(
      selector: (state) => state.isMutating,
      builder: (context, isMutating) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: isMutating ? null : () => _edit(context),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit fragment',
          ),
          IconButton(
            onPressed: isMutating ? null : () => _delete(context),
            icon: const Icon(Icons.delete_outline),
            color: Theme.of(context).colorScheme.error,
            tooltip: 'Delete fragment',
          ),
        ],
      ),
    );
  }
}

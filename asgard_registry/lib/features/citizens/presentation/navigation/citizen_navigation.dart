import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/citizen.dart';
import '../cubit/citizen_cubit.dart';
import '../screens/citizen_form_screen.dart';

Future<void> openCitizenForm(BuildContext context, {Citizen? citizen}) async {
  final cubit = context.read<CitizenCubit>();
  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: CitizenFormScreen(citizen: citizen),
      ),
    ),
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

Future<void> confirmCitizenDeletion(
  BuildContext context,
  Citizen citizen,
) async {
  final id = citizen.id;

  if (id == null) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        scrollable: true,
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
            child: Text(
              'Delete',
              style: TextStyle(
                color: Theme.of(dialogContext).colorScheme.error,
              ),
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

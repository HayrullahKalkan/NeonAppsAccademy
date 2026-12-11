import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/citizen.dart';
import '../cubit/citizen_cubit.dart';
import '../cubit/citizen_state.dart';
import '../widgets/citizen_form.dart';

class CitizenFormScreen extends StatelessWidget {
  final Citizen? citizen;

  const CitizenFormScreen({super.key, this.citizen});

  bool get isEditing => citizen != null;

  Future<void> _saveCitizen(BuildContext context, Citizen citizen) async {
    final cubit = context.read<CitizenCubit>();

    final success = await cubit.saveCitizen(citizen);

    if (!context.mounted) return;

    if (success) {
      Navigator.pop(context, true);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(cubit.state.errorMessage ?? 'Unable to save citizen.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Citizen' : 'New Citizen')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing
                    ? 'Update citizen information'
                    : 'Register a member of Asgard',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Help Thor protect the kingdom by keeping '
                'citizen records up to date.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 28),
              BlocSelector<CitizenCubit, CitizenState, bool>(
                selector: (state) => state.isMutating,
                builder: (context, isSaving) {
                  return CitizenForm(
                    citizen: citizen,
                    isSaving: isSaving,
                    onSubmit: (value) {
                      _saveCitizen(context, value);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

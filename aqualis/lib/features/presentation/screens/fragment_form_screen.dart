import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/coral_categories.dart';
import '../../domain/entities/coral_fragment.dart';
import '../cubit/coral_cubit.dart';
import '../cubit/fragment_form_cubit.dart';
import '../cubit/fragment_form_state.dart';

class FragmentFormScreen extends StatelessWidget {
  const FragmentFormScreen({super.key});

  static Route<bool> route({
    required CoralCubit coralCubit,
    CoralFragment? fragment,
  }) {
    return MaterialPageRoute<bool>(
      builder: (_) => BlocProvider(
        create: (_) => FragmentFormCubit(
          initialFragment: fragment,
          onSave: fragment == null
              ? coralCubit.addFragment
              : coralCubit.updateFragment,
        ),
        child: const FragmentFormScreen(),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, DateTime currentDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );

    if (!context.mounted || date == null) return;

    context.read<FragmentFormCubit>().update(discoveryDate: date);
  }

  Future<void> _save(BuildContext context) async {
    FocusScope.of(context).unfocus();

    final success = await context.read<FragmentFormCubit>().save();

    if (!context.mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FragmentFormCubit>();

    return BlocBuilder<FragmentFormCubit, FragmentFormState>(
      builder: (context, state) {
        final draft = state.draft;

        return Scaffold(
          appBar: AppBar(
            title: Text(state.isEditing ? 'Edit Fragment' : 'New Fragment'),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.water,
                    size: 60,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Preserve ocean knowledge',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 28),

                  _FragmentTextField(
                    label: 'Title',
                    initialValue: draft.title,
                    enabled: !state.isSaving,
                    errorText: state.titleError,
                    onChanged: (value) {
                      cubit.update(title: value);
                    },
                  ),

                  _FragmentTextField(
                    label: 'Species',
                    initialValue: draft.species,
                    enabled: !state.isSaving,
                    onChanged: (value) {
                      cubit.update(species: value);
                    },
                  ),

                  DropdownButtonFormField<String>(
                    initialValue: draft.category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: CoralCategories.values.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: state.isSaving
                        ? null
                        : (value) {
                            if (value != null) {
                              cubit.update(category: value);
                            }
                          },
                  ),

                  const SizedBox(height: 16),

                  _FragmentTextField(
                    label: 'Location',
                    initialValue: draft.location,
                    enabled: !state.isSaving,
                    errorText: state.locationError,
                    onChanged: (value) {
                      cubit.update(location: value);
                    },
                  ),

                  OutlinedButton.icon(
                    onPressed: state.isSaving
                        ? null
                        : () => _selectDate(
                            context,
                            draft.discoveryDate.toLocal(),
                          ),
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(draft.discoveryDate.toLocal()),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _FragmentTextField(
                    label: 'Description',
                    initialValue: draft.description,
                    enabled: !state.isSaving,
                    maxLines: 5,
                    onChanged: (value) {
                      cubit.update(description: value);
                    },
                  ),

                  if (state.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),

                  FilledButton(
                    onPressed: state.isSaving ? null : () => _save(context),
                    child: state.isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            state.isEditing
                                ? 'Update Fragment'
                                : 'Save Fragment',
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FragmentTextField extends StatelessWidget {
  final String label;
  final String initialValue;
  final bool enabled;
  final String? errorText;
  final int maxLines;
  final ValueChanged<String> onChanged;

  const _FragmentTextField({
    required this.label,
    required this.initialValue,
    required this.enabled,
    required this.onChanged,
    this.errorText,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        initialValue: initialValue,
        enabled: enabled,
        maxLines: maxLines,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }
}

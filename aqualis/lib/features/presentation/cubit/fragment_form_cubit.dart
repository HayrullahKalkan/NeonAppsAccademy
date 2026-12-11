import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/coral_categories.dart';
import '../../domain/entities/coral_fragment.dart';
import 'fragment_form_state.dart';

class FragmentFormCubit extends Cubit<FragmentFormState> {
  final Future<bool> Function(CoralFragment) _onSave;

  FragmentFormCubit({
    CoralFragment? initialFragment,
    required Future<bool> Function(CoralFragment) onSave,
  }) : _onSave = onSave,
       super(
         FragmentFormState(
           draft:
               initialFragment ??
               CoralFragment(
                 title: '',
                 species: '',
                 category: CoralCategories.marineLife,
                 description: '',
                 location: '',
                 discoveryDate: DateTime.now(),
               ),
         ),
       );

  void update({
    String? title,
    String? species,
    String? category,
    String? description,
    String? location,
    DateTime? discoveryDate,
  }) {
    if (isClosed || state.isSaving) return;

    emit(
      FragmentFormState(
        submitted: state.submitted,
        draft: state.draft.copyWith(
          title: title,
          species: species,
          category: category,
          description: description,
          location: location,
          discoveryDate: discoveryDate,
        ),
      ),
    );
  }

  Future<bool> save() async {
    if (isClosed || state.isSaving) return false;

    if (!state.isValid) {
      emit(FragmentFormState(draft: state.draft, submitted: true));

      return false;
    }

    final draft = state.draft;

    emit(FragmentFormState(draft: draft, submitted: true, isSaving: true));

    try {
      final fragment = draft.copyWith(
        title: draft.title.trim(),
        species: draft.species.trim(),
        description: draft.description.trim(),
        location: draft.location.trim(),
      );

      final success = await _onSave(fragment);

      if (!isClosed) {
        emit(
          FragmentFormState(
            draft: draft,
            submitted: true,
            errorMessage: success ? null : 'Failed to save fragment.',
          ),
        );
      }

      return success;
    } catch (_) {
      if (!isClosed) {
        emit(
          FragmentFormState(
            draft: draft,
            submitted: true,
            errorMessage: 'Failed to save fragment.',
          ),
        );
      }

      return false;
    }
  }
}

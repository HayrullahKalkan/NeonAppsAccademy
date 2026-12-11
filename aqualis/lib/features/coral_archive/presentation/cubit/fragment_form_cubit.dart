import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/coral_categories.dart';
import '../../domain/entities/coral_fragment.dart';
import '../../domain/repositories/coral_repository.dart';
import 'fragment_form_state.dart';

class FragmentFormCubit extends Cubit<FragmentFormState> {
  final CoralRepository _repository;

  FragmentFormCubit(this._repository, {CoralFragment? initialFragment})
    : super(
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

      if (fragment.id == 0) {
        await _repository.addFragment(fragment);
      } else {
        await _repository.updateFragment(fragment);
      }

      if (!isClosed) {
        emit(FragmentFormState(draft: draft, submitted: true));
      }

      return true;
    } catch (error, stackTrace) {
      if (!isClosed) {
        addError(error, stackTrace);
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

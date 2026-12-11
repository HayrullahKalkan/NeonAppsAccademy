import '../../domain/entities/coral_fragment.dart';

class FragmentFormState {
  final CoralFragment draft;
  final bool isSaving;
  final bool submitted;
  final String? errorMessage;

  const FragmentFormState({
    required this.draft,
    this.isSaving = false,
    this.submitted = false,
    this.errorMessage,
  });

  bool get isEditing => draft.id != 0;

  bool get isValid =>
      draft.title.trim().isNotEmpty && draft.location.trim().isNotEmpty;

  String? get titleError =>
      submitted && draft.title.trim().isEmpty ? 'Title is required' : null;

  String? get locationError => submitted && draft.location.trim().isEmpty
      ? 'Location is required'
      : null;
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/citizen.dart';
import '../../domain/repositories/citizen_repository.dart';
import 'citizen_state.dart';

class CitizenCubit extends Cubit<CitizenState> {
  final CitizenRepository _repository;

  CitizenCubit(this._repository) : super(const CitizenState());

  Future<void> loadCitizens() async {
    if (isClosed || state.status == CitizenStatus.loading || state.isMutating) {
      return;
    }

    emit(state.copyWith(status: CitizenStatus.loading, clearError: true));

    try {
      final citizens = await _repository.getCitizens();

      if (isClosed) return;

      emit(state.copyWith(citizens: citizens, status: CitizenStatus.success));
    } catch (error, stackTrace) {
      if (isClosed) return;

      addError(error, stackTrace);

      emit(
        state.copyWith(
          status: CitizenStatus.failure,
          errorMessage: 'Failed to load citizens.',
        ),
      );
    }
  }

  void searchCitizens(String query) {
    if (isClosed || query == state.searchQuery) return;
    emit(state.copyWith(searchQuery: query));
  }

  Future<bool> saveCitizen(Citizen citizen) {
    if (citizen.id == null) {
      return addCitizen(citizen);
    }

    return updateCitizen(citizen);
  }

  Future<bool> addCitizen(Citizen citizen) {
    return _runMutation(
      operation: () async {
        final id = await _repository.addCitizen(citizen);

        final newCitizen = Citizen(
          id: id,
          name: citizen.name,
          surname: citizen.surname,
          age: citizen.age,
          email: citizen.email,
          occupation: citizen.occupation,
          city: citizen.city,
        );

        return [newCitizen, ...state.citizens];
      },
      errorMessage: 'Failed to add citizen.',
    );
  }

  Future<bool> updateCitizen(Citizen citizen) {
    return _runMutation(
      operation: () async {
        await _repository.updateCitizen(citizen);

        return state.citizens.map((item) {
          return item.id == citizen.id ? citizen : item;
        }).toList();
      },
      errorMessage: 'Failed to update citizen.',
    );
  }

  Future<bool> deleteCitizen(int id) {
    return _runMutation(
      operation: () async {
        await _repository.deleteCitizen(id);

        return state.citizens.where((citizen) => citizen.id != id).toList();
      },
      errorMessage: 'Failed to delete citizen.',
    );
  }

  Future<bool> _runMutation({
    required Future<List<Citizen>> Function() operation,
    required String errorMessage,
  }) async {
    if (isClosed || state.isMutating || state.status != CitizenStatus.success) {
      return false;
    }

    emit(state.copyWith(isMutating: true, clearError: true));

    try {
      final citizens = await operation();

      if (isClosed) return false;

      emit(state.copyWith(citizens: citizens, isMutating: false));

      return true;
    } catch (error, stackTrace) {
      if (isClosed) return false;

      addError(error, stackTrace);

      emit(state.copyWith(isMutating: false, errorMessage: errorMessage));

      return false;
    }
  }
}

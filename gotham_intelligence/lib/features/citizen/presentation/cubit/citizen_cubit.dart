import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/citizen.dart';
import '../../domain/repositories/citizen_repository.dart';

import 'citizen_state.dart';

class CitizenCubit extends Cubit<CitizenState> {
  final CitizenRepository _repository;

  CitizenCubit({required CitizenRepository repository})
    : _repository = repository,
      super(const CitizenInitial());

  Future<void> fetchCitizen([int id = 1]) async {
    if (isClosed || state is CitizenLoading) return;

    emit(const CitizenLoading());

    final result = await _repository.getCitizen(id);

    if (isClosed) return;

    switch (result) {
      case Succes<Citizen>(data: final citizen):
        emit(CitizenSuccess(citizen));

      case FailureResult<Citizen>(failure: final failure):
        emit(CitizenError(failure.message));
    }
  }
}

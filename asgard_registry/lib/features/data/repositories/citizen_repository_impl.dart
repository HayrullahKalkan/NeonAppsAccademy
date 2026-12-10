import '../../domain/entities/citizen.dart';
import '../../domain/repositories/citizen_repository.dart';

import '../datasources/citizen_local_data_source.dart';
import '../models/citizen_model.dart';

class CitizenRepositoryImpl implements CitizenRepository {
  final CitizenLocalDataSource _localDataSource;

  CitizenRepositoryImpl(this._localDataSource);

  @override
  Future<List<Citizen>> getCitizens() async {
    final citizens = await _localDataSource.getCitizens();

    return citizens.map((model) => model.toEntity()).toList();
  }

  @override
  Future<int> addCitizen(Citizen citizen) {
    final model = CitizenModel.fromEntity(citizen);

    return _localDataSource.addCitizen(model);
  }

  @override
  Future<void> updateCitizen(Citizen citizen) {
    final model = CitizenModel.fromEntity(citizen);

    return _localDataSource.updateCitizen(model);
  }

  @override
  Future<void> deleteCitizen(int id) {
    return _localDataSource.deleteCitizen(id);
  }
}

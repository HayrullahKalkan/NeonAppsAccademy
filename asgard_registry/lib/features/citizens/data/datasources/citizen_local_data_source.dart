import '../models/citizen_model.dart';

abstract class CitizenLocalDataSource {
  Future<List<CitizenModel>> getCitizens();

  Future<int> addCitizen(CitizenModel citizen);

  Future<void> updateCitizen(CitizenModel citizen);

  Future<void> deleteCitizen(int id);
}

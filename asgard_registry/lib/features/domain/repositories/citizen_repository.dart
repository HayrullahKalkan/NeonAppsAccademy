import '../entities/citizen.dart';

abstract class CitizenRepository {
  Future<List<Citizen>> getCitizens();

  Future<int> addCitizen(Citizen citizen);

  Future<void> updateCitizen(Citizen citizen);

  Future<void> deleteCitizen(int id);
}

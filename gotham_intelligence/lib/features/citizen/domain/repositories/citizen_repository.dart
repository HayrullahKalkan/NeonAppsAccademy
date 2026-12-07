import 'package:gotham_intelligence/core/result/result.dart';
import 'package:gotham_intelligence/features/citizen/domain/entities/citizen.dart';

abstract class CitizenRepository {
  Future<Result<Citizen>> getCitizen(int id);
}

import 'package:gotham_intelligence/core/error/exceptions.dart';
import 'package:gotham_intelligence/core/error/failures.dart';
import 'package:gotham_intelligence/core/result/result.dart';
import 'package:gotham_intelligence/features/citizen/data/datasources/citizen_remote_data_source.dart';
import 'package:gotham_intelligence/features/citizen/domain/entities/citizen.dart';
import 'package:gotham_intelligence/features/citizen/domain/repositories/citizen_repository.dart';

class CitizenRepositoryImpl implements CitizenRepository {
  final CitizenRemoteDataSource remoteDataSource;

  const CitizenRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<Citizen>> getCitizen(int id) async {
    try {
      final citizen = await remoteDataSource.getCitizen(id);

      return Succes<Citizen>(citizen);
    } on ServerException catch (e) {
      return FailureResult<Citizen>(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return FailureResult<Citizen>(NetworkFailure(e.message));
    } on ParsingException catch (e) {
      return FailureResult<Citizen>(ParsingFailure(e.message));
    } on Exception {
      return const FailureResult<Citizen>(
        UnexpectedFailure('An unexpected error occurred.'),
      );
    }
  }
}

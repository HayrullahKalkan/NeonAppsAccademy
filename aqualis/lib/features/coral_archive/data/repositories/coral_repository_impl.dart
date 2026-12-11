import '../../domain/entities/coral_fragment.dart';
import '../../domain/entities/discovery_date_range.dart';
import '../../domain/repositories/coral_repository.dart';
import '../datasources/coral_local_data_source.dart';
import '../models/coral_fragment_model.dart';

class CoralRepositoryImpl implements CoralRepository {
  final CoralLocalDataSource _localDataSource;

  CoralRepositoryImpl(this._localDataSource);

  @override
  Future<List<CoralFragment>> getFragments({
    String keyword = '',
    String? category,
    DiscoveryDateRange? dateRange,
    int offset = 0,
    int limit = 30,
  }) async {
    final models = await _localDataSource.getFragments(
      keyword: keyword,
      category: category,
      dateRange: dateRange,
      offset: offset,
      limit: limit,
    );

    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<int> addFragment(CoralFragment fragment) {
    final model = CoralFragmentModel.fromEntity(fragment);

    return _localDataSource.addFragment(model);
  }

  @override
  Future<int> updateFragment(CoralFragment fragment) {
    final model = CoralFragmentModel.fromEntity(fragment);

    return _localDataSource.updateFragment(model);
  }

  @override
  Future<bool> deleteFragment(int id) {
    return _localDataSource.deleteFragment(id);
  }

  @override
  Future<int> countFragments() {
    return _localDataSource.countFragments();
  }
}

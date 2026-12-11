import '../../../../objectbox.g.dart';
import '../../domain/entities/discovery_date_range.dart';
import '../models/coral_fragment_model.dart';
import 'coral_local_data_source.dart';

class CoralLocalDataSourceImpl implements CoralLocalDataSource {
  final Box<CoralFragmentModel> _box;

  CoralLocalDataSourceImpl(Store store)
    : _box = store.box<CoralFragmentModel>();

  @override
  Future<int> addFragment(CoralFragmentModel model) {
    return _box.putAsync(model, mode: PutMode.insert);
  }

  @override
  Future<int> updateFragment(CoralFragmentModel model) {
    return _box.putAsync(model, mode: PutMode.update);
  }

  @override
  Future<bool> deleteFragment(int id) {
    return _box.removeAsync(id);
  }

  @override
  Future<CoralFragmentModel?> getFragmentById(int id) {
    return _box.getAsync(id);
  }

  @override
  Future<List<int>> addFragments(List<CoralFragmentModel> models) {
    return _box.putManyAsync(models, mode: PutMode.insert);
  }

  @override
  Future<int> countFragments() async {
    return _box.count();
  }

  @override
  Future<List<CoralFragmentModel>> getFragments({
    String keyword = '',
    String? category,
    DiscoveryDateRange? dateRange,
    int offset = 0,
    int limit = 30,
  }) async {
    if (offset < 0 || limit <= 0) {
      throw ArgumentError('Invalid pagination values');
    }

    Condition<CoralFragmentModel>? condition;

    final searchText = keyword.trim();

    if (searchText.isNotEmpty) {
      condition = _buildSearchCondition(searchText);
    }

    if (category != null && category.isNotEmpty) {
      final categoryCondition = CoralFragmentModel_.category.equals(
        category,
        caseSensitive: false,
      );

      condition = condition == null
          ? categoryCondition
          : condition.and(categoryCondition);
    }

    if (dateRange != null) {
      final dateCondition = _buildDateCondition(dateRange);

      condition = condition == null
          ? dateCondition
          : condition.and(dateCondition);
    }

    final query = _box
        .query(condition)
        .order(CoralFragmentModel_.discoveryDate, flags: Order.descending)
        .order(CoralFragmentModel_.id, flags: Order.descending)
        .build();

    try {
      query.offset = offset;
      query.limit = limit;

      return await query.findAsync();
    } finally {
      query.close();
    }
  }

  Condition<CoralFragmentModel> _buildSearchCondition(String keyword) {
    return CoralFragmentModel_.title
        .contains(keyword, caseSensitive: false)
        .or(CoralFragmentModel_.species.contains(keyword, caseSensitive: false))
        .or(
          CoralFragmentModel_.description.contains(
            keyword,
            caseSensitive: false,
          ),
        )
        .or(
          CoralFragmentModel_.location.contains(keyword, caseSensitive: false),
        );
  }

  Condition<CoralFragmentModel> _buildDateCondition(DiscoveryDateRange range) {
    final first = range.start.toLocal();
    final last = range.end.toLocal();
    final start = DateTime(first.year, first.month, first.day);
    final endExclusive = DateTime(last.year, last.month, last.day + 1);
    if (!start.isBefore(endExclusive)) {
      throw ArgumentError('The end date must be on or after the start date.');
    }
    return CoralFragmentModel_.discoveryDate
        .greaterOrEqualDate(start)
        .and(CoralFragmentModel_.discoveryDate.lessThanDate(endExclusive));
  }

  Future<List<CoralFragmentModel>> readAllForBenchmark() => _box.getAllAsync();

  Future<List<int>> updateAllForBenchmark(List<CoralFragmentModel> models) =>
      _box.putManyAsync(models, mode: PutMode.update);

  Future<int> deleteAllForBenchmark(List<int> ids) => _box.removeManyAsync(ids);
}

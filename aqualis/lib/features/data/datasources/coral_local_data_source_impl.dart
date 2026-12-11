import 'package:objectbox/objectbox.dart';

import '../../../../objectbox.g.dart';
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
    DateTime? date,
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

    if (date != null) {
      final dateCondition = _buildDateCondition(date);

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

  Condition<CoralFragmentModel> _buildDateCondition(DateTime date) {
    final localDate = date.toLocal();

    final start = DateTime(localDate.year, localDate.month, localDate.day);

    final end = DateTime(localDate.year, localDate.month, localDate.day + 1);

    return CoralFragmentModel_.discoveryDate
        .greaterOrEqualDate(start)
        .and(CoralFragmentModel_.discoveryDate.lessThanDate(end));
  }
}

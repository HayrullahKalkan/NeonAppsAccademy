import '../entities/coral_fragment.dart';
import '../entities/discovery_date_range.dart';

abstract class CoralRepository {
  Future<List<CoralFragment>> getFragments({
    String keyword = '',
    String? category,
    DiscoveryDateRange? dateRange,
    int offset = 0,
    int limit = 30,
  });

  Future<int> addFragment(CoralFragment fragment);

  Future<int> updateFragment(CoralFragment fragment);

  Future<bool> deleteFragment(int id);

  Future<int> countFragments();
}

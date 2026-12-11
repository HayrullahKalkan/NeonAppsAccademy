import '../../domain/entities/discovery_date_range.dart';
import '../models/coral_fragment_model.dart';

abstract class CoralLocalDataSource {
  Future<List<CoralFragmentModel>> getFragments({
    String keyword = '',
    String? category,
    DiscoveryDateRange? dateRange,
    int offset = 0,
    int limit = 30,
  });

  Future<CoralFragmentModel?> getFragmentById(int id);

  Future<int> addFragment(CoralFragmentModel model);

  Future<int> updateFragment(CoralFragmentModel model);

  Future<bool> deleteFragment(int id);

  Future<List<int>> addFragments(List<CoralFragmentModel> models);

  Future<int> countFragments();
}

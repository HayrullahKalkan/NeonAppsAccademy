import '../entities/coral_fragment.dart';

abstract class CoralRepository {
  Future<List<CoralFragment>> getFragments({
    String keyword = '',
    String? category,
    DateTime? date,
    int offset = 0,
    int limit = 30,
  });

  Future<CoralFragment?> getFragmentById(int id);

  Future<int> addFragment(CoralFragment fragment);

  Future<int> updateFragment(CoralFragment fragment);

  Future<bool> deleteFragment(int id);

  Future<List<int>> addFragments(List<CoralFragment> fragments);

  Future<int> countFragments();
}

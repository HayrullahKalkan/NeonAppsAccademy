import 'dart:async';

import 'package:aqualis/features/coral_archive/domain/entities/coral_fragment.dart';
import 'package:aqualis/features/coral_archive/domain/entities/discovery_date_range.dart';
import 'package:aqualis/features/coral_archive/domain/repositories/coral_repository.dart';
import 'package:aqualis/features/coral_archive/presentation/cubit/coral_cubit.dart';
import 'package:aqualis/features/coral_archive/presentation/cubit/coral_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an exact page has no continuation and a partial last page is appended once', () async {
    final repository = _ArchiveRepository();
    final cubit = CoralCubit(repository);
    addTearDown(cubit.close);

    final exactPage = cubit.loadFragments();
    repository.requests.single.results.complete(
      List.generate(30, (index) => _fragment(index + 1)),
    );
    await exactPage;
    expect(cubit.state.fragments, hasLength(30));
    expect(cubit.state.hasMore, isFalse);

    final firstPage = cubit.loadFragments();
    repository.requests.last.results.complete(
      List.generate(31, (index) => _fragment(index + 1)),
    );
    await firstPage;
    expect(cubit.state.fragments, hasLength(30));
    expect(cubit.state.hasMore, isTrue);

    final more = cubit.loadMore();
    final duplicate = cubit.loadMore();
    expect(repository.requests.last.offset, 30);
    expect(repository.requests.last.limit, 31);
    expect(repository.requests, hasLength(3));
    repository.requests.last.results.complete([_fragment(31), _fragment(32)]);
    await Future.wait([more, duplicate]);
    expect(
      cubit.state.fragments.map((fragment) => fragment.id),
      List.generate(32, (index) => index + 1),
    );
    expect(cubit.state.hasMore, isFalse);
    expect(() => cubit.state.fragments.clear(), throwsUnsupportedError);
  });

  testWidgets(
    'debounces search and discards the previous result when it completes later',
    (tester) async {
      final repository = _ArchiveRepository();
      final cubit = CoralCubit(repository);
      final originalQuery = cubit.loadFragments();

      cubit.searchFragments('na');
      await tester.pump(const Duration(milliseconds: 200));
      cubit.searchFragments('nautilus');
      await tester.pump(const Duration(milliseconds: 349));
      expect(repository.requests, hasLength(1));
      await tester.pump(const Duration(milliseconds: 1));
      expect(repository.requests, hasLength(2));
      expect(repository.requests.last.keyword, 'nautilus');

      repository.requests.last.results.complete([_fragment(10)]);
      await tester.pump();
      repository.requests.first.results.complete([_fragment(1)]);
      await originalQuery;
      expect(cubit.state.status, CoralStatus.success);
      expect(cubit.state.fragments.single.id, 10);

      final range = (start: DateTime(2026, 2, 1), end: DateTime(2026, 2, 4));
      final filtered = cubit.filterByDate(range);
      expect(repository.requests.last.dateRange, range);
      repository.requests.last.results.complete([]);
      await filtered;
      expect(cubit.state.fragments, isEmpty);

      cubit.searchFragments('coral');
      await cubit.close();
      await tester.pump(const Duration(milliseconds: 350));
      expect(repository.requests, hasLength(3));
    },
  );
}

CoralFragment _fragment(int id) => CoralFragment(
  id: id,
  title: 'Coral $id',
  species: '',
  category: 'Marine Life',
  description: '',
  location: 'Reef',
  discoveryDate: DateTime(2026),
);

class _Request {
  final String keyword;
  final DiscoveryDateRange? dateRange;
  final int offset;
  final int limit;
  final results = Completer<List<CoralFragment>>();

  _Request(this.keyword, this.dateRange, this.offset, this.limit);
}

class _ArchiveRepository implements CoralRepository {
  final requests = <_Request>[];

  @override
  Future<List<CoralFragment>> getFragments({
    String keyword = '',
    String? category,
    DiscoveryDateRange? dateRange,
    int offset = 0,
    int limit = 30,
  }) {
    final request = _Request(keyword, dateRange, offset, limit);
    requests.add(request);
    return request.results.future;
  }

  @override
  Future<int> countFragments() async => 32;

  @override
  Future<int> addFragment(CoralFragment fragment) async =>
      throw UnimplementedError();

  @override
  Future<int> updateFragment(CoralFragment fragment) async =>
      throw UnimplementedError();

  @override
  Future<bool> deleteFragment(int id) async => throw UnimplementedError();
}

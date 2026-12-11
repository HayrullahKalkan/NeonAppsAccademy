import 'dart:io';

import 'package:aqualis/core/database/objectbox_service.dart';
import 'package:aqualis/features/coral_archive/data/datasources/coral_local_data_source_impl.dart';
import 'package:aqualis/features/coral_archive/data/models/coral_fragment_model.dart';
import 'package:aqualis/features/coral_archive/data/repositories/objectbox_performance_repository.dart';
import 'package:aqualis/features/coral_archive/domain/repositories/performance_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final nativeEnabled = Platform.environment['AQUALIS_NATIVE_TESTS'] == '1';

  group('native ObjectBox', skip: nativeEnabled ? null : 'Set AQUALIS_NATIVE_TESTS=1 with the ObjectBox native library available.', () {
    test('CRUD, case-insensitive search and inclusive calendar range survive reopen', () async {
      final directory = await Directory.systemTemp.createTemp(
        'aqualis_fixture_',
      );
      var service = await ObjectBoxService.openDirectory(directory.path);
      addTearDown(() async {
        service.close();
        await directory.delete(recursive: true);
      });
      var source = CoralLocalDataSourceImpl(service.store);
      final ids = await source.addFragments([
        _model('Midnight nautilus', DateTime(2026, 3, 10)),
        _model(
          'Reef',
          DateTime(2026, 3, 11, 23, 59, 59, 999),
          species: 'Chambered Nautilus',
        ),
        _model('Nautilus outside', DateTime(2026, 3, 12)),
      ]);
      final result = await source.getFragments(
        keyword: 'NAUTILUS',
        category: 'marine life',
        dateRange: (start: DateTime(2026, 3, 10), end: DateTime(2026, 3, 11)),
      );
      expect(result.map((fragment) => fragment.id), [ids[1], ids[0]]);

      final edited = result.first..location = 'Updated location';
      await source.updateFragment(edited);
      expect(await source.deleteFragment(ids.last), isTrue);
      service.close();
      service = await ObjectBoxService.openDirectory(directory.path);
      source = CoralLocalDataSourceImpl(service.store);
      expect(await source.countFragments(), 2);
      expect(
        (await source.getFragmentById(edited.id))?.location,
        'Updated location',
      );
      expect(await source.getFragmentById(ids.last), isNull);
    });

    test('measures all sizes in a separate database and keeps the archive intact', () async {
      final directory = await Directory.systemTemp.createTemp(
        'aqualis_archive_fixture_',
      );
      final service = await ObjectBoxService.openDirectory(directory.path);
      addTearDown(() async {
        service.close();
        await directory.delete(recursive: true);
      });
      final source = CoralLocalDataSourceImpl(service.store);
      final sentinel = await source.addFragment(
        _model('Preserve this fragment', DateTime(2026)),
      );

      const benchmark = ObjectBoxPerformanceRepository();
      for (final size in [1000, 5000, 10000, 50000]) {
        final result = await benchmark.run(size);
        expect(result.recordCount, size);
        expect(
          result.measurements.map((measurement) => measurement.operation),
          PerformanceOperation.values,
        );
        expect(result.measurements.map((measurement) => measurement.records), [
          size,
          30,
          size,
          size,
          size,
        ]);
        for (final measurement in result.measurements) {
          expect(measurement.elapsed.inMicroseconds, greaterThan(0));
        }
        final elapsed = result.measurements
            .map(
              (measurement) =>
                  '${measurement.operation.name}=${measurement.elapsed.inMicroseconds} us',
            )
            .join(', ');
        stdout.writeln('BENCHMARK $size | $elapsed');
      }

      expect(await source.countFragments(), 1);
      expect(
        (await source.getFragmentById(sentinel))?.title,
        'Preserve this fragment',
      );
    }, timeout: const Timeout(Duration(minutes: 2)));
  });
}

CoralFragmentModel _model(String title, DateTime date, {String species = ''}) =>
    CoralFragmentModel(
      title: title,
      species: species,
      category: 'Marine Life',
      description: '',
      location: 'Reef',
      discoveryDate: date,
    );

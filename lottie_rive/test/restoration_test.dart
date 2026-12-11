import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie_rive/app.dart';
import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/models/restoration_status.dart';
import 'package:lottie_rive/services/storage_service.dart';

void main() {
  test(
    'pause persists the frame and concurrent commands cannot race a write',
    () async {
      final storage = _MemoryStorage();
      final cubit = RestorationCubit(storage);
      addTearDown(cubit.close);

      cubit.startRestoration();
      cubit.startRestoration();
      cubit.updateProgress(0.42);
      expect(cubit.state.percentage, closeTo(42, 0.0001));
      expect(cubit.state.blur, closeTo(5.8, 0.0001));
      final pendingWrite = Completer<void>();
      storage.pendingWrite = pendingWrite;
      final pause = cubit.stopRestoration();
      cubit.startRestoration();
      await cubit.resetRestoration();
      cubit.updateProgress(0.85);
      expect(cubit.state.progress, 0.42);
      expect(cubit.state.canStart, isFalse);

      pendingWrite.complete();
      await pause;
      expect(storage.progress, 0.42);
      expect(storage.saved, [0.42]);

      final reopened = RestorationCubit(
        storage,
        savedProgress: await storage.loadProgress(),
      );
      addTearDown(reopened.close);
      expect(reopened.state.status, RestorationStatus.paused);
      reopened.startRestoration();
      reopened.updateProgress(0.25);
      expect(reopened.state.progress, 0.42);
      reopened.updateProgress(1);
      await Future<void>.delayed(Duration.zero);
      expect(reopened.state.status, RestorationStatus.completed);
      expect(storage.progress, 1);
      await reopened.resetRestoration();
      expect(storage.progress, 0);
      expect(reopened.state.status, RestorationStatus.initial);
    },
  );

  test('a storage error can retry the same paused progress', () async {
    final storage = _MemoryStorage()..failNextWrite = true;
    final cubit = RestorationCubit(storage, savedProgress: 0.1);
    addTearDown(cubit.close);
    cubit.startRestoration();
    cubit.updateProgress(0.3);
    await cubit.stopRestoration();
    expect(cubit.state.saveFailed, isTrue);
    expect(cubit.state.progress, 0.3);
    await cubit.retrySave();
    expect(cubit.state.saveFailed, isFalse);
    expect(storage.progress, 0.3);
  });

  testWidgets(
    'splash restores progress and animation continues from the saved frame',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      addTearDown(tester.view.reset);
      final storage = _MemoryStorage()..progress = 0.25;
      await tester.pumpWidget(MyApp(storage: storage));
      expect(find.text('NORMANDY'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.text('Normandy Archives'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);

      final continueButton = find.text('Continue');
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      final stopButton = find.widgetWithText(OutlinedButton, 'Stop');
      await tester.ensureVisible(stopButton);
      await tester.tap(stopButton);
      await tester.pump();
      expect(storage.progress, closeTo(0.35, 0.02));
      expect(find.text('Restoration paused'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

class _MemoryStorage implements StorageService {
  double progress = 0;
  bool failNextWrite = false;
  Completer<void>? pendingWrite;
  final saved = <double>[];

  @override
  Future<double> loadProgress() async => progress;

  @override
  Future<void> saveProgress(double value) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('Storage unavailable');
    }
    final write = pendingWrite;
    pendingWrite = null;
    if (write != null) await write.future;
    progress = value;
    saved.add(value);
  }

  @override
  Future<void> clearProgress() async {
    progress = 0;
  }
}

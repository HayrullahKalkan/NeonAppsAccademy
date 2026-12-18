import 'dart:ui';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'crash_reporter.dart';

class FirebaseCrashReporter implements CrashReporter {
  FirebaseCrashReporter({FirebaseCrashlytics? crashlytics})
    : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;

  /// main() içinde, runApp'ten ÖNCE çağrılır.
  /// Yakalanmamış tüm hataları Crashlytics'e yönlendirir.
  void installErrorHandlers() {
    // 1. Flutter framework'ünün yakaladığı hatalar (build, layout, çizim)
    FlutterError.onError = (details) {
      FlutterError.presentError(details); // konsolda görmeye devam et
      _crashlytics.recordFlutterFatalError(details);
    };

    // 2. Framework dışındaki yakalanmamış asenkron hatalar
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true; // "bu hatayı ele aldım"
    };
  }

  @override
  Future<void> setUserId(String? uid) =>
      _crashlytics.setUserIdentifier(uid ?? '');

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) =>
      _crashlytics.recordError(error, stackTrace, reason: reason, fatal: fatal);

  @override
  void testCrash() => _crashlytics.crash();
}

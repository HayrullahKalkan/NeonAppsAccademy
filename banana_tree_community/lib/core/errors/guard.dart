import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'failure.dart';
import 'firebase_error_messages.dart';

/// Future'lar için: her hatayı Failure'a çevirir.
Future<T> guardFirebase<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on Failure {
    rethrow;
  } on FirebaseException catch (e) {
    _log(e);
    throw Failure(firebaseErrorMessage(e));
  } catch (_) {
    throw const Failure('Beklenmeyen bir hata oluştu.');
  }
}

/// Stream'ler için: veriye dokunmaz, sadece hataları Failure'a çevirir.
Stream<T> guardFirebaseStream<T>(Stream<T> stream) {
  return stream.transform(
    StreamTransformer<T, T>.fromHandlers(
      handleError: (error, stackTrace, sink) {
        if (error is Failure) {
          sink.addError(error, stackTrace);
        } else if (error is FirebaseException) {
          _log(error);
          sink.addError(Failure(firebaseErrorMessage(error)), stackTrace);
        } else {
          sink.addError(
            const Failure('Beklenmeyen bir hata oluştu.'),
            stackTrace,
          );
        }
      },
    ),
  );
}

void _log(FirebaseException e) =>
    debugPrint('🔥 FirebaseException [${e.plugin}] ${e.code}: ${e.message}');

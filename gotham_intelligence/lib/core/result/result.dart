import 'package:gotham_intelligence/core/error/failures.dart';

sealed class Result<T> {
  const Result();
}

final class Succes<T> extends Result<T> {
  final T data;
  const Succes(this.data);
}

final class FailureResult<T> extends Result<T> {
  final Failure failure;

  const FailureResult(this.failure);
}

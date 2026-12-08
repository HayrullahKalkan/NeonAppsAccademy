import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  final Dio _dio;
  final int maxRetries;

  static const String _retryCountKey = 'retry_count';

  RetryInterceptor({required Dio dio, this.maxRetries = 2}) : _dio = dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;

    final retryCount = request.extra[_retryCountKey] as int? ?? 0;

    if (!_shouldRetry(err) || retryCount >= maxRetries) {
      handler.next(err);
      return;
    }

    final nextRetryCount = retryCount + 1;

    await Future.delayed(Duration(seconds: nextRetryCount));

    if (request.cancelToken?.isCancelled == true) {
      handler.next(request.cancelToken?.cancelError ?? err);
      return;
    }

    final retryRequest = request.copyWith(
      extra: {...request.extra, _retryCountKey: nextRetryCount},
    );

    try {
      final response = await _dio.fetch<dynamic>(retryRequest);

      handler.resolve(response);
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  bool _shouldRetry(DioException error) {
    if (error.requestOptions.method.toUpperCase() != 'GET') {
      return false;
    }

    if (error.requestOptions.cancelToken?.isCancelled == true) {
      return false;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;

        return const {408, 500, 502, 503, 504}.contains(statusCode);

      default:
        return false;
    }
  }
}

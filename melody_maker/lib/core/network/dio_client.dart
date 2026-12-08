import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:melody_maker/core/constants/api_constants.dart';
import 'package:melody_maker/core/network/interceptors/logging_interceptor.dart';
import 'package:melody_maker/core/network/interceptors/retry_interceptor.dart';

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json'},
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(LoggingInterceptor());
    }

    _dio.interceptors.add(RetryInterceptor(dio: _dio, maxRetries: 2));
  }

  Dio get dio => _dio;
}

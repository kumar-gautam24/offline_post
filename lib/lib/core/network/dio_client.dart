// lib/core/network/dio_client.dart

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

/// Creates a configured [Dio] instance with timeouts and logging.
Dio createDioClient() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => obj.toString(),
    ),
  );

  return dio;
}

import 'package:dio/dio.dart';

Dio createApiClient(Uri origin) => Dio(
  BaseOptions(
    baseUrl: origin.toString(),
    connectTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    contentType: Headers.jsonContentType,
    headers: {'Accept': 'application/json, application/problem+json'},
    // Token-bearing responses must never be forwarded to a redirected origin.
    followRedirects: false,
  ),
);

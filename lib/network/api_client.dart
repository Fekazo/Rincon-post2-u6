import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/services.dart';
import 'token_interceptor.dart';

class ApiClient {
  static Dio? _instance;

  static Future<Dio> getInstance() async {
    if (_instance != null) return _instance!;
    _instance = await _crearDioSeguro();
    return _instance!;
  }

  static Future<Dio> _crearDioSeguro() async {
    final certData = await rootBundle.load('assets/certs/server_cert.pem');
    final certBytes = certData.buffer.asUint8List();

    final secCtx = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificatesBytes(certBytes);

    final httpClient = HttpClient(context: secCtx)
      ..connectionTimeout = const Duration(seconds: 10);

    final adapter = IOHttpClientAdapter(
      createHttpClient: () => httpClient,
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://192.168.1.6:8443',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    )..httpClientAdapter = adapter;

    dio.interceptors.add(TokenInterceptor());

    assert(() {
      dio.interceptors.add(LogInterceptor(
        responseBody: false,
        requestHeader: true,
      ));
      return true;
    }());

    return dio;
  }
}
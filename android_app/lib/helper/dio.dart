import 'package:dio/dio.dart';

// --- 1. Setup Dio (Sudah diperbaiki typo-nya) ---
final BaseOptions _options = BaseOptions(
  baseUrl: "http://10.0.2.2:3000/api", // Pakai 10.0.2.2 kalau di Android Emulator
  connectTimeout: const Duration(seconds: 5),
  receiveTimeout: const Duration(seconds: 5),
  headers: {
    "Content-Type": "application/json",
    "Accept": "application/json",
  },
);

final Dio api = Dio(_options)
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        return handler.next(options);
      },
      onError: (DioException error, handler) {
        print('Error Status: ${error.response?.statusCode}');
        print('Error Data: ${error.response?.data}');
        return handler.next(error);
      },
    ),
  );
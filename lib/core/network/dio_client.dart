import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DioClient {
  late final Dio dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  DioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'http://localhost:8000/api/v1', // use true dev server IP (e.g. 10.0.2.2 for Android sim) depending on device
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Fetch token from secure storage and append it
          final token = await _storage.read(key: 'access_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options); // continue
        },
        onError: (DioException e, handler) async {
          // Handle 401s (Token refresh logic could hook in here)
          if (e.response?.statusCode == 401) {
             // Handle logout or refresh
          }
          return handler.next(e);
        },
      ),
    );
  }
}

// Global instance (can also be managed by Riverpod)
final dioClient = DioClient();

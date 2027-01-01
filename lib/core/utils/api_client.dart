import 'package:dio/dio.dart';
import '../constants/api_config.dart';

/// Standard typed API exception for future REST API repositories.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  const ApiException(this.message, {this.statusCode, this.code});

  @override
  String toString() => message;
}

/// Standard typed API response wrapper for future REST endpoints.
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });
}

/// Ready-to-connect Dio HTTP client configured with placeholder base URL & interceptors.
/// Not called during mock-frontend phase, enabling drop-in backend swap later.
class SalonApiClient {
  late final Dio dio;

  SalonApiClient({String? accessToken}) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (accessToken != null && accessToken.isNotEmpty)
            'Authorization': 'Bearer $accessToken',
        },
      ),
    );
  }
}

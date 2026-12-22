import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

enum ApiErrorType { noInternet, database, server }

class ApiException implements Exception {
  const ApiException(this.type, this.message);

  final ApiErrorType type;
  final String message;

  static ApiException fromTransport(Object error) {
    if (error is SocketException ||
        error is TimeoutException ||
        error is HandshakeException ||
        error is HttpException) {
      return const ApiException(
        ApiErrorType.noInternet,
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
      );
    }
    if (error is ApiException) return error;
    return ApiException(ApiErrorType.server, 'Gagal terhubung ke server: $error');
  }

  static ApiException fromResponse(http.Response response, dynamic body) {
    final message = body is Map
        ? body['message']?.toString()
        : null;
    final combined = '${message ?? ''} ${response.reasonPhrase ?? ''}'.toLowerCase();

    if (response.statusCode == 503 ||
        combined.contains('database') ||
        combined.contains('mysql') ||
        combined.contains('pdo') ||
        combined.contains('koneksi')) {
      return const ApiException(
        ApiErrorType.database,
        'Database tidak dapat diakses. Coba lagi beberapa saat.',
      );
    }

    if (response.statusCode == 408 || response.statusCode == 504) {
      return const ApiException(
        ApiErrorType.noInternet,
        'Koneksi ke server terputus atau terlalu lama.',
      );
    }

    return ApiException(
      ApiErrorType.server,
      message?.isNotEmpty == true
          ? message!
          : 'Server gagal memproses permintaan (HTTP ${response.statusCode}).',
    );
  }

  @override
  String toString() => message;
}

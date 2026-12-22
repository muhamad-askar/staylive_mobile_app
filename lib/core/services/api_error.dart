import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'preferences_service.dart';

enum ApiErrorType { noInternet, database, server }

class ApiException implements Exception {
  const ApiException(this.type, this.message);

  final ApiErrorType type;
  final String message;

  Future<void> persist() async {
    final preferences = PreferencesService.instance;
    await preferences.setLastApiError(type: type.name, message: message);
    if (type == ApiErrorType.noInternet) {
      await preferences.setInternetAvailable(false);
    } else if (type == ApiErrorType.database) {
      await preferences.setDatabaseAvailable(false);
    }
  }

  static Future<void> persistSuccess() async {
    final preferences = PreferencesService.instance;
    await preferences.setInternetAvailable(true);
    await preferences.setDatabaseAvailable(true);
    await preferences.clearLastApiError();
  }

  static ApiException fromTransport(Object error) {
    if (error is SocketException ||
        error is TimeoutException ||
        error is HandshakeException ||
        error is HttpException ||
        error is http.ClientException) {
      return const ApiException(
        ApiErrorType.noInternet,
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
      );
    }
    if (error is ApiException) return error;
    return ApiException(
      ApiErrorType.server,
      'Gagal terhubung ke server: $error',
    );
  }

  static ApiException fromResponse(http.Response response, dynamic body) {
    final message = body is Map ? body['message']?.toString() : null;
    final combined = '${message ?? ''} ${response.reasonPhrase ?? ''}'
        .toLowerCase();

    if (response.statusCode == 503 ||
        response.statusCode == 502 ||
        response.statusCode == 500 &&
            (combined.contains('database') ||
                combined.contains('mysql') ||
                combined.contains('pdo')) ||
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

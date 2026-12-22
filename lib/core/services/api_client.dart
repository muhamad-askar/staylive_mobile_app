import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_error.dart';

class ApiClient {
  const ApiClient({this.timeout = const Duration(seconds: 12)});

  final Duration timeout;

  Future<Map<String, dynamic>> postJson(
    String url,
    Map<String, dynamic> payload,
  ) async {
    http.Response response;
    try {
      response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(timeout);
    } catch (error) {
      final apiError = ApiException.fromTransport(error);
      await apiError.persist();
      throw apiError;
    }

    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = null;
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        (body is Map &&
            body['status'] != null &&
            body['status'] != 'success')) {
      final apiError = ApiException.fromResponse(response, body);
      await apiError.persist();
      throw apiError;
    }

    if (body is! Map) {
      const apiError = ApiException(
        ApiErrorType.server,
        'Respons server tidak valid.',
      );
      await apiError.persist();
      throw apiError;
    }

    await ApiException.persistSuccess();
    return Map<String, dynamic>.from(body);
  }
}

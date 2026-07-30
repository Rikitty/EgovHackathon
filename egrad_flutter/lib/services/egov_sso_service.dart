import 'dart:convert';

import 'package:http/http.dart' as http;

class EgovSsoService {
  EgovSsoService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> signIn({
    required String supabaseUrl,
    required String publishableKey,
    required String accessToken,
    required String exchangeCode,
  }) async {
    final normalizedUrl = supabaseUrl.trim().replaceFirst(RegExp(r'/$'), '');
    final code = exchangeCode.trim();
    if (normalizedUrl.isEmpty || publishableKey.trim().isEmpty) {
      throw const EgovSsoException(
        'Secure sign-in service is not configured.',
      );
    }
    if (code.isEmpty) {
      throw const EgovSsoException('Enter the one-time code from eGovPH.');
    }

    final response = await _client.post(
      Uri.parse('$normalizedUrl/functions/v1/egov-sso'),
      headers: {
        'apikey': publishableKey.trim(),
        'Authorization': 'Bearer ${accessToken.trim()}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'exchange_code': code}),
    );

    Map<String, dynamic> body;
    try {
      final decoded = jsonDecode(response.body);
      body = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } on FormatException {
      body = <String, dynamic>{};
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw EgovSsoException(
        body['error']?.toString() ?? 'eGovPH sign-in could not be completed.',
      );
    }
    if (body['authenticated'] != true) {
      throw const EgovSsoException('eGovPH sign-in could not be verified.');
    }

    final rawProfile = body['profile'];
    return rawProfile is Map
        ? Map<String, dynamic>.from(rawProfile)
        : <String, dynamic>{};
  }
}

class EgovSsoException implements Exception {
  const EgovSsoException(this.message);

  final String message;

  @override
  String toString() => message;
}

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class CvStorageService {
  CvStorageService({http.Client? client}) : _client = client ?? http.Client();

  static const bucketName = 'cv-pdfs';

  final http.Client _client;

  Future<String> uploadPdf({
    required String baseUrl,
    required String publishableKey,
    required String accessToken,
    required String userId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (baseUrl.trim().isEmpty ||
        publishableKey.trim().isEmpty ||
        accessToken.trim().isEmpty ||
        userId.trim().isEmpty) {
      throw const FormatException('Supabase Storage is not configured.');
    }

    final safeName = _safeFileName(fileName);
    final uniquePart =
        '${DateTime.now().toUtc().microsecondsSinceEpoch}'
        '-${Random.secure().nextInt(0x7fffffff)}';
    final storedName = '$uniquePart-$safeName';
    final objectPath = '${userId.trim()}/$storedName';
    final normalizedBase = baseUrl.trim().replaceFirst(RegExp(r'/$'), '');
    final uri = Uri.parse(
      '$normalizedBase/storage/v1/object/$bucketName/'
      '${Uri.encodeComponent(userId.trim())}/'
      '${Uri.encodeComponent(storedName)}',
    );

    final response = await _client.post(
      uri,
      headers: {
        'apikey': publishableKey.trim(),
        'Authorization': 'Bearer ${accessToken.trim()}',
        'Content-Type': 'application/pdf',
        'x-upsert': 'false',
      },
      body: bytes,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CvStorageException(
        response.statusCode,
        _errorMessage(response.body),
      );
    }
    return objectPath;
  }

  String _safeFileName(String value) {
    final base = value
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-');
    final normalized = base.toLowerCase().endsWith('.pdf') ? base : '$base.pdf';
    return normalized.isEmpty || normalized == '.pdf'
        ? 'resume.pdf'
        : normalized;
  }

  String _errorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        return decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            'Upload failed.';
      }
    } on FormatException {
      // Use the response body below when it is not JSON.
    }
    return body.trim().isEmpty ? 'Upload failed.' : body.trim();
  }
}

class CvStorageException implements Exception {
  const CvStorageException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'Supabase upload error $statusCode: $message';
}

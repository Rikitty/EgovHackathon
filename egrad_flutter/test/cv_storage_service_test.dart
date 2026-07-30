import 'dart:typed_data';

import 'package:egrad_flutter/services/cv_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('uploads a PDF to the anonymous Supabase folder', () async {
    late http.Request captured;
    final service = CvStorageService(
      client: MockClient((request) async {
        captured = request;
        return http.Response('{"Key":"cv-pdfs/anonymous/test.pdf"}', 200);
      }),
    );

    final path = await service.uploadPdf(
      baseUrl: 'https://example.supabase.co',
      publishableKey: 'sb_publishable_test',
      fileName: 'Juan CV.pdf',
      bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D]),
    );

    expect(path, startsWith('anonymous/'));
    expect(path, endsWith('-Juan-CV.pdf'));
    expect(captured.headers['apikey'], 'sb_publishable_test');
    expect(captured.headers['content-type'], 'application/pdf');
    expect(
      captured.url.path,
      contains('/storage/v1/object/cv-pdfs/anonymous/'),
    );
  });

  test('surfaces a Supabase storage error', () async {
    final service = CvStorageService(
      client: MockClient(
        (_) async => http.Response(
          '{"message":"new row violates row-level security policy"}',
          403,
        ),
      ),
    );

    expect(
      () => service.uploadPdf(
        baseUrl: 'https://example.supabase.co',
        publishableKey: 'sb_publishable_test',
        fileName: 'resume.pdf',
        bytes: Uint8List(5),
      ),
      throwsA(
        isA<CvStorageException>().having(
          (error) => error.message,
          'message',
          contains('row-level security'),
        ),
      ),
    );
  });
}

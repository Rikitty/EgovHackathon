import 'dart:typed_data';

import 'package:egrad_flutter/services/cv_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

void main() {
  const service = CvPdfService();

  test('extracts text from an uploaded PDF', () async {
    final document = PdfDocument();
    document.pages.add().graphics.drawString(
      'Flutter developer with public service experience',
      PdfStandardFont(PdfFontFamily.helvetica, 12),
    );
    final bytes = Uint8List.fromList(await document.save());
    document.dispose();

    final text = service.extractText(fileName: 'resume.pdf', bytes: bytes);

    expect(text, contains('Flutter developer'));
  });

  test('rejects files larger than 5 MB', () {
    final bytes = Uint8List(CvPdfService.maxFileSizeBytes + 1);

    expect(
      () => service.extractText(fileName: 'resume.pdf', bytes: bytes),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('5 MB'),
        ),
      ),
    );
  });

  test('rejects a non-PDF file', () {
    expect(
      () => service.extractText(
        fileName: 'resume.txt',
        bytes: Uint8List.fromList('not a pdf'.codeUnits),
      ),
      throwsA(isA<FormatException>()),
    );
  });
}

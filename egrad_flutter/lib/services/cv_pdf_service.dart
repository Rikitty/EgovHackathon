import 'dart:typed_data';

import 'package:syncfusion_flutter_pdf/pdf.dart';

class CvPdfService {
  const CvPdfService();

  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  String extractText({required String fileName, required Uint8List bytes}) {
    if (!fileName.toLowerCase().endsWith('.pdf')) {
      throw const FormatException('Please select a PDF file.');
    }
    if (bytes.isEmpty) {
      throw const FormatException('The selected PDF is empty.');
    }
    if (bytes.length > maxFileSizeBytes) {
      throw const FormatException('The PDF must be 5 MB or smaller.');
    }
    if (bytes.length < 5 ||
        bytes[0] != 0x25 ||
        bytes[1] != 0x50 ||
        bytes[2] != 0x44 ||
        bytes[3] != 0x46 ||
        bytes[4] != 0x2D) {
      throw const FormatException('The selected file is not a valid PDF.');
    }

    PdfDocument? document;
    try {
      document = PdfDocument(inputBytes: bytes);
      final text = PdfTextExtractor(document).extractText().trim();
      if (text.isEmpty) {
        throw const FormatException(
          'No readable text was found. Please upload a text-based PDF.',
        );
      }
      return text;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException(
        'This PDF could not be read. It may be damaged or password-protected.',
      );
    } finally {
      document?.dispose();
    }
  }
}

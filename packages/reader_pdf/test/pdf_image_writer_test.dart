import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reader_pdf/reader_pdf.dart';

// A 4×3 JPEG generated only as an image-page fixture for this test.
const String _jpegBase64 =
    '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYa'
    'HSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgo'
    'KCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAADAAQDASIAAhEBAxEB/8QA'
    'HwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIh'
    'MUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW'
    'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXG'
    'x8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQF'
    'BgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAV'
    'YnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOE'
    'hYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq'
    '8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD0D4j+ItT8M6vZadoM8dlYpZpsgjgj2phmUAArwAFAwOOKKKK+'
    'dxFaoqskpP7z7TAYWjPDwlKCbt2R/9k=';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('writes sequential JPEG pages as a geometry-readable PDF', () async {
    final directory = await Directory.systemTemp.createTemp('pdf-image-test-');
    final imagePath = '${directory.path}/page.jpg';
    final outputPath = '${directory.path}/out.pdf';
    try {
      await File(imagePath).writeAsBytes(base64Decode(_jpegBase64));
      final pages = await writeJpegPagesPdf(
        imagePaths: <String>[imagePath, imagePath],
        outputPath: outputPath,
      );
      expect(pages, 2);

      final bytes = await File(outputPath).readAsBytes();
      expect(ascii.decode(bytes.take(8).toList()), '%PDF-1.4');
      expect(RegExp('/DCTDecode').allMatches(latin1.decode(bytes)).length, 2);
      expect(latin1.decode(bytes), contains('/MediaBox [0 0 595 446]'));

      final geometry = await readPdfPageGeometries(outputPath);
      expect(geometry, hasLength(2));
      for (final page in geometry) {
        expect(page.mediaBox.width, closeTo(595, 0.01));
        expect(page.mediaBox.height, closeTo(446, 0.01));
        expect(page.userUnit, 1);
      }
    } finally {
      await directory.delete(recursive: true);
    }
  });

  test('rejects an empty image list without creating an output PDF', () async {
    final directory = await Directory.systemTemp.createTemp('pdf-image-test-');
    final outputPath = '${directory.path}/out.pdf';
    try {
      await expectLater(
        writeJpegPagesPdf(imagePaths: const <String>[], outputPath: outputPath),
        throwsArgumentError,
      );
      expect(File(outputPath).existsSync(), isFalse);
    } finally {
      await directory.delete(recursive: true);
    }
  });

  test('removes a partial PDF when a page image is not a JPEG', () async {
    final directory = await Directory.systemTemp.createTemp('pdf-image-test-');
    final badImage = File('${directory.path}/bad.jpg');
    final outputPath = '${directory.path}/out.pdf';
    try {
      await badImage.writeAsString('not a jpeg');
      await expectLater(
        writeJpegPagesPdf(
          imagePaths: <String>[badImage.path],
          outputPath: outputPath,
        ),
        throwsFormatException,
      );
      expect(File(outputPath).existsSync(), isFalse);
    } finally {
      await directory.delete(recursive: true);
    }
  });
}

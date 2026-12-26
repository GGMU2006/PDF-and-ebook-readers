import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Writes a fixed-layout PDF whose pages are single JPEG images.
///
/// Each JPEG is read and written one at a time. Unlike building an in-memory
/// PdfDocument, this keeps long EPUB → PDF exports from holding every page
/// bitmap/data in RAM at once. Returns the number of pages written.
///
/// The generated PDF deliberately has no text layer. It is intended as a
/// stable bitmap backing for the existing PDF handwriting pipeline.
Future<int> writeJpegPagesPdf({
  required List<String> imagePaths,
  required String outputPath,
  int pageWidthPt = 595,
}) async {
  if (imagePaths.isEmpty) {
    throw ArgumentError.value(imagePaths, 'imagePaths', 'must not be empty');
  }
  if (pageWidthPt <= 0) {
    throw ArgumentError.value(pageWidthPt, 'pageWidthPt', 'must be positive');
  }

  final output = File(outputPath);
  await output.parent.create(recursive: true);
  final sink = await output.open(mode: FileMode.write);
  var closed = false;
  var offset = 0;

  Future<void> writeAscii(String text) async {
    final bytes = ascii.encode(text);
    await sink.writeFrom(bytes);
    offset += bytes.length;
  }

  try {
    final pageCount = imagePaths.length;
    final objectCount = 2 + pageCount * 3;
    final offsets = List<int>.filled(objectCount + 1, 0);

    await writeAscii('%PDF-1.4\n');

    offsets[1] = offset;
    await writeAscii('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

    final kids = List<String>.generate(
      pageCount,
      (index) => '${3 + index * 3} 0 R',
      growable: false,
    ).join(' ');
    offsets[2] = offset;
    await writeAscii(
      '2 0 obj\n<< /Type /Pages /Count $pageCount /Kids [$kids] >>\n'
      'endobj\n',
    );

    for (var index = 0; index < pageCount; index++) {
      final jpeg = await File(imagePaths[index]).readAsBytes();
      final size = _readJpegSize(jpeg);
      final pageId = 3 + index * 3;
      final contentId = pageId + 1;
      final imageId = pageId + 2;
      final pageHeight = math.max(
        1,
        (pageWidthPt * size.height / size.width).round(),
      );
      final content = 'q $pageWidthPt 0 0 $pageHeight 0 0 cm /Im0 Do Q\n';
      final contentLength = ascii.encode(content).length;

      offsets[pageId] = offset;
      await writeAscii(
        '$pageId 0 obj\n'
        '<< /Type /Page /Parent 2 0 R '
        '/MediaBox [0 0 $pageWidthPt $pageHeight] '
        '/Resources << /XObject << /Im0 $imageId 0 R >> >> '
        '/Contents $contentId 0 R >>\n'
        'endobj\n',
      );

      offsets[contentId] = offset;
      await writeAscii(
        '$contentId 0 obj\n<< /Length $contentLength >>\nstream\n',
      );
      await writeAscii(content);
      await writeAscii('endstream\nendobj\n');

      offsets[imageId] = offset;
      await writeAscii(
        '$imageId 0 obj\n'
        '<< /Type /XObject /Subtype /Image '
        '/Width ${size.width} /Height ${size.height} '
        '/ColorSpace /DeviceRGB /BitsPerComponent 8 '
        '/Filter /DCTDecode /Interpolate true '
        '/Length ${jpeg.length} >>\nstream\n',
      );
      await sink.writeFrom(jpeg);
      offset += jpeg.length;
      await writeAscii('\nendstream\nendobj\n');
    }

    final xrefOffset = offset;
    final xref = StringBuffer('xref\n0 ${objectCount + 1}\n')
      ..write('0000000000 65535 f \n');
    for (var id = 1; id <= objectCount; id++) {
      xref.write('${offsets[id].toString().padLeft(10, '0')} 00000 n \n');
    }
    xref.write(
      'trailer\n<< /Size ${objectCount + 1} /Root 1 0 R >>\n'
      'startxref\n$xrefOffset\n%%EOF\n',
    );
    await writeAscii(xref.toString());
    await sink.close();
    closed = true;
    return pageCount;
  } catch (_) {
    if (!closed) {
      try {
        await sink.close();
      } catch (_) {}
    }
    try {
      await output.delete();
    } catch (_) {}
    rethrow;
  }
}

/// Reads width/height from a JPEG's first SOF marker without decoding pixels.
({int width, int height}) _readJpegSize(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) {
    throw const FormatException('Not a JPEG image');
  }
  var offset = 2;
  while (offset + 4 <= bytes.length) {
    if (bytes[offset] != 0xFF) {
      offset++;
      continue;
    }
    while (offset < bytes.length && bytes[offset] == 0xFF) {
      offset++;
    }
    if (offset >= bytes.length) break;
    final marker = bytes[offset++];
    // Stand-alone markers carry no length.
    if (marker == 0xD8 ||
        marker == 0xD9 ||
        (marker >= 0xD0 && marker <= 0xD7) ||
        marker == 0x01) {
      continue;
    }
    if (offset + 2 > bytes.length) break;
    final segmentLength = (bytes[offset] << 8) | bytes[offset + 1];
    if (segmentLength < 2 || offset + segmentLength > bytes.length) {
      throw const FormatException('Truncated JPEG segment');
    }
    final isSof =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isSof) {
      if (segmentLength < 7) {
        throw const FormatException('Invalid JPEG SOF segment');
      }
      final height = (bytes[offset + 3] << 8) | bytes[offset + 4];
      final width = (bytes[offset + 5] << 8) | bytes[offset + 6];
      if (width <= 0 || height <= 0) {
        throw const FormatException('Invalid JPEG dimensions');
      }
      return (width: width, height: height);
    }
    offset += segmentLength;
  }
  throw const FormatException('JPEG has no SOF marker');
}

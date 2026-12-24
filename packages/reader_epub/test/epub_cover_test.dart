import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reader_epub/reader_epub.dart';

final Uint8List _pngCover = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

const String _containerXml =
    '<container xmlns="urn:oasis:names:tc:opendocument:xmlns:container" '
    'version="1.0"><rootfiles>'
    '<rootfile full-path="OEBPS/content.opf" '
    'media-type="application/oebps-package+xml"/>'
    '</rootfiles></container>';

List<int> _epub({
  required String version,
  required String manifest,
  required String spine,
  String metadata = '',
  String guide = '',
  Map<String, List<int>> files = const <String, List<int>>{},
}) {
  final archive = Archive();
  void add(String name, List<int> bytes) {
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  add('mimetype', utf8.encode('application/epub+zip'));
  add('META-INF/container.xml', utf8.encode(_containerXml));
  final opf = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8"?>')
    ..write('<package xmlns="http://www.idpf.org/2007/opf" version="$version">')
    ..write(
      '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
      '<dc:title>Cover test</dc:title>$metadata</metadata>',
    )
    ..write('<manifest>$manifest</manifest>')
    ..write('<spine>$spine</spine>')
    ..write(guide)
    ..write('</package>');
  add('OEBPS/content.opf', utf8.encode(opf.toString()));
  for (final entry in files.entries) {
    add(entry.key, entry.value);
  }
  return ZipEncoder().encode(archive);
}

void main() {
  test('finds the EPUB 3 cover-image property and decodes its href', () {
    final bytes = _epub(
      version: '3.0',
      manifest:
          '<item id="cover" href="../Images/Cover%20Art.png" '
          'media-type="image/png" properties="cover-image"/>'
          '<item id="chapter" href="text/chapter.xhtml" '
          'media-type="application/xhtml+xml"/>',
      spine: '<itemref idref="chapter"/>',
      files: <String, List<int>>{'Images/Cover Art.png': _pngCover},
    );

    final cover = extractEpubCoverBytes(bytes);

    expect(cover, isNotNull);
    expect(cover!.bytes, _pngCover);
    expect(cover.mediaType, 'image/png');
    expect(cover.sourcePath, 'Images/Cover Art.png');
  });

  test('finds the EPUB 2 meta name=cover manifest item', () {
    final bytes = _epub(
      version: '2.0',
      metadata: '<meta name="cover" content="cover-img"/>',
      manifest:
          '<item id="cover-img" href="images/cover.jpg" '
          'media-type="image/jpeg"/>'
          '<item id="chapter" href="chapter.xhtml" '
          'media-type="application/xhtml+xml"/>',
      spine: '<itemref idref="chapter"/>',
      files: <String, List<int>>{
        'OEBPS/images/cover.jpg': <int>[0xFF, 0xD8, 0xFF, 0x00, 0x01],
      },
    );

    final cover = extractEpubCoverBytes(bytes);

    expect(cover, isNotNull);
    expect(cover!.sourcePath, 'OEBPS/images/cover.jpg');
    expect(cover.mediaType, 'image/jpeg');
  });

  test('follows the guide cover page to its first image', () {
    final bytes = _epub(
      version: '2.0',
      manifest:
          '<item id="cover-page" href="text/cover.xhtml" '
          'media-type="application/xhtml+xml"/>'
          '<item id="chapter" href="text/chapter.xhtml" '
          'media-type="application/xhtml+xml"/>',
      spine: '<itemref idref="chapter"/>',
      guide:
          '<guide><reference type="cover" '
          'href="text/cover.xhtml#top"/></guide>',
      files: <String, List<int>>{
        'OEBPS/text/cover.xhtml': utf8.encode(
          '<html><body><div><img src="../images/front.png" alt=""/></div>'
          '</body></html>',
        ),
        'OEBPS/images/front.png': _pngCover,
      },
    );

    final cover = extractEpubCoverBytes(bytes);

    expect(cover, isNotNull);
    expect(cover!.sourcePath, 'OEBPS/images/front.png');
  });

  test(
    'falls back to the first spine document image with a broken manifest',
    () {
      final bytes = _epub(
        version: '3.0',
        manifest:
            '<item id="title-page" href="text/titlepage.xhtml" '
            'media-type="application/xhtml+xml"/>'
            '<item id="chapter" href="text/chapter.xhtml" '
            'media-type="application/xhtml+xml"/>',
        spine: '<itemref idref="title-page"/><itemref idref="chapter"/>',
        files: <String, List<int>>{
          'OEBPS/text/titlepage.xhtml': utf8.encode(
            '<html><body><svg><image xlink:href="../Images/front.png" '
            'width="600" height="800"/></svg></body></html>',
          ),
          'OEBPS/Images/front.png': _pngCover,
        },
      );

      final cover = extractEpubCoverBytes(bytes);

      expect(cover, isNotNull);
      expect(cover!.sourcePath, 'OEBPS/Images/front.png');
    },
  );

  test('returns null when the book has no usable raster cover', () {
    final bytes = _epub(
      version: '3.0',
      manifest:
          '<item id="chapter" href="chapter.xhtml" '
          'media-type="application/xhtml+xml"/>',
      spine: '<itemref idref="chapter"/>',
      files: <String, List<int>>{
        'OEBPS/chapter.xhtml': utf8.encode('<html><body>text</body></html>'),
      },
    );

    expect(extractEpubCoverBytes(bytes), isNull);
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:domain/domain.dart';
import 'package:xml/xml.dart';

/// Metadata/validation result for an EPUB package.
final class EpubBookInfo {
  const EpubBookInfo({
    required this.title,
    required this.author,
    required this.language,
    required this.spineCount,
    required this.isFixedLayout,
  });

  final String title;
  final String? author;
  final String? language;
  final int spineCount;
  final bool isFixedLayout;
}

const String _dcNamespace = 'http://purl.org/dc/elements/1.1/';

/// Validates a local EPUB package and extracts the minimal metadata needed to
/// add it to the library. Supports unencrypted EPUB 2/3; DRM/encrypted files
/// are rejected with a user-facing error.
Future<EpubBookInfo> inspectEpubFile(String path) async {
  final file = File(path);
  if (!await file.exists()) {
    throw const AppFailure(FailureCode.fileMissing, '要导入的 EPUB 不存在');
  }
  return inspectEpubBytes(await file.readAsBytes());
}

EpubBookInfo inspectEpubBytes(List<int> bytes) {
  try {
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final entries = <String, ArchiveFile>{
      for (final entry in archive)
        if (entry.isFile) entry.name.replaceAll('\\', '/'): entry,
    };
    final mimetype = entries['mimetype'];
    if (mimetype == null) {
      throw const FormatException('missing mimetype');
    }
    final mimetypeText = utf8
        .decode(mimetype.readBytes() ?? const <int>[])
        .trim();
    if (mimetypeText != 'application/epub+zip') {
      throw const FormatException('mimetype must be application/epub+zip');
    }
    if (entries.keys.any(
      (name) =>
          name == 'META-INF/encryption.xml' || name == 'META-INF/rights.xml',
    )) {
      throw const AppFailure(FailureCode.invalidArgument, '暂不支持加密或 DRM EPUB');
    }
    final containerFile = entries['META-INF/container.xml'];
    if (containerFile == null) {
      throw const FormatException('missing META-INF/container.xml');
    }
    final container = XmlDocument.parse(
      utf8.decode(containerFile.readBytes() ?? const <int>[]),
    );
    final rootfile = container.descendants
        .whereType<XmlElement>()
        .where((e) => e.name.local == 'rootfile')
        .map((e) => e.getAttribute('full-path'))
        .whereType<String>()
        .firstOrNull;
    if (rootfile == null || rootfile.isEmpty) {
      throw const FormatException('container has no rootfile');
    }
    final normalizedRoot = rootfile
        .replaceAll('\\', '/')
        .replaceFirst(RegExp(r'^/+'), '');
    final opfFile = entries[normalizedRoot];
    if (opfFile == null) {
      throw const FormatException('OPF rootfile not found');
    }
    final opfBytes = opfFile.readBytes() ?? const <int>[];
    if (opfBytes.isEmpty) {
      throw const FormatException('OPF is empty');
    }
    final opf = XmlDocument.parse(utf8.decode(opfBytes));
    final elements = opf.descendants.whereType<XmlElement>().toList();
    final titleElement = elements
        .where(
          (e) => e.name.local == 'title' && e.name.namespaceUri == _dcNamespace,
        )
        .firstOrNull;
    final creatorElement = elements
        .where(
          (e) =>
              e.name.local == 'creator' && e.name.namespaceUri == _dcNamespace,
        )
        .firstOrNull;
    final languageElement = elements
        .where(
          (e) =>
              e.name.local == 'language' && e.name.namespaceUri == _dcNamespace,
        )
        .firstOrNull;
    final spine = elements.where((e) => e.name.local == 'spine').firstOrNull;
    final spineCount = spine == null
        ? 0
        : spine.childElements.where((e) => e.name.local == 'itemref').length;
    if (spineCount <= 0) {
      throw const FormatException('spine is empty');
    }
    final isFixedLayout = elements.any((e) {
      if (e.name.local != 'meta') return false;
      final property = e.getAttribute('property');
      if (property != 'rendition:layout') return false;
      return e.innerText.trim() == 'pre-paginated';
    });
    String? textOf(XmlElement? element) {
      final text = element?.innerText.trim();
      return text == null || text.isEmpty ? null : text;
    }

    return EpubBookInfo(
      title: textOf(titleElement) ?? '未命名 EPUB',
      author: textOf(creatorElement),
      language: textOf(languageElement),
      spineCount: spineCount,
      isFixedLayout: isFixedLayout,
    );
  } on AppFailure {
    rethrow;
  } catch (error) {
    throw AppFailure(
      FailureCode.invalidArgument,
      '不是有效的无加密 EPUB 文件',
      cause: error,
    );
  }
}

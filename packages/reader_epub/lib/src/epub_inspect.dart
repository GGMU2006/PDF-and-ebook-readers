import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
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

String _cleanFallbackTitle(String value) {
  var title = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  title = title
      .replaceAll(
        RegExp(r'\s*[\(（]\s*copy\s*[\)）]\s*$', caseSensitive: false),
        '',
      )
      .trim();
  title = title
      .replaceAll(RegExp(r'\s*_(?:流式|正式|精校|出版|副本)(?:版)?\s*$'), '')
      .trim();
  return title.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _cleanFilenameTitle(String value) {
  var title = _cleanFallbackTitle(value);
  title = title
      .replaceAll(
        RegExp(
          r'\s*[\(（][^()（）]*(?:z-lib|z-library|1lib)[^()（）]*[\)）]',
          caseSensitive: false,
        ),
        '',
      )
      .trim();
  return _cleanFallbackTitle(title);
}

String? _findNcxDocTitle(
  Map<String, ArchiveFile> entries,
  List<XmlElement> elements,
  String opfPath,
) {
  final spine = elements.where((e) => e.name.local == 'spine').firstOrNull;
  final items = elements.where((e) => e.name.local == 'item').toList();
  final tocId = spine?.getAttribute('toc');
  String? href;
  if (tocId != null) {
    for (final item in items) {
      if (item.getAttribute('id') == tocId) {
        href = item.getAttribute('href');
        break;
      }
    }
  }
  href ??= items
      .where(
        (e) =>
            e.getAttribute('media-type') == 'application/x-dtbncx+xml' ||
            (e.getAttribute('href') ?? '').toLowerCase().endsWith('.ncx'),
      )
      .map((e) => e.getAttribute('href'))
      .whereType<String>()
      .firstOrNull;
  if (href == null) return null;
  final base = p.posix.dirname(opfPath);
  final path = p.posix.normalize(base == '.' ? href : '$base/$href');
  final file = entries[path] ?? entries[p.posix.basename(path)];
  if (file == null) return null;
  try {
    final ncx = XmlDocument.parse(
      utf8.decode(file.readBytes() ?? const <int>[]),
    );
    final docTitle = ncx.descendants
        .whereType<XmlElement>()
        .where((e) => e.name.local == 'docTitle')
        .firstOrNull;
    final text = _cleanFallbackTitle(docTitle?.innerText ?? '');
    return text.isEmpty ? null : text;
  } catch (_) {
    return null;
  }
}

/// Validates a local EPUB package and extracts the minimal metadata needed to
/// add it to the library. Supports unencrypted EPUB 2/3; DRM/encrypted files
/// are rejected with a user-facing error.
///
/// [fallbackTitle] is used when the OPF has no `dc:title`; it defaults to the
/// file name. A usable NCX `<docTitle>` takes precedence over the file name.
Future<EpubBookInfo> inspectEpubFile(
  String path, {
  String? fallbackTitle,
}) async {
  final file = File(path);
  if (!await file.exists()) {
    throw const AppFailure(FailureCode.fileMissing, '要导入的 EPUB 不存在');
  }
  return inspectEpubBytes(
    await file.readAsBytes(),
    fallbackTitle: fallbackTitle ?? p.basenameWithoutExtension(path),
  );
}

EpubBookInfo inspectEpubBytes(List<int> bytes, {String? fallbackTitle}) {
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

    final opfTitle = textOf(titleElement);
    final title =
        opfTitle ??
        _findNcxDocTitle(entries, elements, normalizedRoot) ??
        _cleanFilenameTitle(fallbackTitle ?? '');
    return EpubBookInfo(
      title: title.isEmpty ? '未命名 EPUB' : title,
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

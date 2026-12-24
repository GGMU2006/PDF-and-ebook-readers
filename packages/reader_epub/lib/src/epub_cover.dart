import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// A raster cover image found inside an EPUB package.
final class EpubCoverImage {
  const EpubCoverImage({
    required this.bytes,
    required this.mediaType,
    required this.sourcePath,
  });

  final Uint8List bytes;
  final String mediaType;

  /// Normalized path of the image inside the EPUB archive.
  final String sourcePath;
}

const Set<String> _rasterExtensions = <String>{
  '.jpg',
  '.jpeg',
  '.png',
  '.webp',
  '.gif',
  '.bmp',
};

/// Reads the cover image for [path] without modifying the EPUB.
///
/// Returns null when the file is missing, the cover is not a raster image, or
/// the package cannot be read. Cover lookup is best-effort and never throws.
Future<EpubCoverImage?> extractEpubCoverFile(String path) async {
  try {
    final file = File(path);
    if (!await file.exists()) return null;
    return extractEpubCoverBytes(await file.readAsBytes());
  } catch (_) {
    return null;
  }
}

/// Finds the best raster cover image in an unencrypted EPUB 2 or EPUB 3 book.
///
/// The lookup follows the standard signals in priority order: EPUB 3
/// `properties="cover-image"`, EPUB 2 `<meta name="cover">`, the guide's cover
/// reference, cover-named manifest items, then the first spine document's
/// first image. The last two fallbacks also cover real-world books whose
/// converted OPF is missing image manifest entries.
EpubCoverImage? extractEpubCoverBytes(List<int> bytes) {
  try {
    final archive = ZipDecoder().decodeBytes(bytes);
    final entries = <String, ArchiveFile>{};
    for (final entry in archive) {
      if (!entry.isFile) continue;
      final name = _normalizePath(entry.name);
      if (name.isEmpty) continue;
      entries[name] = entry;
    }

    final opfPath = _findOpfPath(entries);
    if (opfPath == null) return null;
    final opfFile = entries[opfPath];
    if (opfFile == null) return null;
    final opfBytes = opfFile.readBytes();
    if (opfBytes == null || opfBytes.isEmpty) return null;
    final opf = XmlDocument.parse(utf8.decode(opfBytes, allowMalformed: true));
    final elements = opf.descendants.whereType<XmlElement>().toList();
    final manifest = elements
        .where((element) => element.name.local == 'manifest')
        .firstOrNull;
    if (manifest == null) return null;

    final items = <_ManifestItem>[];
    for (final item in manifest.childElements) {
      if (item.name.local != 'item') continue;
      final href = item.getAttribute('href');
      if (href == null || href.trim().isEmpty) continue;
      items.add(
        _ManifestItem(
          id: item.getAttribute('id') ?? '',
          href: href,
          mediaType: item.getAttribute('media-type') ?? '',
          properties: item.getAttribute('properties') ?? '',
        ),
      );
    }
    final byId = <String, _ManifestItem>{
      for (final item in items)
        if (item.id.isNotEmpty) item.id: item,
    };

    // EPUB 3's explicit cover-image property.
    for (final item in items) {
      if (!item.properties.split(RegExp(r'\s+')).contains('cover-image')) {
        continue;
      }
      final cover = _fromManifestItem(entries, opfPath, item);
      if (cover != null) return cover;
    }

    // EPUB 2 metadata points at a manifest item id.
    String? coverMetaValue;
    for (final element in elements) {
      if (element.name.local != 'meta') continue;
      if ((element.getAttribute('name') ?? '').toLowerCase() != 'cover') {
        continue;
      }
      final content = element.getAttribute('content')?.trim();
      if (content != null && content.isNotEmpty) {
        coverMetaValue = content;
        break;
      }
    }
    if (coverMetaValue != null) {
      final item = byId[coverMetaValue];
      if (item != null) {
        final cover = _fromManifestItem(entries, opfPath, item);
        if (cover != null) return cover;
      }
      // Some producers put the href rather than the id in content.
      final cover = _fromHref(entries, opfPath, coverMetaValue);
      if (cover != null) return cover;
    }

    // EPUB 2 guide reference; it commonly points at a small cover XHTML page.
    for (final element in elements) {
      if (element.name.local != 'reference') continue;
      if ((element.getAttribute('type') ?? '').toLowerCase() != 'cover') {
        continue;
      }
      final href = element.getAttribute('href');
      if (href == null) continue;
      final cover = _fromHref(entries, opfPath, href);
      if (cover != null) return cover;
    }

    // Some converted books only leave a descriptive id/href behind.
    for (final item in items) {
      final key = '${item.id} ${item.href}'.toLowerCase();
      if (!key.contains('cover') && !key.contains('封面')) continue;
      final cover = _fromManifestItem(entries, opfPath, item);
      if (cover != null) return cover;
    }

    // First spine document: its first image is a reliable fallback for books
    // with a cover page and a broken/omitted manifest image list.
    final spine = elements
        .where((element) => element.name.local == 'spine')
        .firstOrNull;
    if (spine != null) {
      for (final itemRef in spine.childElements) {
        if (itemRef.name.local != 'itemref') continue;
        final idRef = itemRef.getAttribute('idref');
        if (idRef == null) continue;
        final item = byId[idRef];
        if (item == null) continue;
        final cover = _fromManifestItem(entries, opfPath, item);
        if (cover != null) return cover;
      }
    }

    // A cover image without usable metadata is still better than a letter
    // placeholder; pick the first declared raster image.
    for (final item in items) {
      if (!_isRasterHref(item.href)) continue;
      final cover = _fromManifestItem(entries, opfPath, item);
      if (cover != null) return cover;
    }

    // Last resort: a file literally named cover/封面 inside the archive.
    final coverName = RegExp(
      r'(^|/)(cover|封面)[^/]*\.(png|jpe?g|webp|gif|bmp)$',
      caseSensitive: false,
    );
    for (final path in entries.keys) {
      if (!coverName.hasMatch(path)) continue;
      final cover = _fromManifestItem(
        entries,
        opfPath,
        _ManifestItem(id: '', href: path, mediaType: '', properties: ''),
      );
      if (cover != null) return cover;
    }

    return null;
  } catch (_) {
    return null;
  }
}

final class _ManifestItem {
  const _ManifestItem({
    required this.id,
    required this.href,
    required this.mediaType,
    required this.properties,
  });

  final String id;
  final String href;
  final String mediaType;
  final String properties;
}

String _normalizePath(String value) {
  var path = value.replaceAll('\\', '/');
  while (path.startsWith('/')) {
    path = path.substring(1);
  }
  return p.posix.normalize(path);
}

String? _findOpfPath(Map<String, ArchiveFile> entries) {
  final containerFile = entries['META-INF/container.xml'];
  if (containerFile != null) {
    try {
      final containerBytes = containerFile.readBytes();
      if (containerBytes != null && containerBytes.isNotEmpty) {
        final container = XmlDocument.parse(
          utf8.decode(containerBytes, allowMalformed: true),
        );
        final rootFile = container.descendants
            .whereType<XmlElement>()
            .where((element) => element.name.local == 'rootfile')
            .map((element) => element.getAttribute('full-path'))
            .whereType<String>()
            .firstOrNull;
        if (rootFile != null && rootFile.trim().isNotEmpty) {
          return _normalizePath(rootFile);
        }
      }
    } catch (_) {
      // Fall through to the package scan below.
    }
  }
  for (final path in entries.keys) {
    if (path.toLowerCase().endsWith('.opf')) return path;
  }
  return null;
}

String _baseName(String path) => path.split('/').last;

String _extensionOf(String path) {
  final name = _baseName(path).toLowerCase();
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot);
}

bool _isRasterHref(String href) {
  return _rasterExtensions.contains(_extensionOf(href));
}

String _mediaTypeFor(String path) {
  return switch (_extensionOf(path)) {
    '.png' => 'image/png',
    '.gif' => 'image/gif',
    '.webp' => 'image/webp',
    '.bmp' => 'image/bmp',
    _ => 'image/jpeg',
  };
}

EpubCoverImage? _fromManifestItem(
  Map<String, ArchiveFile> entries,
  String opfPath,
  _ManifestItem item,
) {
  final path = _resolveHref(opfPath, item.href);
  if (path == null) return null;
  return _fromHref(
    entries,
    opfPath,
    item.href,
    mediaType: item.mediaType,
    resolvedPath: path,
  );
}

EpubCoverImage? _fromHref(
  Map<String, ArchiveFile> entries,
  String baseFile,
  String href, {
  String mediaType = '',
  String? resolvedPath,
}) {
  final path = resolvedPath ?? _resolveHref(baseFile, href);
  if (path == null) return null;
  final lowerType = mediaType.toLowerCase();
  if (lowerType.contains('svg')) {
    return _imageFromDocument(entries, path, depth: 1);
  }
  if (_isRasterHref(path)) {
    final file = entries[path];
    if (file == null) return null;
    final bytes = file.readBytes();
    if (bytes == null || bytes.isEmpty) return null;
    if (!_looksLikeRaster(bytes)) return null;
    return EpubCoverImage(
      bytes: Uint8List.fromList(bytes),
      mediaType: lowerType.startsWith('image/')
          ? lowerType
          : _mediaTypeFor(path),
      sourcePath: path,
    );
  }
  final lower = path.toLowerCase();
  if (lower.endsWith('.xhtml') ||
      lower.endsWith('.html') ||
      lower.endsWith('.htm') ||
      lower.endsWith('.svg')) {
    return _imageFromDocument(entries, path, depth: 1);
  }
  return null;
}

/// Finds the first raster image referenced by an XHTML/HTML/SVG cover page.
EpubCoverImage? _imageFromDocument(
  Map<String, ArchiveFile> entries,
  String documentPath, {
  required int depth,
}) {
  if (depth > 2) return null;
  final file = entries[documentPath];
  if (file == null) return null;
  final bytes = file.readBytes();
  if (bytes == null || bytes.isEmpty) return null;
  final text = utf8.decode(bytes, allowMalformed: true);
  final tags = RegExp(
    r'<(?:img|image)\b[^>]*>',
    caseSensitive: false,
    dotAll: true,
  ).allMatches(text);
  final attribute = RegExp(
    r'''(?:^|\s)(?:src|xlink:href|href)\s*=\s*(?:"([^"]+)"|'([^']+)')''',
    caseSensitive: false,
  );
  for (final tag in tags) {
    final match = attribute.firstMatch(tag.group(0)!);
    if (match == null) continue;
    final ref = (match.group(1) ?? match.group(2))?.trim();
    if (ref == null || ref.isEmpty) continue;
    final child = _resolveHref(documentPath, ref);
    if (child == null) continue;
    if (_isRasterHref(child)) {
      final cover = _fromHref(entries, documentPath, ref, resolvedPath: child);
      if (cover != null) return cover;
    } else if (child.toLowerCase().endsWith('.svg')) {
      final cover = _imageFromDocument(entries, child, depth: depth + 1);
      if (cover != null) return cover;
    }
  }
  return null;
}

String? _resolveHref(String baseFile, String href) {
  var value = href.trim();
  if (value.isEmpty ||
      value.startsWith('#') ||
      value.startsWith('data:') ||
      value.startsWith('http:') ||
      value.startsWith('https:') ||
      value.startsWith('file:')) {
    return null;
  }
  final hash = value.indexOf('#');
  if (hash >= 0) value = value.substring(0, hash);
  final query = value.indexOf('?');
  if (query >= 0) value = value.substring(0, query);
  try {
    value = Uri.decodeFull(value);
  } catch (_) {
    // Keep the raw value when a producer wrote a malformed escape.
  }
  value = value.replaceAll('\\', '/');
  if (value.isEmpty) return null;
  final String combined;
  if (value.startsWith('/')) {
    combined = value.substring(1);
  } else {
    final directory = p.posix.dirname(baseFile);
    combined = directory == '.' ? value : '$directory/$value';
  }
  final normalized = _normalizePath(combined);
  if (normalized == '..' || normalized.startsWith('../')) return null;
  return normalized;
}

bool _looksLikeRaster(Uint8List bytes) {
  if (bytes.length < 2) return false;
  // JPEG
  if (bytes[0] == 0xFF && bytes[1] == 0xD8) return true;
  // PNG
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return true;
  }
  // GIF
  if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) return true;
  // WebP (RIFF....WEBP)
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return true;
  }
  // BMP
  if (bytes[0] == 0x42 && bytes[1] == 0x4D) return true;
  return false;
}

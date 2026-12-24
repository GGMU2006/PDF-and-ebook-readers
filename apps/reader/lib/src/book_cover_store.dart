import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:reader_epub/reader_epub.dart';
import 'package:reader_pdf/reader_pdf.dart';
import 'package:storage/storage.dart';

/// Lazily extracts and caches real covers for library files.
///
/// The cache lives beside the immutable library files
/// (`library/.cover-cache/<sha256>.cover`) and is keyed by content hash, so
/// no database schema or persisted note format changes are needed. Covers are
/// best-effort: a missing/corrupt image simply returns null and the library
/// falls back to the typographic placeholder.
final class BookCoverStore {
  final Map<String, Future<File?>> _inflight = <String, Future<File?>>{};

  File _cacheFileFor(LibraryEntry entry) {
    final safeSha = RegExp(r'^[0-9a-fA-F]{16,}$').hasMatch(entry.sha256)
        ? entry.sha256
        : entry.versionId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File(
      p.join(p.dirname(entry.filePath), '.cover-cache', '$safeSha.cover'),
    );
  }

  /// Returns the cached cover, generating it from the original file if
  /// possible. Never throws for a missing or unreadable document.
  Future<File?> coverFor(LibraryEntry entry) {
    final cacheFile = _cacheFileFor(entry);
    if (cacheFile.existsSync() && cacheFile.lengthSync() > 0) {
      return Future<File?>.value(cacheFile);
    }
    final running = _inflight[entry.versionId];
    if (running != null) return running;
    final future = _generate(entry, cacheFile).whenComplete(() {
      _inflight.remove(entry.versionId);
    });
    _inflight[entry.versionId] = future;
    return future;
  }

  Future<File?> _generate(LibraryEntry entry, File cacheFile) async {
    try {
      final source = File(entry.filePath);
      if (!await source.exists()) return null;
      final bytes = entry.isEpub
          ? await _extractEpubCover(entry)
          : await _renderPdfCover(entry);
      if (bytes == null || bytes.isEmpty) return null;
      await cacheFile.parent.create(recursive: true);
      final temp = File('${cacheFile.path}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(cacheFile.path);
      return cacheFile;
    } catch (_) {
      // Covers are optional decoration; never break the library for them.
      return null;
    }
  }

  Future<Uint8List?> _extractEpubCover(LibraryEntry entry) async {
    final cover = await extractEpubCoverFile(entry.filePath);
    return cover?.bytes;
  }

  Future<Uint8List?> _renderPdfCover(LibraryEntry entry) async {
    if (entry.pageCount <= 0) return null;
    PdfrxDocumentHandle? handle;
    PdfRenderedPage? rendered;
    try {
      handle = await PdfrxDocumentHandle.openFile(entry.filePath);
      if (handle.pageCount <= 0) return null;
      rendered = await handle.renderPage(0, pixelWidth: 256);
      final data = await rendered.image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (data == null) return null;
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      rendered?.dispose();
      await handle?.dispose();
    }
  }
}

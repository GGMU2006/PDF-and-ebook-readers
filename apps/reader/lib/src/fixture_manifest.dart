import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// Parsed metadata for one fixture page.
final class FixturePage {
  FixturePage({
    required this.pageIndex,
    required this.mediaBox,
    required this.cropBox,
    required this.rotation,
    required this.userUnit,
    required this.widthPt,
    required this.heightPt,
  }) {
    if (pageIndex < 0) {
      throw FormatException('fixture pageIndex must be >= 0');
    }
    if (widthPt <= 0 || heightPt <= 0) {
      throw FormatException('fixture page size must be positive');
    }
  }

  final int pageIndex;
  final PdfRect mediaBox;
  final PdfRect cropBox;
  final PageRotation rotation;
  final double userUnit;

  /// Expected display width in points after rotation and UserUnit scaling.
  final double widthPt;

  /// Expected display height in points after rotation and UserUnit scaling.
  final double heightPt;

  PageGeometry get geometry => PageGeometry(
    mediaBox: mediaBox,
    cropBox: cropBox,
    rotation: rotation,
    userUnit: userUnit,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'pageIndex': pageIndex,
    'mediaBox': mediaBox.toJson(),
    'cropBox': cropBox.toJson(),
    'rotation': rotation.degrees,
    'userUnit': userUnit,
    'widthPt': widthPt,
    'heightPt': heightPt,
  };
}

/// Describes the generated `g0-basic` fixture and its expected geometry.
final class FixtureManifest {
  FixtureManifest({
    required this.documentVersionId,
    required this.sha256,
    required this.sizeBytes,
    required List<FixturePage> pages,
    this.fixtureName = 'g0-basic',
    this.pdfName = 'g0-basic.pdf',
  }) : pages = List<FixturePage>.unmodifiable(pages) {
    validateEntityId(documentVersionId, field: 'documentVersionId');
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256)) {
      throw const FormatException('fixture sha256 must be 64 lowercase hex');
    }
    if (sizeBytes <= 0) {
      throw const FormatException('fixture sizeBytes must be positive');
    }
    if (this.pages.isEmpty) {
      throw const FormatException('fixture must contain at least one page');
    }
    for (var index = 0; index < this.pages.length; index++) {
      final page = this.pages[index];
      if (page.pageIndex != index) {
        throw FormatException(
          'fixture pages must be contiguous from 0 (expected $index, '
          'found ${page.pageIndex})',
        );
      }
      final size = page.geometry.displaySize;
      if ((size.width - page.widthPt).abs() > 0.01 ||
          (size.height - page.heightPt).abs() > 0.01) {
        throw FormatException(
          'fixture page $index widthPt/heightPt do not match its media/crop '
          'box, rotation and userUnit',
        );
      }
    }
  }

  static const String defaultAssetPath =
      'assets/fixtures/g0-basic.manifest.json';

  final String fixtureName;
  final String pdfName;
  final String documentVersionId;
  final String sha256;
  final int sizeBytes;
  final List<FixturePage> pages;

  FixturePage page(int index) {
    if (index < 0 || index >= pages.length) {
      throw RangeError.range(index, 0, pages.length - 1, 'pageIndex');
    }
    return pages[index];
  }

  static Future<FixtureManifest> load({
    AssetBundle? bundle,
    String assetPath = defaultAssetPath,
  }) async {
    try {
      final text = await (bundle ?? rootBundle).loadString(assetPath);
      return FixtureManifest.fromJson(jsonDecode(text));
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw AppFailure(
        FailureCode.fixtureManifest,
        '内置样本清单无效：$error',
        cause: error,
      );
    }
  }

  static FixtureManifest fromJson(Object? value) {
    final json = _map(value, 'fixture manifest');
    _rejectUnknown(json, const <String>{
      'fixture',
      'pdf',
      'documentVersionId',
      'sha256',
      'sizeBytes',
      'pages',
    });
    final pages = _list(
      json['pages'],
      'pages',
    ).map(_pageFromJson).toList(growable: false);
    return FixtureManifest(
      fixtureName: _string(json['fixture'], 'fixture'),
      pdfName: _string(json['pdf'], 'pdf'),
      documentVersionId: _string(
        json['documentVersionId'],
        'documentVersionId',
      ),
      sha256: _string(json['sha256'], 'sha256'),
      sizeBytes: _int(json['sizeBytes'], 'sizeBytes'),
      pages: pages,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'fixture': fixtureName,
    'pdf': pdfName,
    'documentVersionId': documentVersionId,
    'sha256': sha256,
    'sizeBytes': sizeBytes,
    'pages': <Map<String, Object?>>[for (final page in pages) page.toJson()],
  };

  static FixturePage _pageFromJson(Object? value) {
    final json = _map(value, 'fixture page');
    _rejectUnknown(json, const <String>{
      'pageIndex',
      'mediaBox',
      'cropBox',
      'rotation',
      'userUnit',
      'widthPt',
      'heightPt',
    });
    return FixturePage(
      pageIndex: _int(json['pageIndex'], 'pageIndex'),
      mediaBox: PdfRect.fromJson(json['mediaBox'], field: 'mediaBox'),
      cropBox: PdfRect.fromJson(json['cropBox'], field: 'cropBox'),
      rotation: PageRotation.fromDegrees(_int(json['rotation'], 'rotation')),
      userUnit: _double(json['userUnit'], 'userUnit'),
      widthPt: _double(json['widthPt'], 'widthPt'),
      heightPt: _double(json['heightPt'], 'heightPt'),
    );
  }
}

Map<String, Object?> _map(Object? value, String field) {
  if (value is! Map) throw FormatException('$field must be an object');
  final result = <String, Object?>{};
  for (final entry in value.entries) {
    if (entry.key is! String) {
      throw FormatException('$field contains a non-string key');
    }
    result[entry.key as String] = entry.value;
  }
  return result;
}

List<Object?> _list(Object? value, String field) {
  if (value is! List) throw FormatException('$field must be an array');
  return value.cast<Object?>();
}

String _string(Object? value, String field) {
  if (value is! String || value.isEmpty) {
    throw FormatException('$field must be a non-empty string');
  }
  return value;
}

int _int(Object? value, String field) {
  if (value is! int) throw FormatException('$field must be an integer');
  return value;
}

double _double(Object? value, String field) {
  if (value is! num || !value.isFinite) {
    throw FormatException('$field must be a finite number');
  }
  return value.toDouble();
}

void _rejectUnknown(Map<String, Object?> json, Set<String> allowed) {
  for (final key in json.keys) {
    if (!allowed.contains(key)) {
      throw FormatException('fixture manifest contains unknown field "$key"');
    }
  }
}

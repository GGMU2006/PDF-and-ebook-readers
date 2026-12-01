import 'entity_id.dart';
import 'geometry.dart';
import 'json_util.dart';

/// A stable source location inside one document version.
sealed class Anchor {
  const Anchor({
    required this.anchorId,
    required this.documentVersionId,
    required this.createdAtMs,
  });

  final String anchorId;
  final String documentVersionId;
  final int createdAtMs;

  String get kind;

  Map<String, Object?> toJson();

  static Anchor fromJson(Object? value) {
    final json = asJsonMap(value, field: 'anchor');
    return switch (json['kind']) {
      'pdf' => PdfAnchor.fromJson(json),
      'epub' => EpubAnchor.fromJson(json),
      _ => throw FormatException('anchor.kind must be "pdf" or "epub"'),
    };
  }
}

/// A PDF text/region anchor in PDF user space. One quad per text line.
final class PdfAnchor extends Anchor {
  PdfAnchor({
    required super.anchorId,
    required super.documentVersionId,
    required this.pageIndex,
    required this.quads,
    required super.createdAtMs,
    this.quote,
    this.contextBefore,
    this.contextAfter,
  }) {
    validateEntityId(anchorId, field: 'anchorId');
    validateEntityId(documentVersionId, field: 'documentVersionId');
    if (pageIndex < 0) {
      throw FormatException('pageIndex must be >= 0');
    }
    if (quads.isEmpty) {
      throw FormatException('quads must not be empty');
    }
    if (createdAtMs < 0) {
      throw FormatException('createdAtMs must be >= 0');
    }
  }

  static const Set<String> _allowedKeys = <String>{
    'anchorId',
    'documentVersionId',
    'kind',
    'pageIndex',
    'quads',
    'quote',
    'contextBefore',
    'contextAfter',
    'createdAtMs',
  };

  /// Zero-based page index.
  final int pageIndex;
  final List<PdfQuad> quads;
  final String? quote;
  final String? contextBefore;
  final String? contextAfter;

  @override
  String get kind => 'pdf';

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'anchorId': anchorId,
      'documentVersionId': documentVersionId,
      'kind': kind,
      'pageIndex': pageIndex,
      'quads': <List<Map<String, Object?>>>[
        for (final quad in quads) quad.toJson(),
      ],
      if (quote != null) 'quote': quote,
      if (contextBefore != null) 'contextBefore': contextBefore,
      if (contextAfter != null) 'contextAfter': contextAfter,
      'createdAtMs': createdAtMs,
    };
  }

  static PdfAnchor fromJson(Object? value) {
    final json = asJsonMap(value, field: 'pdfAnchor');
    rejectUnknownKeys(json, _allowedKeys, 'pdfAnchor');
    final quads = asJsonList(json['quads'], field: 'pdfAnchor.quads')
        .map((entry) => PdfQuad.fromJson(entry, field: 'pdfAnchor.quads[]'))
        .toList(growable: false);
    return PdfAnchor(
      anchorId: asJsonString(json['anchorId'], field: 'anchorId'),
      documentVersionId: asJsonString(
        json['documentVersionId'],
        field: 'documentVersionId',
      ),
      pageIndex: requireNonNegativeInt(json['pageIndex'], field: 'pageIndex'),
      quads: quads,
      createdAtMs: requireNonNegativeInt(
        json['createdAtMs'],
        field: 'createdAtMs',
      ),
      quote: _optionalString(json, 'quote'),
      contextBefore: _optionalString(json, 'contextBefore'),
      contextAfter: _optionalString(json, 'contextAfter'),
    );
  }
}

/// An EPUB anchor based on a CFI range plus text context.
final class EpubAnchor extends Anchor {
  EpubAnchor({
    required super.anchorId,
    required super.documentVersionId,
    required this.spineHref,
    required this.cfiRange,
    required this.exactQuote,
    required super.createdAtMs,
    this.prefix,
    this.suffix,
  }) {
    validateEntityId(anchorId, field: 'anchorId');
    validateEntityId(documentVersionId, field: 'documentVersionId');
    if (spineHref.isEmpty) {
      throw FormatException('spineHref must not be empty');
    }
    if (cfiRange.isEmpty) {
      throw FormatException('cfiRange must not be empty');
    }
    if (exactQuote.isEmpty) {
      throw FormatException('exactQuote must not be empty');
    }
    if (createdAtMs < 0) {
      throw FormatException('createdAtMs must be >= 0');
    }
  }

  static const Set<String> _allowedKeys = <String>{
    'anchorId',
    'documentVersionId',
    'kind',
    'spineHref',
    'cfiRange',
    'exactQuote',
    'prefix',
    'suffix',
    'createdAtMs',
  };

  final String spineHref;
  final String cfiRange;
  final String exactQuote;
  final String? prefix;
  final String? suffix;

  @override
  String get kind => 'epub';

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'anchorId': anchorId,
      'documentVersionId': documentVersionId,
      'kind': kind,
      'spineHref': spineHref,
      'cfiRange': cfiRange,
      'exactQuote': exactQuote,
      if (prefix != null) 'prefix': prefix,
      if (suffix != null) 'suffix': suffix,
      'createdAtMs': createdAtMs,
    };
  }

  static EpubAnchor fromJson(Object? value) {
    final json = asJsonMap(value, field: 'epubAnchor');
    rejectUnknownKeys(json, _allowedKeys, 'epubAnchor');
    return EpubAnchor(
      anchorId: asJsonString(json['anchorId'], field: 'anchorId'),
      documentVersionId: asJsonString(
        json['documentVersionId'],
        field: 'documentVersionId',
      ),
      spineHref: requireNonEmptyString(json['spineHref'], field: 'spineHref'),
      cfiRange: requireNonEmptyString(json['cfiRange'], field: 'cfiRange'),
      exactQuote: requireNonEmptyString(
        json['exactQuote'],
        field: 'exactQuote',
      ),
      createdAtMs: requireNonNegativeInt(
        json['createdAtMs'],
        field: 'createdAtMs',
      ),
      prefix: _optionalString(json, 'prefix'),
      suffix: _optionalString(json, 'suffix'),
    );
  }
}

String? _optionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  return asJsonString(value, field: key);
}

import 'entity_id.dart';
import 'geometry.dart';
import 'json_util.dart';

/// The kind of a user annotation.
enum AnnotationType {
  highlight('highlight'),
  note('note'),
  ink('ink'),
  region('region');

  const AnnotationType(this.wireName);

  final String wireName;

  static AnnotationType fromWire(Object? value) {
    final text = asJsonString(value, field: 'type');
    for (final type in AnnotationType.values) {
      if (type.wireName == text) return type;
    }
    throw FormatException('Unknown annotation type "$text"');
  }
}

/// Type-specific annotation content.
sealed class AnnotationPayload {
  const AnnotationPayload();

  AnnotationType get type;

  Map<String, Object?> toJson();
}

final class HighlightPayload extends AnnotationPayload {
  const HighlightPayload({required this.colorArgb});

  final int colorArgb;

  @override
  AnnotationType get type => AnnotationType.highlight;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    'colorArgb': argbToHex(colorArgb),
  };
}

final class NotePayload extends AnnotationPayload {
  const NotePayload({required this.text});

  final String text;

  @override
  AnnotationType get type => AnnotationType.note;

  @override
  Map<String, Object?> toJson() => <String, Object?>{'text': text};
}

final class InkPayload extends AnnotationPayload {
  InkPayload({required List<String> strokeIds})
    : strokeIds = List<String>.unmodifiable(strokeIds) {
    if (this.strokeIds.isEmpty) {
      throw FormatException('strokeIds must not be empty');
    }
    if (this.strokeIds.toSet().length != this.strokeIds.length) {
      throw FormatException('strokeIds must be unique');
    }
    for (final id in this.strokeIds) {
      validateEntityId(id, field: 'strokeIds[]');
    }
  }

  final List<String> strokeIds;

  @override
  AnnotationType get type => AnnotationType.ink;

  @override
  Map<String, Object?> toJson() => <String, Object?>{'strokeIds': strokeIds};
}

final class RegionPayload extends AnnotationPayload {
  RegionPayload({required List<PdfQuad> quads, required this.colorArgb})
    : quads = List<PdfQuad>.unmodifiable(quads) {
    if (this.quads.isEmpty) {
      throw FormatException('quads must not be empty');
    }
  }

  final List<PdfQuad> quads;
  final int colorArgb;

  @override
  AnnotationType get type => AnnotationType.region;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    'quads': <List<Map<String, Object?>>>[
      for (final quad in quads) quad.toJson(),
    ],
    'colorArgb': argbToHex(colorArgb),
  };
}

/// A persisted annotation. [deleted] is a tombstone; records are not removed
/// in place.
final class Annotation {
  Annotation({
    required this.annotationId,
    required this.anchorId,
    required this.documentVersionId,
    required this.payload,
    required this.revision,
    required this.deleted,
    required List<String> tags,
    required this.createdAtMs,
    required this.updatedAtMs,
  }) : tags = List<String>.unmodifiable(tags) {
    validateEntityId(annotationId, field: 'annotationId');
    validateEntityId(anchorId, field: 'anchorId');
    validateEntityId(documentVersionId, field: 'documentVersionId');
    if (revision < 1) {
      throw FormatException('revision must be >= 1');
    }
    if (this.tags.any((tag) => tag.isEmpty)) {
      throw FormatException('tags must not contain empty strings');
    }
    if (this.tags.toSet().length != this.tags.length) {
      throw FormatException('tags must be unique');
    }
    if (createdAtMs < 0 || updatedAtMs < 0) {
      throw FormatException('timestamps must be >= 0');
    }
  }

  static const Set<String> _commonKeys = <String>{
    'annotationId',
    'anchorId',
    'documentVersionId',
    'type',
    'revision',
    'deleted',
    'tags',
    'createdAtMs',
    'updatedAtMs',
    'payload',
  };

  final String annotationId;
  final String anchorId;
  final String documentVersionId;
  final AnnotationPayload payload;
  final int revision;
  final bool deleted;
  final List<String> tags;
  final int createdAtMs;
  final int updatedAtMs;

  AnnotationType get type => payload.type;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'annotationId': annotationId,
      'anchorId': anchorId,
      'documentVersionId': documentVersionId,
      'type': type.wireName,
      'revision': revision,
      'deleted': deleted,
      'tags': tags,
      'createdAtMs': createdAtMs,
      'updatedAtMs': updatedAtMs,
      'payload': payload.toJson(),
    };
  }

  static Annotation fromJson(Object? value) {
    final json = asJsonMap(value, field: 'annotation');
    rejectUnknownKeys(json, _commonKeys, 'annotation');
    final type = AnnotationType.fromWire(json['type']);
    final payload = _payloadFromJson(type, json['payload']);
    final tags = asJsonList(json['tags'], field: 'annotation.tags')
        .map((entry) => requireNonEmptyString(entry, field: 'tags[]'))
        .toList(growable: false);
    return Annotation(
      annotationId: asJsonString(json['annotationId'], field: 'annotationId'),
      anchorId: asJsonString(json['anchorId'], field: 'anchorId'),
      documentVersionId: asJsonString(
        json['documentVersionId'],
        field: 'documentVersionId',
      ),
      payload: payload,
      revision: asJsonInt(json['revision'], field: 'revision'),
      deleted: asJsonBool(json['deleted'], field: 'deleted'),
      tags: tags,
      createdAtMs: requireNonNegativeInt(
        json['createdAtMs'],
        field: 'createdAtMs',
      ),
      updatedAtMs: requireNonNegativeInt(
        json['updatedAtMs'],
        field: 'updatedAtMs',
      ),
    );
  }
}

AnnotationPayload _payloadFromJson(AnnotationType type, Object? value) {
  final json = asJsonMap(value, field: 'annotation.payload');
  switch (type) {
    case AnnotationType.highlight:
      rejectUnknownKeys(json, const <String>{'colorArgb'}, 'highlightPayload');
      return HighlightPayload(
        colorArgb: parseArgbHex(json['colorArgb'], field: 'payload.colorArgb'),
      );
    case AnnotationType.note:
      rejectUnknownKeys(json, const <String>{'text'}, 'notePayload');
      return NotePayload(
        text: requireNonEmptyString(json['text'], field: 'payload.text'),
      );
    case AnnotationType.ink:
      rejectUnknownKeys(json, const <String>{'strokeIds'}, 'inkPayload');
      final strokeIds =
          asJsonList(json['strokeIds'], field: 'payload.strokeIds')
              .map((entry) {
                final id = asJsonString(entry, field: 'payload.strokeIds[]');
                validateEntityId(id, field: 'payload.strokeIds[]');
                return id;
              })
              .toList(growable: false);
      return InkPayload(strokeIds: strokeIds);
    case AnnotationType.region:
      rejectUnknownKeys(json, const <String>{
        'quads',
        'colorArgb',
      }, 'regionPayload');
      final quads = asJsonList(json['quads'], field: 'payload.quads')
          .map((entry) {
            return PdfQuad.fromJson(entry, field: 'payload.quads[]');
          })
          .toList(growable: false);
      return RegionPayload(
        quads: quads,
        colorArgb: parseArgbHex(json['colorArgb'], field: 'payload.colorArgb'),
      );
  }
}

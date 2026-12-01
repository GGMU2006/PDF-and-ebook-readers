import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'contract_fixtures.dart';

void main() {
  test('parses and re-serializes the PDF contract example', () {
    final json = readContractJson('examples/anchor.pdf.json');
    final anchor = Anchor.fromJson(json);
    expect(anchor, isA<PdfAnchor>());
    expect(anchor.kind, 'pdf');
    final pdfAnchor = anchor as PdfAnchor;
    expect(pdfAnchor.pageIndex, 0);
    expect(pdfAnchor.quads, hasLength(1));
    expect(pdfAnchor.quads.single.bounds.left, 72.0);
    expect(anchor.toJson(), equals(json));
  });

  test('parses and re-serializes the EPUB contract example', () {
    final json = readContractJson('examples/anchor.epub.json');
    final anchor = Anchor.fromJson(json);
    expect(anchor, isA<EpubAnchor>());
    expect(anchor.kind, 'epub');
    expect(anchor.toJson(), equals(json));
  });

  test('rejects unknown fields in a PDF anchor', () {
    final json = readContractJson('examples/invalid/anchor-unknown-field.json');
    expect(() => Anchor.fromJson(json), throwsFormatException);
  });

  test('rejects unknown anchor kinds', () {
    expect(
      () => Anchor.fromJson(<String, Object?>{
        'kind': 'unknown',
        'anchorId': '0f3a7d2e-9b1c-4a5f-8e6d-1c2b3a4d5e6f',
        'documentVersionId': '6f0c2f5e-8a4d-4f7b-9d3e-2b1a4c5d6e7f',
        'createdAtMs': 0,
      }),
      throwsFormatException,
    );
  });

  test('validates ids on construction', () {
    expect(
      () => PdfAnchor(
        anchorId: 'not-a-uuid',
        documentVersionId: '6f0c2f5e-8a4d-4f7b-9d3e-2b1a4c5d6e7f',
        pageIndex: 0,
        quads: <PdfQuad>[
          PdfQuad(<PdfPoint>[
            const PdfPoint(0, 0),
            const PdfPoint(1, 0),
            const PdfPoint(1, 1),
            const PdfPoint(0, 1),
          ]),
        ],
        createdAtMs: 0,
      ),
      throwsFormatException,
    );
  });

  test('computes quad bounds', () {
    final quad = PdfQuad(<PdfPoint>[
      const PdfPoint(10, 20),
      const PdfPoint(30, 20),
      const PdfPoint(30, 40),
      const PdfPoint(10, 40),
    ]);
    expect(quad.bounds.left, 10);
    expect(quad.bounds.bottom, 20);
    expect(quad.bounds.right, 30);
    expect(quad.bounds.top, 40);
    expect(
      () => PdfQuad(<PdfPoint>[const PdfPoint(0, 0)]),
      throwsFormatException,
    );
  });
}

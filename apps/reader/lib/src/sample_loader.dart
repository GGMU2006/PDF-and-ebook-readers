import 'dart:ui';

import 'package:domain/domain.dart';
import 'package:reader_pdf/reader_pdf.dart';

import 'fixture_manifest.dart';

/// Compares the engine-reported page size/rotation with the fixture manifest.
final class PdfPageCheck {
  const PdfPageCheck({
    required this.pageIndex,
    required this.engineSize,
    required this.expectedSize,
    required this.engineRotation,
    required this.expectedRotation,
  });

  final int pageIndex;
  final Size engineSize;
  final Size expectedSize;
  final PageRotation engineRotation;
  final PageRotation expectedRotation;

  bool get sizeMatches =>
      (engineSize.width - expectedSize.width).abs() <= 0.5 &&
      (engineSize.height - expectedSize.height).abs() <= 0.5;

  bool get rotationMatches => engineRotation == expectedRotation;

  bool get ok => sizeMatches && rotationMatches;

  Map<String, Object?> toJson() => <String, Object?>{
    'pageIndex': pageIndex,
    'engineWidthPt': engineSize.width,
    'engineHeightPt': engineSize.height,
    'expectedWidthPt': expectedSize.width,
    'expectedHeightPt': expectedSize.height,
    'engineRotation': engineRotation.degrees,
    'expectedRotation': expectedRotation.degrees,
    'sizeMatches': sizeMatches,
    'rotationMatches': rotationMatches,
  };
}

/// A loaded sample document plus its manifest and geometry checks.
final class SampleDocument {
  const SampleDocument({
    required this.handle,
    required this.manifest,
    required this.pageChecks,
  });

  final PdfDocumentHandle handle;
  final FixtureManifest manifest;
  final List<PdfPageCheck> pageChecks;

  bool get geometryMatches => pageChecks.every((check) => check.ok);
}

/// Production loader for the bundled fixture.
Future<SampleDocument> loadSampleDocument() async {
  final manifest = await FixtureManifest.load();
  final handle = await PdfrxDocumentHandle.openAsset(
    'assets/fixtures/g0-basic.pdf',
  );
  try {
    return sampleDocumentFrom(handle, manifest);
  } catch (error) {
    await handle.dispose();
    throw AppFailure(
      FailureCode.fixtureManifest,
      '内置 PDF 与样本清单不一致：$error',
      cause: error,
    );
  }
}

/// Builds a [SampleDocument] and validates page count/geometry. Used by the
/// production loader and by tests with a fake handle.
SampleDocument sampleDocumentFrom(
  PdfDocumentHandle handle,
  FixtureManifest manifest,
) {
  if (handle.pageCount != manifest.pages.length) {
    throw FormatException(
      'page count mismatch: engine ${handle.pageCount}, '
      'manifest ${manifest.pages.length}',
    );
  }
  final checks = <PdfPageCheck>[];
  for (var index = 0; index < manifest.pages.length; index++) {
    final engine = handle.pageSize(index);
    final expected = manifest.page(index);
    final display = expected.geometry.displaySize;
    checks.add(
      PdfPageCheck(
        pageIndex: index,
        engineSize: Size(engine.widthPt, engine.heightPt),
        expectedSize: Size(display.width, display.height),
        engineRotation: engine.rotation,
        expectedRotation: expected.rotation,
      ),
    );
  }
  return SampleDocument(
    handle: handle,
    manifest: manifest,
    pageChecks: List<PdfPageCheck>.unmodifiable(checks),
  );
}

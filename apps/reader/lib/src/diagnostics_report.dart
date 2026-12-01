import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:reader_pdf/reader_pdf.dart';

import 'app_info.dart';
import 'fixture_manifest.dart';
import 'sample_loader.dart';
import 'telemetry.dart';

/// Environment facts collected for the G0 report. Individual probes fail soft:
/// a missing platform plugin must not break the whole report.
final class EnvironmentInfo {
  const EnvironmentInfo(this.values);

  final Map<String, Object?> values;

  static Future<EnvironmentInfo> collect({
    Map<String, Object?> uiMetrics = const <String, Object?>{},
  }) async {
    final map = <String, Object?>{
      'appVersion': appVersion,
      'dartVersion': Platform.version,
      'operatingSystem': Platform.operatingSystem,
      'operatingSystemVersion': Platform.operatingSystemVersion,
      'locale': Platform.localeName,
      'processors': Platform.numberOfProcessors,
      'buildMode': kReleaseMode
          ? 'release'
          : (kProfileMode ? 'profile' : 'debug'),
      ...uiMetrics,
    };
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final info = await plugin.androidInfo;
        map.addAll(<String, Object?>{
          'manufacturer': info.manufacturer,
          'model': info.model,
          'device': info.device,
          'product': info.product,
          'androidSdkInt': info.version.sdkInt,
          'androidRelease': info.version.release,
          'isPhysicalDevice': info.isPhysicalDevice,
        });
      } else if (Platform.isWindows) {
        final info = await plugin.windowsInfo;
        map.addAll(<String, Object?>{
          'computerName': info.computerName,
          'windowsProductName': info.productName,
          'windowsDisplayVersion': info.displayVersion,
          'windowsBuildNumber': info.buildNumber,
        });
      }
    } catch (error) {
      map['deviceInfoError'] = '$error';
    }
    return EnvironmentInfo(map);
  }

  Map<String, Object?> toJson() => values;
}

/// Result of opening/rendering the bundled sample inside the diagnostics page.
final class PdfProbeResult {
  const PdfProbeResult({
    required this.openMs,
    required this.renderMs,
    required this.pageCount,
    required this.pageChecks,
    this.renderPixelWidth,
    this.error,
  });

  final int openMs;
  final int renderMs;
  final int pageCount;
  final List<PdfPageCheck> pageChecks;
  final int? renderPixelWidth;
  final String? error;

  Map<String, Object?> toJson() => <String, Object?>{
    'openMs': openMs,
    'renderMs': renderMs,
    'pageCount': pageCount,
    'renderPixelWidth': renderPixelWidth,
    'error': error,
    'geometryMatches': pageChecks.every((check) => check.ok),
    'pages': <Map<String, Object?>>[
      for (final check in pageChecks) check.toJson(),
    ],
  };
}

/// Opens the bundled fixture, compares every page geometry and renders page 1.
Future<PdfProbeResult> runPdfProbe() async {
  final openWatch = Stopwatch()..start();
  PdfDocumentHandle? handle;
  try {
    final manifest = await FixtureManifest.load();
    handle = await PdfrxDocumentHandle.openAsset(
      'assets/fixtures/g0-basic.pdf',
    );
    final sample = sampleDocumentFrom(handle, manifest);
    final openMs = openWatch.elapsedMilliseconds;
    final renderWatch = Stopwatch()..start();
    final rendered = await handle.renderPage(0, pixelWidth: 800);
    final renderMs = renderWatch.elapsedMilliseconds;
    final pixelWidth = rendered.pixelSize.width.round();
    rendered.dispose();
    return PdfProbeResult(
      openMs: openMs,
      renderMs: renderMs,
      pageCount: handle.pageCount,
      pageChecks: sample.pageChecks,
      renderPixelWidth: pixelWidth,
    );
  } on AppFailure catch (error) {
    return PdfProbeResult(
      openMs: openWatch.elapsedMilliseconds,
      renderMs: 0,
      pageCount: 0,
      pageChecks: const <PdfPageCheck>[],
      error: '${error.code.code}: ${error.message}',
    );
  } catch (error) {
    return PdfProbeResult(
      openMs: openWatch.elapsedMilliseconds,
      renderMs: 0,
      pageCount: 0,
      pageChecks: const <PdfPageCheck>[],
      error: '$error',
    );
  } finally {
    await handle?.dispose();
  }
}

Map<String, Object?> buildDiagnosticsReport({
  required TelemetryRecorder telemetry,
  required EnvironmentInfo? environment,
  required PdfProbeResult? probe,
  required Map<String, Object?> uiMetrics,
}) {
  return <String, Object?>{
    'reportVersion': 1,
    'generatedAtMs': DateTime.now().millisecondsSinceEpoch,
    'appVersion': appVersion,
    'ui': uiMetrics,
    'environment': environment?.toJson(),
    'telemetry': telemetry.toJson(),
    'pdfProbe': probe?.toJson(),
  };
}

String encodeDiagnosticsReport(Map<String, Object?> report) {
  return const JsonEncoder.withIndent('  ').convert(report);
}

/// Saves the report outside the app-private database area when possible.
Future<String> saveDiagnosticsReport(String json) async {
  try {
    Directory? directory;
    try {
      directory = await getExternalStorageDirectory();
    } catch (_) {
      directory = null;
    }
    directory ??= await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
      RegExp(r'[:.]'),
      '-',
    );
    final file = File(
      '${directory.path}${Platform.pathSeparator}g0-report-$stamp.json',
    );
    await file.create(recursive: true);
    await file.writeAsString(json, flush: true);
    return file.path;
  } catch (error) {
    throw AppFailure(FailureCode.diagSave, '诊断报告保存失败：$error', cause: error);
  }
}

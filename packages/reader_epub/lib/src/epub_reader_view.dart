import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

final class EpubTocItem {
  const EpubTocItem({
    required this.label,
    required this.href,
    required this.depth,
  });

  final String label;
  final String href;
  final int depth;
}

typedef EpubRelocateCallback = void Function(
  String cfi,
  double fraction,
  String tocLabel,
);
typedef EpubTocCallback = void Function(List<EpubTocItem> items);
typedef EpubErrorCallback = void Function(String message);

/// Restricted foliate-js WebView reader.
///
/// The host sends EPUB bytes over a JavaScript channel in base64 chunks; the
/// HTML/JS is bundled as a Flutter asset. Book scripts stay blocked by the
/// page CSP (`script-src 'self'`).
class EpubReaderView extends StatefulWidget {
  const EpubReaderView({
    super.key,
    required this.epubPath,
    required this.initialCfi,
    required this.initialFontScale,
    required this.initialTheme,
    required this.onRelocate,
    required this.onToc,
    this.onReady,
    this.onError,
  });

  final String epubPath;
  final String? initialCfi;
  final double initialFontScale;
  final String initialTheme;
  final EpubRelocateCallback onRelocate;
  final EpubTocCallback onToc;
  final VoidCallback? onReady;
  final EpubErrorCallback? onError;

  @override
  State<EpubReaderView> createState() => EpubReaderViewState();
}

class EpubReaderViewState extends State<EpubReaderView> {
  late final WebViewController _controller;
  bool _startedBookTransfer = false;
  bool _disposed = false;
  bool _ready = false;

  bool get isReady => _ready;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.addJavaScriptChannel(
      'FlutterBridge',
      onMessageReceived: _onJavaScriptMessage,
    );
    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? true) {
            _reportError('WebView: ${error.description}');
          }
        },
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          if (uri == null ||
              !const <String>{
                'file',
                'blob',
                'about',
                'data',
              }.contains(uri.scheme)) {
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ),
    );
    await _controller.loadFlutterAsset(
      'packages/reader_epub/assets/epub_reader/index.html',
    );
  }

  Future<void> _onJavaScriptMessage(JavaScriptMessage message) async {
    if (_disposed) return;
    Map<String, Object?> payload;
    try {
      final decoded = jsonDecode(message.message);
      if (decoded is! Map) return;
      payload = <String, Object?>{
        for (final entry in decoded.entries) '${entry.key}': entry.value,
      };
    } catch (_) {
      return;
    }
    switch (payload['type']) {
      case 'readyForBook':
        if (_startedBookTransfer) return;
        _startedBookTransfer = true;
        await _sendBook();
      case 'toc':
        final raw = payload['items'];
        if (raw is! List) return;
        widget.onToc(<EpubTocItem>[
          for (final item in raw)
            if (item is Map)
              EpubTocItem(
                label: '${item['label'] ?? ''}',
                href: '${item['href'] ?? ''}',
                depth: item['depth'] is int ? item['depth'] as int : 0,
              ),
        ]);
      case 'relocate':
        widget.onRelocate(
          '${payload['cfi'] ?? ''}',
          payload['fraction'] is num
              ? (payload['fraction'] as num).toDouble()
              : 0,
          '${payload['tocLabel'] ?? ''}',
        );
      case 'ready':
        _ready = true;
        if (!_disposed) widget.onReady?.call();
      case 'error':
        _reportError('${payload['message'] ?? 'EPUB 阅读器错误'}');
    }
  }

  Future<void> _sendBook() async {
    try {
      final bytes = await File(widget.epubPath).readAsBytes();
      final config = jsonEncode(<String, Object?>{
        'cfi': widget.initialCfi ?? '',
        'fontScale': widget.initialFontScale,
        'theme': widget.initialTheme,
      });
      await _controller.runJavaScript('window.epubApp.configure($config);');
      await _controller.runJavaScript('window.epubApp.begin(${bytes.length});');
      const chunkSize = 96 * 1024;
      for (var offset = 0; offset < bytes.length; offset += chunkSize) {
        final end = (offset + chunkSize < bytes.length)
            ? offset + chunkSize
            : bytes.length;
        final chunk = base64Encode(bytes.sublist(offset, end));
        await _controller.runJavaScript("window.epubApp.append('$chunk');");
        if (_disposed) return;
      }
      await _controller.runJavaScript('window.epubApp.finish();');
    } catch (error) {
      _reportError('打开 EPUB 失败：$error');
    }
  }

  Future<void> next() => _run('window.epubApp.next();');

  Future<void> prev() => _run('window.epubApp.prev();');

  Future<void> goToHref(String href) {
    return _run('window.epubApp.goTo(${jsonEncode(href)});');
  }

  Future<void> setFontScale(double fontScale) {
    return _run('window.epubApp.setFontScale(${jsonEncode(fontScale)});');
  }

  Future<void> setTheme(String theme) {
    return _run('window.epubApp.setTheme(${jsonEncode(theme)});');
  }

  Future<void> _run(String script) async {
    if (_disposed || !_startedBookTransfer) return;
    try {
      await _controller.runJavaScript(script);
    } catch (error) {
      _reportError('$error');
    }
  }

  void _reportError(String message) {
    if (_disposed) return;
    widget.onError?.call(message);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}

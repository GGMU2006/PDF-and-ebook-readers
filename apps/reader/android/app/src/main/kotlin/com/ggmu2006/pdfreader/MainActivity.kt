package com.ggmu2006.pdfreader

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.webviewflutter.WebViewFlutterAndroidExternalApi

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.ggmu2006.pdfreader/epub_print",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "captureWebView" -> {
                    val id = call.argument<Number>("webViewId")?.toLong()
                    val outputPath = call.argument<String>("outputPath")
                    val quality = call.argument<Number>("quality")?.toInt() ?: 88
                    if (id == null || outputPath == null) {
                        result.error(
                            "bad_args",
                            "webViewId and outputPath are required",
                            null,
                        )
                        return@setMethodCallHandler
                    }
                    @Suppress("DEPRECATION")
                    val webView = WebViewFlutterAndroidExternalApi.getWebView(
                        flutterEngine,
                        id,
                    )
                    if (webView == null) {
                        result.error(
                            "webview_not_found",
                            "WebView not found for id $id",
                            null,
                        )
                        return@setMethodCallHandler
                    }
                    WebViewPageCapture.capture(webView, outputPath, quality, result)
                }
                "writePdfFromImages" -> {
                    val imagePaths = call.argument<List<String>>("imagePaths")
                    val outputPath = call.argument<String>("outputPath")
                    if (imagePaths == null || outputPath == null) {
                        result.error(
                            "bad_args",
                            "imagePaths and outputPath are required",
                            null,
                        )
                        return@setMethodCallHandler
                    }
                    WebViewPdfWriter.write(imagePaths, outputPath, result)
                }
                else -> result.notImplemented()
            }
        }
    }
}

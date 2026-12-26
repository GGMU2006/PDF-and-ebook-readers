package com.ggmu2006.pdfreader

import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import android.webkit.WebView
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

/**
 * Captures the currently visible WebView page into a JPEG file.
 *
 * This is a feasibility path for an image-backed EPUB → PDF export. The
 * WebView is switched to a software layer while drawing because Android
 * WebViews do not reliably paint their GPU surface through View.draw().
 */
object WebViewPageCapture {
    fun capture(
        webView: WebView,
        outputPath: String,
        quality: Int,
        result: MethodChannel.Result,
    ) {
        val width = webView.width
        val height = webView.height
        if (width <= 0 || height <= 0) {
            result.error("empty_view", "WebView has no size", null)
            return
        }
        val previousLayerType = webView.layerType
        val bitmap = try {
            Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        } catch (error: Exception) {
            result.error("bitmap_failed", error.message, null)
            return
        }
        webView.setLayerType(View.LAYER_TYPE_SOFTWARE, null)
        // A page turn can still be queued in WebView's renderer when the JS
        // message reaches Dart. Give the software layer one frame to draw the
        // new page before reading it back; an immediate draw can be blank.
        webView.postDelayed({
            try {
                webView.draw(Canvas(bitmap))
                val output = File(outputPath)
                output.parentFile?.mkdirs()
                FileOutputStream(output).use { stream ->
                    bitmap.compress(
                        Bitmap.CompressFormat.JPEG,
                        quality.coerceIn(30, 100),
                        stream,
                    )
                }
                result.success(
                    mapOf(
                        "path" to output.absolutePath,
                        "width" to width,
                        "height" to height,
                        "bytes" to output.length(),
                    ),
                )
            } catch (error: Exception) {
                result.error("capture_failed", error.message, null)
            } finally {
                webView.setLayerType(previousLayerType, null)
                bitmap.recycle()
            }
        }, 120)
    }
}

package com.ggmu2006.pdfreader

import android.graphics.BitmapFactory
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.pdf.PdfDocument
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.math.roundToInt

/** Wraps rendered WebView page images into a fixed-layout PDF. */
object WebViewPdfWriter {
    fun write(
        imagePaths: List<String>,
        outputPath: String,
        result: MethodChannel.Result,
    ) {
        val mainHandler = Handler(Looper.getMainLooper())
        Thread {
            val document = PdfDocument()
            try {
                val output = File(outputPath)
                output.parentFile?.mkdirs()
                if (output.exists()) output.delete()
                val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
                var pageNumber = 0
                for (path in imagePaths) {
                    val bitmap = BitmapFactory.decodeFile(path)
                        ?: throw IllegalStateException("Cannot decode $path")
                    try {
                        val width = 595
                        val height = (width * bitmap.height.toDouble() / bitmap.width)
                            .roundToInt()
                            .coerceAtLeast(1)
                        val pageInfo = PdfDocument.PageInfo.Builder(
                            width,
                            height,
                            pageNumber + 1,
                        ).create()
                        val page = document.startPage(pageInfo)
                        page.canvas.drawBitmap(
                            bitmap,
                            null,
                            RectF(0f, 0f, width.toFloat(), height.toFloat()),
                            paint,
                        )
                        document.finishPage(page)
                    } finally {
                        bitmap.recycle()
                    }
                    pageNumber++
                }
                if (pageNumber == 0) {
                    throw IllegalStateException("No pages to write")
                }
                FileOutputStream(output).use(document::writeTo)
                document.close()
                mainHandler.post {
                    if (output.exists() && output.length() > 0) {
                        result.success(
                            mapOf(
                                "path" to output.absolutePath,
                                "pageCount" to pageNumber,
                                "bytes" to output.length(),
                            ),
                        )
                    } else {
                        result.error(
                            "pdf_empty",
                            "PDF writer produced no bytes",
                            null,
                        )
                    }
                }
            } catch (error: Throwable) {
                try {
                    document.close()
                } catch (_: Throwable) {
                }
                mainHandler.post {
                    result.error("pdf_write_failed", error.message, null)
                }
            }
        }.start()
    }
}

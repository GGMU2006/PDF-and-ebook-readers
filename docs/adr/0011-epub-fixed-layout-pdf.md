# ADR-0011: EPUB 定版 PDF 与 PDF 手写复用

- 状态：Accepted（2026-12-26）
- 相关：ADR-0004（带笔记 PDF 导出）、ADR-0009（EPUB 运行时）、ADR-0010（EPUB 文字批注）

## 决策

- 不在可重排 EPUB 页面上保存手写坐标。用户要像 PDF 一样直接写在页面上时，
  从 EPUB 阅读器「导出」生成**定版 PDF**：按当前阅读器的字号与主题逐页渲染，
  加入书库为新的 PDF 文档；原 EPUB、CFI 阅读位置和文字批注保留不动。
- 定版 PDF 是**页面图像型**。JS 用 foliate-js 的当前分页结果逐页 `view.next()`，
  每页发出 `pdfExportPage`；Dart 通过平台通道取 Android WebView 当前帧并写 JPEG。
  M8 首版用 `android.graphics.pdf.PdfDocument`；M9（0.14.0+18）起改由
  `reader_pdf.writeJpegPagesPdf` 顺序写 PDF 1.4（每页一个 DCTDecode JPEG
  XObject，只同时持有一页字节），避免整本页面数据堆积。页面宽 595 pt、高按
  像素宽高比取整（竖屏 595×833，横屏 595×343）。导出可选**标准**（1240 px/页、
  JPEG 80，默认，推荐整本）或**高清**（原始宽度、JPEG 86）；标准是体积/画质取舍。
  PDF 保持当前排版与原书图片，但文字不能选择/搜索。
  没有走 `PrintDocumentAdapter` 路线：其 `LayoutResultCallback` /
  `WriteResultCallback` 构造器在 SDK 中是包内可见，公开路径只有系统打印 UI，
  无法静默落盘并自动入书库。逐页 `WebView.draw(Canvas)` 需要先切
  `LAYER_TYPE_SOFTWARE`，并在 `postDelayed(120ms)` 后读取，否则新页首帧可空白。
- 范围由用户选择：**当前章节**（当前 spine section，可能多页）或**整本书**。
  整本范围用 `renderer.atEnd` 判断结束；章节范围在 `view.next()` 后跨 section
  即停止。导出前后用原始 CFI 返回阅读位置；导出中忽略 relocate 保存，结束/
  取消后恢复原 CFI、fraction 与章节标签并排队保存，避免把导出浏览位置写入
  `epub_reading_states`。
- 导出期间显示进度遮罩和取消按钮；取消在当前页处理完后停止并恢复原 CFI；
  页面循环结束后进入恢复 CFI/写 PDF 的收尾阶段，禁用取消按钮，避免取消假成功。
  操作 AppBar 在导出时禁用，`PopScope` 阻止误返回。中间 JPEG 与 PDF 位于
  应用 cache 临时目录，成功/失败/取消后清理；导入复用
  `readPdfPageGeometries` 与 `LibraryRepository.importPdf`，沿用现有 PDF 页面
  几何、手写、橡皮、缩放和 `PdfExportService` 导出链路。没有 schema 变化，
  没有 EPUB 到 PDF 的来源关联外键。
- 平台桥只抓取 `EpubReaderView` 自己的 `webViewIdentifier`：通过
  `webview_flutter_android` 的 `AndroidWebViewController.webViewIdentifier`
  取 id，再用 `WebViewFlutterAndroidExternalApi.getWebView(engine, id)` 取回
  原生 WebView。无新权限、无网络、CSP 保持 `script-src 'self'`。
  `addJavascriptInterface` 未使用，Java → Dart 仍只走现有 postMessage。

## 影响与限制

- 需要新增公开 bridge：`EpubPdfExportPage`、`onPdfExportPage/Done/Restored`
  和 `beginPdfExport(scope)/advancePdfExport/finishPdfExport`。
- 生成是 O(页数) 的逐页截图。M9 真机实测：11 页标准 4,173,733 bytes（旧高清
  16,572,674），整本 9.2 MB《回到马克思》**568 页 / 216,515,297 bytes / 约 5 分钟**
  且无 OOM；标准是默认，高清只建议单章。未采集峰值内存。
- 文字型可搜索 PDF、来源关联/导出设置/引擎版本记录、可选页码/TOC、后台排队、
  失败注入/重试和旧 Android WebView 兼容不在本次范围。取消在 0.13.0+17 真机
  通过；M9 只增加收尾阶段禁用取消。整本真书/多页手写导出未验收。

# ADR-0006: 用纯 Dart 解析器读取 PDF 页面几何

- 状态：Accepted（2026-12-04）
- 相关：ADR-0002（锚点）、ADR-0005（数据演进）

## 背景

pdfrx 3.2.0 只暴露旋转后的页面宽高与旋转，不暴露原始 MediaBox/CropBox/UserUnit。M2 初版用 `pdfium_dart` FFI 在主 isolate 直接调用 PDFium 读取这些值；CI 和 fixture 测试通过，但在 MatePad Air 上打开导入 PDF 时进程以 `Cannot invoke native callback from a different isolate` native crash 退出。内置 G0 样本（pdfrx 自身渲染）不受影响。

根因：pdfrx 的 PDFium 调用运行在 worker isolate，而几何抽取在主 isolate 直接使用同一个 native PDFium；PDFium 的 Dart native callback 不能跨 isolate 调用。该路径无法通过简单重试或关闭文档规避。

## 决策

- `packages/reader_pdf` 的 `readPdfPageGeometries` 改用纯 Dart 的 `dart_mupdf_donut` 1.0.0 解析 MediaBox、CropBox、旋转和 `/UserUnit`。
- PDFium 仅由 pdfrx 用于渲染；不得在 UI/主 isolate 直接调用 PDFium FFI。
- 保留安全门槛：UserUnit≠1、或原生几何与 pdfrx 渲染尺寸差超过 0.5pt 时拒绝手写。
- 几何仍以 PDF 用户坐标存入 schema v2；迁移与阅读位置逻辑不变。

## 后果

- 消除 native crash；真机 29 页/469 页文档均能打开并手写。
- 引入纯 Dart 解析器依赖，增加 APK 体积/解析耗时；对异常、加密或超大 PDF 的覆盖仍需扩大测试。
- 这是对原“PDFium FFI”计划的技术偏离；若未来 pdfrx 暴露页面框 API，可重新评估回到 pdfrx 路径。

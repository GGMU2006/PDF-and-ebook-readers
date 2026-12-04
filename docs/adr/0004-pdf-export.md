# ADR-0004: 带笔记 PDF 的导出策略

- 状态：Implemented preview（0.6.0+8，2026-12-04）
- 相关：ADR-0002（锚点）、ADR-0003（笔迹）、ADR-0006（几何解析）

## 背景

“导出新 PDF”不是阅读组件的附属功能，而是独立的一致性快照与文件合成问题。原文件不能被覆盖；输出必须能在本应用之外的阅读器中打开，并保留可搜索文字、位置正确的笔记。

## 决策

1. 导出分为三类，不能混淆：本应用笔记固化 PDF（首版必须完成）、标准 PDF 批注版（后续）、笔记汇总 PDF/Markdown（后续）。
2. 导出开始时固定原文档版本、笔迹修订、页面范围和选项；运行期间的新编辑不混入本次结果。
3. 普通 PDF：
   - 在原文件副本上追加页面内容，尽量保留原文字、矢量、目录、链接和已有批注；
   - 可直接绘制的路径用 PDFium 页面对象 API 添加；
   - 压感笔迹输出矢量路径或等效填充轮廓；高亮使用正确透明度，不能遮住正文；
   - 先写临时文件，重新打开核对页数、尺寸与关键位置，再交付。
4. PDFium 的 Experimental API 集中在 `PdfExportService`，固定二进制版本；**原生句柄不跨 isolate 共享**。
5. 加密、签名、不支持对象的失败必须给出原因并保留笔记，不产生看似成功但损坏的文件。
6. 页面图像化导出只作为用户主动选择的兼容模式，并说明文字搜索、清晰度、体积变化。

## 实现（M3 预览）

- PDFium **只在 pdfrx 的 background worker isolate** 内通过 `PdfrxEntryFunctions.instance.compute` 调用；UI isolate 直接调用会触发 `Cannot invoke native callback from a different isolate` native crash（0.3.0+4 已复现）。
- `PdfExportService` 加载原 PDF，按页把持久化笔迹转换为 PDF 路径对象并 `FPDFPage_GenerateContent`，再 `FPDF_SaveAsCopy`。
- 原页面内容/文字对象不重建；笔迹按压力分段设置线宽，高亮使用笔刷 ARGB 透明度。
- 阅读器 AppBar 提供“导出带笔记 PDF”，通过系统保存对话框或分享导出。
- 空笔迹直接复制原 PDF。

## 验证

- CI `pdf_export_test`：fixture 导出后仍是合法 `%PDF-1.7`、3 页，PDFium 文本层字符数 > 0。
- 真机 29 页 / 7 条手指笔迹：输出 887,180 bytes；`pypdf` 读取 29 页且第 8 页文字可提取；`pypdfium2` 渲染第 8 页可见笔迹；无 crash。
- 尚未验证 469 页大文档、高亮/压力宽度视觉精修、导出进度/取消/失败恢复。

## 备选方案与取舍

| 方案 | 不采用的原因 |
| --- | --- |
| 只导出截图 | 文字不可搜索、清晰度与体积不可接受 |
| 直接修改原文件 | 违反本地优先与不覆盖原件原则 |
| 只用标准 PDF Ink 批注 | 无法覆盖全部压感/套索/卡片语义，接收软件行为不可控 |
| 先从 UI isolate 调 PDFium | 真机 native crash；必须走 pdfrx worker |
| 先做插件导出再补客户端 | 平板是主要手写场景，导出必须在主客户端闭环 |

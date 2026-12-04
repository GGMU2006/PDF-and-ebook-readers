# ADR-0002：文档锚点与坐标约定

- 状态：Proposed（待 G0-3 坐标/导出证据）
- 日期：2026-12-01

## 背景

同一本书在不同设备、不同窗口尺寸、不同缩放和旋转下必须能找回笔记。屏幕像素、设备像素、PDFium 临时字符索引都不能作为永久锚点；EPUB 的页码也不是稳定位置。

## 决定

### PDF

- 持久化使用**未应用页面旋转的 PDF 用户坐标**，y 轴向上。
- 每个页面记录原始 `MediaBox`、`CropBox`、`UserUnit`、页旋转和从 0 开始的 `pageIndex`。
- 显示坐标以 CropBox 左上角为原点、y 轴向下；`PageGeometry` 提供 `userToDisplay` 与 `displayToUser` 互逆变换。
- 高亮保存逐行四边形，区域摘录保存四边形；手写保存采样点与宽度；不保存一个跨多行的大矩形。
- 显示变换统一处理 CropBox 偏移、旋转、缩放和平移；导出使用同一套约定。

### EPUB

- 文本批注保存 `documentVersionId + spineHref + cfiRange + exactQuote + prefix + suffix`。
- 重排后重新解析 CFI，并用原文和上下文校验；出现歧义显示“待重新关联”，不猜测唯一位置。
- EPUB 原文手写通过创建定版 PDF 副本实现；副本是独立文档版本，记录源哈希与排版参数。

## 备选方案与取舍

| 方案 | 不采用的原因 |
| --- | --- |
| 保存屏幕像素矩形 | 换设备、缩放、旋转后必然错位 |
| 只保存一个跨行大矩形 | 多行选文的高亮形状与命中不准确 |
| 把 PDFium 字符索引当永久锚点 | 引擎版本/文件版本变化后不稳定 |
| 用 EPUB 屏幕页码定位 | 字号、字体、窗口变化后页码无意义 |

## 后果

- 渲染引擎必须暴露或能推导页面几何；当前 pdfrx 3.2.0 只公开旋转后的宽高，M0 通过 fixture 清单补齐几何，原生 `MediaBox/CropBox/UserUnit` 抽取是下一项任务。
- 所有坐标测试必须覆盖 0/90/180/270、CropBox 偏移、非默认 UserUnit、混合页尺寸和跨行选文。
- 双页布局的左右页各自维护独立矩阵。

## 当前实现（M0/M1）

`packages/domain` 已实现 `PageGeometry`、仿射变换、PDF/EPUB 锚点模型与契约 JSON 编解码；fixture 第 3 页带 `/Rotate 90`，0.1.1+2 真机 PDF 探测确认 3 页引擎尺寸/旋转与清单一致。M2 预览先用 `pdfium_dart` FFI 读取 MediaBox/CropBox/旋转，但真机在导入 PDF 上触发 `Cannot invoke native callback from a different isolate` native crash；0.3.1+5 改为纯 Dart `dart_mupdf_donut` 解析 MediaBox/CropBox/旋转/UserUnit 并存入 schema v2。导入 PDF 可基于真实几何手写；UserUnit≠1 当前只存储并拒绝手写；若原生几何与 pdfrx 渲染尺寸超过 0.5pt 不一致也拒绝手写。文字选择/高亮仍未实现。

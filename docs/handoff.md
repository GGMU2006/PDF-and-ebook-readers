# Handoff

> 状态：M0 短时真机通过；M1 用户手测通过；M2 几何/手写/持久化/备份恢复通过；M3 带笔记 PDF 导出通过；M4 缩放/平移与独立画笔设置已实现、CI 通过并真机验证。
> 更新日期：2026-12-25。
> 本文件描述实际完成项；设计基线见根 `README.md`。

## 当前阶段

M4 阅读体验：页面缩放/平移（右上角 ±/适应、双指捏合、单指拖动、滚轮）与独立画笔设置（画笔种类/粗细/颜色分开，4 种笔型，8 色色板；高亮笔可调粗细/颜色）。笔迹仍只存 PDF 用户坐标。版本 `0.8.0+10`。

## 重要架构偏离

原计划的 **PDFium FFI 几何抽取在 Android 真机上失败**：直接在主 isolate 调 PDFium 会与 pdfrx 的 worker isolate 冲突，进程以 `Cannot invoke native callback from a different isolate` native crash 退出（0.3.0+4 可复现）。因此 `readPdfPageGeometries` 改用纯 Dart 的 **`dart_mupdf_donut` 1.0.0** 解析 PDF；这是对原“PDFium FFI”方案的明确偏离，换取稳定性。几何语义（MediaBox/CropBox/旋转/UserUnit）和 fixture 测试保持一致。

## 提交

| 提交 | 内容 |
| --- | --- |
| `ca61d4f` … `3a9be4f` | 工程底座、合同、fixture、M0 客户端与 CI |
| `1ab2903` / `c628265` / `4483e9f` / `3db752f` | M1 storage、书库/导入/阅读位置、文档、用户手测记录 |
| `9d76b14` / `d0ebacb` / `b7b384e` | 初版几何抽取、schema v2、导入 PDF 手写 |
| `f66bfd7` | 明文 UserUnit 扫描与非默认值保护 |
| `b9da8e2` | **用纯 Dart 解析替换 PDFium FFI，修复 native crash** |
| `dcdfe87` | Drift schema v3 + 导入 PDF 笔迹持久化 |
| `ff60564` / `e12d7e4` | 书库备份/合并恢复/删除；系统保存文件对话框 |
| `05caa4f` | PDFium worker isolate 内导出带笔记 PDF |
| `8b387c9` | 导出 PDF 文本层测试修复 |
| `0ec3132` | 页面缩放/平移与画笔预设 |
| `dc1643f` | 忽略打开文档的点击手势，避免首次打开误缩放；补捏合测试 |
| `e577ed7` | 缩放/画笔/ADR-0008/兼容性文档与 M4 证据 |
| `4dc9556` | 画笔设置拆分为种类/粗细/颜色；0.8.0+10 |
| `c304434` | M4 CI 证据链接（run #33） |

## M1 已完成（保留）

- 书库、PDF 导入（file_selector/SAF）、SHA-256 去重、不可变副本、SQLite 阅读位置。
- 内置 G0 样本保留手写/橡皮/撤销/诊断。
- 0.2.0+3 已由用户手动测试反馈“没问题”（无逐项日志）。

## M2 预览已完成

- `packages/reader_pdf`：`readPdfPageGeometries` 用 `dart_mupdf_donut` 读取 MediaBox/CropBox/旋转/`UserUnit`；不依赖 PDFium FFI，也不再把引擎显示尺寸当作用户坐标。
- `packages/storage`：`schemaVersion=3`，新增 `PageGeometries` 与 `Strokes`；`onUpgrade` 从 v2 创建笔迹表、从 v1 依次创建几何/笔迹表；仓库支持几何和按页笔迹的替换/读取；有手工 v1→v3 迁移测试。
- `apps/reader`：导入 PDF 时保存几何；M1 旧文档打开时懒抽取并保存；用真实几何 + `PageCanvas`/`InkController` 手写；添加/擦除/清空/撤销/重做都会按页替换落库；翻页/阅读位置持久化。
- 书库备份：`VACUUM INTO` 生成 DB 快照，ZIP 内包含 `reader.sqlite`、`library/*.pdf` 与 `manifest.json`；通过系统保存文件对话框导出。
- 恢复：校验 manifest/schema，解压 DB，`ATTACH` 后按表 `INSERT OR IGNORE` 合并（保留当前文档），并复制缺失 PDF；删除文档会级联删除版本/几何/笔迹/阅读位置并清理不再被引用的私有 PDF。
- 安全门槛：打开时逐页比较原生显示尺寸与 pdfrx 渲染尺寸，超过 0.5pt 拒绝手写；UserUnit≠1 只存储几何、拒绝手写。
- 版本 `0.5.0+7`；APK：`artifacts/PDF-Reader-0.5.0-backup-arm64.apk`，27,409,469 bytes，SHA-256 `2B8E2B91F5B6AB28A5C09B7A103EB591E0A35170AFEB16A0307FC36F0799BDF3`。

## M3 导出预览已完成

- `packages/reader_pdf`：`PdfExportService` 通过 `PdfrxEntryFunctions.instance.compute` 在 pdfrx 的 worker isolate 内调用 PDFium，加载原 PDF、按页追加笔迹路径、`FPDFPage_GenerateContent`、`FPDF_SaveAsCopy`。**禁止从 UI isolate 直接调用 PDFium**。
- 笔迹按压力分段生成矢量路径；高亮使用笔刷颜色/透明度；原页面正文、目录、链接等对象不重建，文字仍可搜索。
- 阅读器 AppBar 提供“导出带笔记 PDF”，通过 `file_picker` 系统保存（空笔迹时直接复制原 PDF）。
- 版本 `0.6.0+8`；APK：`artifacts/PDF-Reader-0.6.0-export-arm64.apk`，27,475,073 bytes，SHA-256 `64B9377BCE47A9DAA49C62EBCB3DA2307D57913145A9FC32A5529BEB1FC36C6E`。

## M4 阅读体验已完成

- `PageCanvas`：围绕视口中心缩放（0.5–5.0），平移/焦点缩放只在视图空间完成；笔迹映射仍用 `toUser` 还原 PDF 用户坐标，导出/持久化数据格式未变。
- 右上角常驻 `-`/`+`/适应页面按钮和百分比；`penOnly` 打开时支持双指捏合与单指拖动；鼠标滚轮缩放。
- 打开文档后 800ms 内忽略缩放手势，避免 Android 上打开阅读页的点击被新页面手势竞技场误当成捏合。
- 画笔设置（0.8.0+10 起）：点击画笔图标打开底部面板，独立的“画笔种类”（钢笔/铅笔/圆珠笔/马克笔）、“粗细”滑块（pt/mm 数值）、“颜色”（8 色色板）。不显示压力灵敏度、笔画稳定、出墨速度等参数。高亮笔激活时同一入口只显示粗细和颜色。
- 画笔设置复用现有 `Brush` 合同（color/width/opacity），不新增协议字段、无需迁移；笔型只改变透明度权重，默认颜色/粗细/笔型仍不跨重启记忆。
- 版本 `0.8.0+10`；APK：`artifacts/PDF-Reader-0.8.0-brush-settings-arm64.apk`，27,737,517 bytes，SHA-256 `050E30BFA50DB5B4CBCCCDF5042C17F0E78A8CFE0E32BE7751EAD40BD756DCB6`。

## 证据

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 全 workspace 分析 | `dart run melos analyze` | 5 包零问题（--fatal-infos --fatal-warnings） |
| M3 CI | `dart run melos test` | **通过**：[run #30](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/47365718111)，75 tests（domain 30 + ink 7 + app 24 + reader_pdf 6 + storage 8） |
| M4 真机缩放 | 29 页文档 + ADB 手指 | 右上角放大到 125% 后重置回 100%；125% 下书写并复位，笔迹位置对齐且强杀重开后仍在（20 条）；蓝笔预设绘制可见、强杀重开后保留；首次打开固定 100% |
| M4 CI | `dart run melos test` | **通过**：[run #35](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51626858932)，80 tests（domain 30 + ink 7 + app 29 + reader_pdf 6 + storage 8） |
| M4.1 画笔设置真机 | 29 页文档 + ADB 手指 | 底部面板显示画笔种类/粗细/颜色（无额外参数）；选铅笔+蓝色+9.0 pt 后绘制可见（笔迹 46→47）；0.8.0+10 安装成功 |
| 导出真机 | 29 页 / 7 条手指笔迹 | 输出 887,180 bytes，`%PDF-1.7`；`pypdf` 读 29 页且第 8 页文字可提取；`pypdfium2` 渲染可见笔迹；无 crash |
| 备份→删除→恢复 | 真机 + 备份库检查 | 备份 43,788,458 bytes（DB + 2 PDF + manifest）；删除 29 页文档后书库只剩 469 页；恢复后两本回来，第 8 页 1 条笔迹恢复 |
| 几何/UserUnit | 纯 Dart 解析 fixture + 最小 `/UserUnit 2` PDF | 3 页 MediaBox/旋转/显示尺寸、UserUnit=2 通过 |
| v1→v3 迁移 | 手工 v1 SQLite → schema v3 | 测试通过；真机 v2 库已升到 `user_version=3` |
| APK | `flutter build apk --release --target-platform android-arm64` | 0.4.0+6 成功；含 `libpdfium.so`/`libsqlite3.so` |
| M1 真机 | 用户手测 0.2.0+3 | “测试过，没问题”（无逐项日志） |
| M0 真机 | 0.1.0+1 / 0.1.1+2 | 跟手、压感、无误触翻页、笔迹原位；3 页几何含 90° 一致 |
| M2 真机（agent，2026-12-04） | MatePad Air / adb | 29 页 M1 文档懒抽取 29 条几何并保存；打开第 7 页；2 条手指笔迹；翻到第 8 页；退出重开恢复第 8 页；469 页文档打开第 20 页；均无 crash |
| 笔迹落盘 | 真机 + SQLite 检查 | 第 8 页 1 条笔迹；强杀重开后仍为第 8 页、笔迹 1 条；`user_version=3` |

## 已知问题

1. 导入 PDF 笔迹持久化已实现并做了“画一笔→强杀→重开”真机验证；但橡皮/清空/撤销/重做的逐项落库只做了单元/回调测试，尚未在真机上逐项点验。
2. 导入 PDF 只用手指笔迹验证过；**尚未用 M-Pencil 在导入 PDF 上做压感/长时验收**。
3. UserUnit≠1 只存储并拒绝手写；纯 Dart 解析器对异常 PDF/加密 PDF 的覆盖有限。
4. 单页视图，无缩放、双页、连续滚动；469 页文档逐页几何校验/翻页体验仍需优化。
5. 导出目前只验证了 29 页文档；大文档/高亮/压力宽度的视觉精修、进度/取消和失败恢复尚未做。
6. 缩放：真机验证了按钮与 125% 书写；双指捏合只在 CI widget 测试验证，尚未用真实双指在平板上验收。`仅手写笔` 关闭时单指用于书写，不支持捏合/拖动（仍可用按钮）。打开后 800ms 内的缩放手势会被忽略。
7. 画笔设置只在运行时生效（笔型/颜色/粗细重启回默认钢笔 1.8pt 黑）；笔型只以透明度权重区分，无真正笔触纹理或压感曲线；高亮笔可调粗细/颜色但仍是同一种高亮语义。
8. schemaVersion=3 的备份/恢复已真机验证；恢复是**合并**语义（保留当前文档），不是整库替换，尚未做“备份→清空→全量恢复”或迁移失败回滚演练。
9. M0 的 30 分钟长时手写/延迟验收仍未做；本机 Windows 缺 VS C++ 工具链，Flutter 测试在 CI 运行；无 EPUB、AI、Windows 客户端和浏览器插件。

## 下一项最小任务

1. 让 M-Pencil 在导入 PDF 上做一轮压感/长时测试；在真机用双指捏合与单指拖动，并导出带多色笔迹的文档检查外部阅读器。
2. 补导出进度/取消、大文档（469 页）与失败恢复；再补“清空书库→全量恢复”和迁移回滚。
3. 优化大文档：按页懒校验/懒抽取，避免一次遍历数百页。

## 运行方式

```powershell
flutter pub get
dart run melos analyze
dart test packages/domain
dart test packages/ink
# 修改 packages/storage 的 Drift 表后：
cd packages/storage
dart run build_runner build
cd ../..
dart run melos test   # 本机缺 VS 时在 CI 运行
flutter build apk --release --target-platform android-arm64
```

设备登记和证据见 `docs/compatibility.md`；架构决定见 `docs/adr/`。

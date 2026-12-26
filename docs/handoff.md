# Handoff

> 状态：M0 短时真机通过；M1 用户手测通过；M2 几何/手写/持久化/备份恢复通过；M3 带笔记 PDF 导出通过；M4 缩放/平移与独立画笔设置通过；M5 EPUB 2/3 最小阅读流程通过；M5.1 真实 EPUB 图片与书名修复通过；M6 UI 刷新已构建、覆盖安装并真机截图确认；M6.1 页面缩放边界与真实文件封面已真机复验；M6.2 翻页笔迹时序已修复并真机复验；M7 EPUB 选文/高亮/文字批注已真机复验；M8 EPUB 定版 PDF 与手写复用已真机复验（图片型 PDF，限当前章节/整本逐页截图）；M9 清晰度选项、流式 PDF 写入与真实书整本 568 页已真机复验。
> 更新日期：2026-12-26。
> 本文件描述实际完成项；设计基线见根 `README.md`。

## 当前阶段

M5 EPUB 阅读预览：导入并校验无 DRM EPUB、WebView + foliate-js 排版、目录、上下页、字号/主题；阅读位置用 CFI 保存并在重开后恢复；备份恢复包含 EPUB。已真机验证 EPUB 2 与 EPUB 3 示例书。版本 `0.9.1+12`（M5.1 修复真实书的图片 manifest 缺失与无标题书名回退/自动修复）。

用户人工验收（2026-12-25 对话确认）：M-Pencil 在导入 PDF 上的书写/导出、真机双指缩放拖动通过；agent 的 ADB 自动化日志之外，这两项以用户手测为准。

**M6 UI 刷新（`0.10.0+13`，2026-12-25）**：按 `emil-design-eng` 与 `apple-design` skill 做展示层优化——暖纸/墨色主题、书库书卡、阅读器工具组/底部页码条、画笔设置面板和 EPUB 顶部/底部栏。只改 `apps/reader/lib/src/` 与版本号；书库数据、笔迹、坐标、schema、导出与 EPUB runtime 均未变。

**M6.1 缩放边界与真实封面（`0.11.0+14`，2026-12-25）**：最小缩放改为适应页面（100%），页面拖动被约束在视口内，缩回 100% 自动回中；PDF 渲染首页、EPUB 提取内嵌封面，并以内容哈希缓存在 `library/.cover-cache/`，无封面文件继续使用首字占位。详见下方 M6.1 节与 `docs/ui-refresh-report.md`。

**M6.2 翻页笔迹时序（`0.11.1+15`，2026-12-25）**：用户反馈翻页时会先看到新页笔迹、后看到页面。`PageCanvas` 按页重建后，新页图片尚未就绪（`_image` 为空）时 painter 仍绘制了该页笔迹；现仅在 `_image` 存在且 `_imagePage == pageIndex` 时绘制笔迹，页面与笔迹一起出现。新增 widget 回归测试 `page ink is revealed only when the page image is ready`。详见下方 M6.2 节。

**M7 EPUB 选文/高亮/文字批注（`0.12.0+16`，2026-12-26）**：长按选文 → 高亮或添加批注；用 `cfiRange + exactQuote + prefix + suffix` 锚定并存入 schema v5 `epub_text_annotations`。支持重开/字号重排恢复、点高亮编辑、批注列表跳转、4 色高亮、可选 2000 字批注、改色/删除；备份接受 schema 3/4/5。EPUB 3 示例与真实《回到马克思》真机验证。详见下方 M7 节。

**M8 EPUB 定版 PDF 与手写（`0.13.0+17`，2026-12-26）**：EPUB 阅读器「导出」把当前章节或整本书按当前字号/主题逐页渲染并封装为固定分页 PDF（595×833 pt，每页 1840×2575 JPEG；图像型），作为《…（手写版）》新文档加入书库。原 EPUB、CFI 阅读位置与文字批注不变；新 PDF 直接复用现有 PDF 手写/橡皮/缩放/导出链路。有进度/取消、恢复原 CFI，无 schema 变化，无 INTERNET/CSP 放宽。详见 M8 节和 ADR-0011。

**M9 EPUB 定版 PDF 清晰度与大书可靠性（`0.14.0+18`，2026-12-26）**：导出确认框增加「标准 / 高清」：标准 1240 px/页 + JPEG 80（默认，整本推荐），高清原始分辨率 + JPEG 86；改由纯 Dart 顺序写 JPEG→PDF，逐页读取、不再让整本页面数据驻留内存。真实 9.2 MB《回到马克思》整本导出成功——568 页、216,515,297 bytes、约 5 分钟、无 OOM；standard 11 页从 16.6 MB 降至 4.17 MB。取消路径真机通过；收尾/写 PDF 阶段禁用取消。详见 M9 节。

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
| `d563d93` | M5 EPUB 导入/阅读/CFI 状态/备份与 v4 schema；0.9.0+11 |
| `20804e8` | M5.1 真实 EPUB 图片 manifest 补全、书名回退/自动修复；0.9.1+12 |
| `2576a76` | 移除在 CI 中不稳定的标题修复 widget 测试（逻辑由 reader_epub/storage 测试与真机覆盖） |
| `82c39ee` / `84b5cb3` / `09e280a` | M6 UI 刷新、文档与 CI 证据（0.10.0+13） |
| `62d39e1` / `d6a7e45` | M6.1 缩放边界与真实文件封面（0.11.0+14） |
| `4c5ccc4` | M6.2 翻页笔迹仅在页面图片就绪后绘制；0.11.1+15 |
| `4d87f49` / `54bf97a` / `4a41085` / `21e6b8c` | M7 EPUB 选文高亮/文字批注、schema v5、CFI 锚点、备份兼容、ResizeObserver 过滤；0.12.0+16 |
| `5a97047` | M8 EPUB 定版 PDF 导出、WebView 逐页截图、PDF 封装、进度/取消、0.13.0+17 |
| `ea403d2` / `e43dfbf` | M9 导出清晰度、Dart 流式 JPEG→PDF 写入器、测试夹具修正；0.14.0+18 |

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

## M5 EPUB 阅读预览已完成

- 新包 `packages/reader_epub`：`inspectEpubFile/inspectEpubBytes` 校验 ZIP/mimetype/container/OPF，拒绝加密/DRM EPUB；提取标题、作者、语言、spine 数量与固定版式标记。`EpubReaderView` 使用 `webview_flutter` 加载受限本地页面。
- 运行时：`tool/epub_reader` 保存 foliate-js 上游 `78914ae`（MIT）所需模块与 `main.js`；用 esbuild 打成 `packages/reader_epub/assets/epub_reader/reader_bundle.js`。页面 CSP 仅允许自有脚本/样式与 blob/data 资源，书籍脚本被阻断；未添加 INTERNET 权限。
- 书籍字节通过 `FlutterBridge` 分块 base64 传入 JS，未走网络。Huawei WebView 114.0.5.302 缺少 `Object.groupBy`/`Map.groupBy`，`main.js` 已补 polyfill。
- 阅读界面：目录、上一页/下一页、进度；显示设置含 80–160% 字号、浅色/羊皮纸/深色主题；阅读状态写入 `epub_reading_states`（CFI、fraction、fontScale、theme）。重开恢复到 CFI 位置并恢复字号/主题。
- 存储 schema v4：新增 `epub_reading_states`，v1→v4 迁移；导入 EPUB 用 `.epub` 内容寻址副本，重复导入去重；删除级联清理。备份 ZIP 包含 `.epub` 文件与 EPUB 状态；旧 schema v3 备份可恢复（跳过新表）。
- 书库 `LibraryEntry.isEpub`、导入 EPUB 按钮、EPUB 行显示“已读百分比”。
- 版本 `0.9.0+11`；APK：`artifacts/PDF-Reader-0.9.0-epub-arm64.apk`，28,355,947 bytes，SHA-256 `21D1479D1928CC6E87F920A5301C872D1D791141931B40AFB73FC833F6614EC8`。

## M5.1 真实 EPUB 修复（0.9.1+12）

- 真实样本：用户 9.2 MB《回到马克思：经济学语境中的哲学话语(第4版)》EPUB（张一兵，z-library 文件名）由 Epuber 重建过 OPF：**无 `dc:title`**，且 **manifest 没有列出任何图片/样式资源**（正文仍引用 `../Images/*.png`），导致 `未命名 EPUB` 和空白图片框。
- 图片：`tool/epub_reader/main.js` 在 `view.open(file)` 后、`view.init` 前读取 ZIP 条目与 container，把 manifest 缺失的图片/CSS/字体/媒体资源（按扩展名 MIME）补进 `book.resources.manifest`；随后 foliate-js 把相对 `src` 重写成 blob URL。该修复只在内存中进行，不修改 EPUB 文件、不改 CSP、不引入网络。
- 书名：`inspectEpubFile/Bytes` 回退顺序为 OPF `dc:title` → NCX `docTitle`（清理 `_流式`/`(copy)` 等后缀）→ 清理后的文件名（去除 z-library 噪声）→ `未命名 EPUB`。样式 `回到马克思_流式(copy)` 清理为 `回到马克思`。
- 旧记录自动修复：`LibraryScreen` 加载/刷新时对 `未命名 EPUB` 的 EPUB 记录调用 inspector，再通过 `updateDocumentTitle` 写回书名；用户无需重导。真机打开后“未命名 EPUB”变为“回到马克思”。
- 版本 `0.9.1+12`；APK：`artifacts/PDF-Reader-0.9.1-epub-fix-arm64.apk`，28,422,043 bytes，SHA-256 `920657C1B82DBC53162D70D838E70D05B21F6EF5B582ADF4A836BFF8F5FCDDD2`。

## M6 UI 刷新（`0.10.0+13`）

- 代码提交：`82c39ee`（`feat(reader): refresh paper-and-ink UI`）。
- 新增 `app_theme.dart`：暖纸/墨色 ColorScheme、字体层级，以及 AppBar、Card、按钮、BottomSheet、Slider、Tooltip、SnackBar 等组件主题；`AppMotion` 统一 120–220 ms 的 ease-out 过渡并在系统要求减少动态效果时取消自定义缩放/动画时长。
- 新增 `pressable_surface.dart`：书库书卡和样本卡按下时以 120 ms 做 0.985 轻缩放，同时保留即时 ink 高亮；书卡增加进度条、格式标签、由书名首字生成的布面书封（`ExcludeSemantics` 装饰）。
- 书库：AppBar 精简为诊断与书库菜单；顶部并排「导入 PDF」/「导入 EPUB」主次按钮替代重复的 AppBar 导入图标与 FAB；书架改为 1/2/3 列响应式卡片；空状态、计数徽标和本地数据说明统一为新主题；进度条不再向无障碍标签注入数字前缀。
- PDF 阅读器 / G0 样本：工具组改为带文字的「手写笔 / 荧光笔 / 橡皮擦」分段选择；画笔按钮显示当前颜色与粗细；撤销/重做/清空保留 tooltip；底部页码栏加阅读进度条、页码胶囊与页尺寸；移除常驻的重复页面信息条，指针读数只在落笔/擦除进行中出现；AppBar 增加「PDF · 29 页」副标题与带文字的「导出」按钮。
- 画笔设置：新增实时笔触预览；画笔种类改为自定义选择块；粗细值胶囊强调；色板改为 48 dp 并保留选中环；底部「完成」改为 FilledButton；修复了首版预览时底部面板被 `Center` 撑满全屏的问题（`heightFactor: 1` + 底部 SafeArea）。
- EPUB：AppBar 增加「EPUB · 可重排版」副标题，目录/显示设置改为带文字标签按钮；目录面板新增数量徽标与末尾箭头；显示设置统一标题、数值胶囊和主题选项；底部栏加阅读进度条并统一暖纸主题。
- 版本 `0.10.0+13`；APK：`artifacts/PDF-Reader-0.10.0-ui-polish-arm64.apk`，28,553,623 bytes，SHA-256 `C7FD1B5ED4B7C2AAFE1AF43AC3ACB9D81D0C1E48D7B565DA2E483635E5EF2011`。
- 实际检查：`dart run melos analyze` 全绿；`dart format --output=none --set-exit-if-changed apps/reader/lib apps/reader/test` 通过；`dart test packages/domain packages/ink` 37 项通过；`pnpm.cmd check` 通过；`dart run tool/generate_fixtures.dart --check` 通过；`flutter build apk --release --target-platform android-arm64` 成功；`adb install -r` 覆盖安装成功，设备显示 versionName `0.10.0` / versionCode `13`。真机截图确认了书库、G0 样本、29 页 PDF 阅读器、画笔设置、EPUB 阅读器/目录/显示设置。
- CI：**run #43 全绿**（[51646885017](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51646885017)，`workflow_dispatch`，head `84b5cb3`）——Contracts 与 Dart and Flutter 两个 job 均 success；`dart run melos test` 91 tests 通过（30+7+30+6+6+12）、analyze、format、fixture check 全过。本机 Flutter widget tests 仍因缺 Visual Studio C++ 工具链、`pdfium_dart` 原生资源构建失败而未运行。
- 未执行/限制：本轮只改展示层，未重跑长时手写、导出、备份恢复和 EPUB 真机回归，不将这些旧证据重复计为 UI 刷新新增验证。

## M6.1 缩放边界与真实封面（`0.11.0+14`）

- 用户追加反馈：缩放页面时上下左右空白余量偏大，而且页面会被拖出可见范围；书库封面应保留文件自带封面。Markdown 报告见 [`docs/ui-refresh-report.md`](ui-refresh-report.md)。
- 缩放（提交 `62d39e1`）：`PageCanvas` 最小缩放由 0.5 改为 1.0（适应页面）；`_constrainPan` 用视口与缩放后页面尺寸约束平移——某轴页面小于视口时该轴居中，页面大于视口时最多平移到页边贴齐视口边。按钮、滚轮、单指拖动、双指缩放与重置共用同一约束；从 125% 缩回 100% 自动回中。新增 widget 测试 `zoom keeps the page in view and recenters at fit`（100% 再缩小不变、125% 暴力拖动被夹紧、缩回 100% pan 归零）。
- 封面（提交 `d6a7e45`）：`reader_epub` 新增 `extractEpubCoverFile/Bytes`，按 EPUB 3 `properties="cover-image"` → EPUB 2 `<meta name="cover">` → guide cover → cover 命名 manifest 项 → 第一条 spine 文档首图 → 首个栅格 manifest 图 → cover/封面文件名顺序查找；支持 `%20` href、XHTML/SVG 内嵌图和 manifest 缺图片项的真实书。PDF 由 `PdfrxDocumentHandle` 渲染第 1 页（256 px 宽）。`BookCoverStore` 以内容哈希惰性缓存到 `library/.cover-cache/<sha256>.cover`，无 DB schema 改动；文件无可用封面（如 `山中读书` EPUB 2/3 示例）回退首字占位。书库加载后后台补封面，失败不会影响打开书。
- 版本 `0.11.0+14`；APK：`artifacts/PDF-Reader-0.11.0-zoom-covers-arm64.apk`，28,553,623 bytes，SHA-256 `669116505C2594FD6CBA610C3D4A2838DEB581F72774CD79841BFA641D2C31CB`。
- 真机（MatePad Air / HarmonyOS 4.2，`adb install -r` 覆盖安装，versionName `0.11.0` / versionCode `14`，原 6 本书与阅读进度保留）：`对倒`、`西方马克思主义哲学的历史逻辑`、`历史哲学论纲`、`回到马克思` 显示真实文件封面；`山中读书` EPUB2/3 无封面示例回退占位。29 页 PDF 实测 100% → 125% → 大范围手指拖动（页边贴住视口，不再能拖出）→ 缩小回 100% 居中；100% 再点缩小仍为 100%。截图见 `artifacts/screens/after-21-library-covers.png`、`after-23-zoom-125.png`、`after-24-zoom-pan-clamped.png`、`after-25-zoom-back-100.png`、`after-26-zoom-min-100.png`。
- 本机检查：`dart run melos analyze` 全绿；`dart format --output=none --set-exit-if-changed apps/reader/lib apps/reader/test packages/reader_epub/lib packages/reader_epub/test` 通过；`dart test packages/domain packages/ink` 37 tests 通过；`flutter test packages/reader_epub/test/epub_cover_test.dart packages/reader_epub/test/epub_inspect_test.dart` 11 tests 通过；`pnpm.cmd check`、fixture check 通过。本机 app 的 Flutter widget tests 仍因缺 VS C++ 工具链无法运行。
- CI：**run #45 全绿**（[51648851467](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51648851467)，head `d6a7e45`）——Contracts 与 Dart and Flutter 均 success；`dart run melos test` **97 tests** 通过（domain 30 + ink 7 + app 31 + reader_epub 11 + reader_pdf 6 + storage 12），包含新增 1 个缩放边界测试与 5 个 EPUB 封面测试。
- 未执行/限制：没有在真机上做双指捏合边界的专项点验（双指逻辑走同一 `_constrainPan`，widget 测试在 CI 通过）；未重跑长时手写、导出、备份恢复或 EPUB 阅读整链；封面缓存不进备份（恢复后由原文件重新生成），数据库/协议版本未变。

## M6.2 翻页笔迹时序（`0.11.1+15`）

- 用户反馈：翻页时先显示笔迹，再显示页面。原因：`PageCanvas` 用 `ValueKey<int>(pageIndex)` 重建，新页图片异步加载；加载完成前 `_image == null`，但 `_PagePainter` 已经用 `controller.strokesForPage(pageIndex)` 绘制了新页保存的笔迹（以及进行中的笔迹），于是笔迹短暂悬在空白页上。
- 修复（提交 `4c5ccc4`）：`_PagePainter` 增加 `showInk: _image != null && _imagePage == widget.pageIndex`；保存笔迹与进行中笔迹都只在当前页图片可用时绘制；`shouldRepaint` 纳入该状态。重新放大渲染同一页时 `_imagePage == pageIndex`，笔迹不受影响；页面错误时不显示孤立的笔迹。仅改 `PageCanvas` 展示门控，不改坐标、笔迹 schema、持久化或导出。
- 回归测试：`apps/reader/test/reader_screen_test.dart` 新增 `page ink is revealed only when the page image is ready`，用 `Completer<ui.Image>` 手动控制 `loadPageImage`，断言图片未完成时 painter 的 `showInk == false`、`image == null`，完成加载后才 `showInk == true`。CI 中 app 测试从 31 增至 32。
- CI：**run #47 全绿**（[51803675322](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51803675322)，head `4c5ccc4`）——Contracts 与 Dart and Flutter 均 success；`dart run melos test` **98 tests** 通过（domain 30 + ink 7 + app 32 + reader_epub 11 + reader_pdf 6 + storage 12）。`main` 与 `codex/ui-polish` 均快进到 `4c5ccc4`。
- 版本 `0.11.1+15`；APK：`artifacts/PDF-Reader-0.11.1-page-ink-arm64.apk`，28,553,623 bytes，SHA-256 `2369248E898279AE227D925A198989F6DD96692B1C9BA1B3ED05F866AE81A4B1`。
- 真机：MatePad Air 上 `adb install -r` 覆盖安装成功（versionName `0.11.1` / versionCode `15`），原有 6 本书与阅读状态保留。在 G0 样本第 2 页临时关闭“仅手写笔”后画 1 条笔迹，回第 1 页再翻到第 2 页，页面正常显示且笔迹叠加；撤销后“笔迹 0”，重新打开“仅手写笔”并返回书库。该设备无 `screenrecord`，未能逐帧录屏；时序由上述可控异步 widget 测试锁定。

## M7 EPUB 选文/高亮/文字批注（`0.12.0+16`）

- 交互：长按 EPUB 正文选中文字，Flutter 浮条显示摘录及「高亮」「批注」「取消选择」；高亮使用上次颜色（默认金黄），批注打开底部编辑面板。可改 4 种高亮色、写最多 2000 字批注、删除；AppBar「批注」打开列表，显示引用与批注、按创建顺序列出，点行跳转到 CFI，点编辑图标进入同一面板。点已有高亮打开编辑面板。
- 选文锚点：iframe `selectionchange` 220ms 去抖 → `view.getCFI(index, range)` 生成 CFI range，`exactQuote` 做空白归一，前缀/后缀各 40 字符来自选区前后的文本；同时取 `book.sections[index].id` 作为 `spineHref`。只存语义锚点，不存屏幕坐标。没有用 exactQuote/prefix/suffix 做重解析后的自动核对或“待关联”状态（见已知问题）。
- 数据：schemaVersion **v5** 新增 `epub_text_annotations`（id、document_version_id FK cascade、spine_href、cfi_range、exact_quote、prefix、suffix、color_argb、note、revision、created_at、updated_at）。`LibraryRepository` 新增 `epubTextAnnotationsFor` / `addEpubTextAnnotation` / `updateEpubTextAnnotation` / `deleteEpubTextAnnotation`；同一版本同一 cfiRange 拒绝重复；update 只允许改颜色与批注并 `revision+1`；随文档级联删除。迁移 `from < 5` 建表。
- 备份：`restoreBackup` 现在接受 schema 3/4/5；attached schema ≥4 合并阅读状态，≥5 合并 `epub_text_annotations`；旧 v3/v4 备份仍可恢复（v4 备份不会带文字批注）。已补新版备份、v4 旧备份、v1→v5 迁移与 CRUD 测试。
- JS 运行时（`tool/epub_reader/main.js` → `reader_bundle.js`）：`Overlayer.highlight` 画 SVG 高亮；`create-overlay` 时按本页 index 重加已保存批注，`draw-annotation` 回调画高亮，`show-annotation` 发 `annotationTap`。新增 `window.epubApp.addAnnotation/updateAnnotation/removeAnnotation/clearSelection/goToCfi`；`configure` 接收已有批注（id/cfi/colorArgb）。翻页/跳转/改字号/改主题会清选区；`ResizeObserver loop …` 这类 Chromium 良性全局警告不再走错误横幅（曾导致“无法显示 EPUB”假报错，实际高亮已画出）。CSP/权限未放宽。
- Flutter：`EpubReaderView` 增 `initialAnnotations`、`onSelection`、`onSelectionCleared`、`onAnnotationTap` 与方法桥；`EpubReaderScreen` 先载入批注再创建 WebView（批注重开即画），完成后显示批注条/列表/编辑面板。`EpubReaderSelection` / `EpubReaderAnnotation` 为纯数据桥模型。
- CI：**run #53 全绿**（[51811609177](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51811609177)，head `21e6b8c`）：Contracts 与 Dart and Flutter 均 success；`dart run melos test` **102 tests** 通过（domain 30 + ink 7 + app 32 + reader_epub 13 + reader_pdf 6 + storage 14）。
- 真机（MatePad Air，0.12.0+16 debug；release 安装后 6 本书保留）：
  - 示例 EPUB 3：长按选文 → 浮条 → 高亮成功并可重开恢复；「批注」输入 `m7note` → 列表显示 1 条 → 重开画回；改草绿色 → 黄色变绿；点高亮能打开含 `m7note` 的编辑面板；从第 3 章 100% 打开列表点行跳回第二章 68%；字号 100%→125% 后高亮随文字移动到新换行处；恢复 100%、删除测试批注后列表 0 条。
  - 真实《回到马克思》"第四版序言 0%"：选文后「高亮」成功；退出重开该页高亮仍在（黄色像素位置一致）；随后删除，无残留。
  - 0.11.1→0.12.0 覆盖安装后书库 6 本与阅读状态保留（v4→v5 迁移生效）。设备无 `screenrecord`；选区手柄拖动与跨页长选文未专项验证。
- 版本 `0.12.0+16`；APK：`artifacts/PDF-Reader-0.12.0-epub-annotations-arm64.apk`，28,817,335 bytes，SHA-256 `F3F4A40ECD49968DF9A04D3FE33331AAF95F0644575446CAB2BCE76F7DC61C36`。

## M8 EPUB 定版 PDF 与手写（`0.13.0+17`）

- 入口：EPUB 阅读器 AppBar 新增「导出」。确认框说明图像型 PDF 与当前字号/主题，提供「当前章节」或「整本书」；导出中显示进度遮罩（已生成 N 页、百分比）与「取消生成」，禁用其他 AppBar 操作并用 `PopScope` 阻止误返回。成功/失败/取消结束后恢复原 CFI、fraction 与 chapter 标签并重新排队保存，不把逐页导出浏览位置写进 `epub_reading_states`。
- 管线：`window.epubApp.beginPdfExport(scope)` 保存原 CFI 并跳到当前 spine section（或第一个 linear section）的起始页；每页发 `pdfExportPage`，Dart 截图后调 `advancePdfExport()` → JS `view.next()` → 继续发页或 `pdfExportDone`；最后 `finishPdfExport()` 回到原 CFI 并发 `pdfExportRestored`。整本用 `renderer.atEnd` 判结束；当前章节在 `view.next()` 跨 section 时结束（按 spine section，不按 TOC 层级合并）。JS 只负责导航/位置，不把文字重排成新 HTML，也不生成文字层。
- Flutter：`EpubReaderView` 新增 `EpubPdfExportPage`、`onPdfExportPage/Done/Restored`、`beginPdfExport(scope)/advancePdfExport/finishPdfExport`；`EpubReaderScreen` 用事件队列 + 30 秒超时驱动逐页流程，导出时忽略 relocate 回调，结束后恢复 `_cfi/_fraction/_tocLabel`。失败给 `E_EPUB_EXPORT`，并尽力恢复原读者位置。
- Android：`webview_flutter_android 4.14.1` 提供 `AndroidWebViewController.webViewIdentifier`；`MainActivity` 的 `com.ggmu2006.pdfreader/epub_print` 通道按 id 通过 `WebViewFlutterAndroidExternalApi.getWebView(engine, id)` 取原生 WebView（未使用 `addJavascriptInterface`）。`WebViewPageCapture` 先切 `LAYER_TYPE_SOFTWARE`，`postDelayed(120ms)` 后用 `View.draw(Canvas)` 读 1840×2575 图并压 JPEG（质量 86）；`WebViewPdfWriter` 在后台线程用 `android.graphics.pdf.PdfDocument` 写 595×round(595·h/w)=833 pt 页面。未走 `PrintDocumentAdapter`（其 Layout/WriteResultCallback 构造器在 SDK 中包内可见，公开路径只有系统打印 UI）。
- 首个真机结果发现首张捕获空白，原因是 `goTo` 后的新页还没有在软件层绘制；改为切 software 后延 120 ms 再 draw，复测三章从第 1 页就有正文。成功路径用 `readPdfPageGeometries` 读几何再 `LibraryRepository.importPdf`；新增文档标题为 `书名（手写版）` 或 `书名 · 章节（手写版）`。临时 JPEG/PDF 在 app cache 的导出目录，finally 清理；无 schema 变更（仍 v5），无新权限/CSP 变更。
- 测试：`packages/reader_epub/test/epub_pdf_export_test.dart` 增加 `EpubPdfExportPage` bridge 模型测试；CI run #55 共 103 tests（reader_epub 13→14），Contracts 与 Dart and Flutter 均 success。
- 真机（MatePad Air / HarmonyOS 4.2 / Huawei WebView 114，debug 与 release）：
  - 示例 EPUB3：整本 3 页（第一章/第二章/第三章）；release 0.13.0+17 复跑整本 3 页，成功框「已生成手写版 PDF」→ 回书库 7 本；打开新 PDF 的第 1 页为第一章正文；关闭「仅手写笔」后手指画 1 条，笔迹计数 1。原 EPUB 仍显示已读 68%；删除测试 PDF 后书库回 6 本。
  - 真实《回到马克思》：当前章节「第四版序言」1 页，正文与彩色标题正确；「第三版序言」11 页（首尾页正文正确；pypdf 读 11 页、595×833 pt、每页 1 张 1840×2575 图；文件 16,572,674 bytes）；「版权信息」文字 section 1 页、下一页图片 section（马克思像/故居）1 页，图片保留；图片 section 的 TOC 高亮名仍沿用「版权信息」。以上导出均随后删除，最终书库 6 本、回到马克思恢复到第四版序言 0%、EPUB3 示例 68%。
- 手写导出闭环（release 0.13.0+17）：示例整本生成 3 页 PDF → 关闭「仅手写笔」写 1 条（笔迹 1）→ AppBar「导出带笔记 PDF」→ 系统保存到下载目录 → snackbar「带笔记 PDF 已导出」。输出 735,772 bytes；pypdf 读 3 页（595×833 pt）；pypdfium2 渲染第 1 页可见刚画的黑色笔迹。随后删除生成 PDF 与导出文件，最终 6 本书、EPUB3 68%、回到马克思第四版序言 0%。
- 证据边界：取消按钮/失败恢复已实现但未做真机命中专项；未做整本真实 9.2 MB 书（页数/耗时/内存未知）；图像型 PDF 不可选字/搜索，不能替代文字型导出。详见 ADR-0011。
- 版本 `0.13.0+17`；APK：`artifacts/PDF-Reader-0.13.0-epub-pdf-arm64.apk`，28,834,235 bytes，SHA-256 `8190967BAFDFF634EE6D8EBB700AA7B0CABF7E457A36FF303009271B562E66CF`；`aapt2` versionCode 17 / versionName 0.13.0，`adb install -r` 覆盖 0.12.0+16 后 6 本书与状态保留。

## M9 EPUB 定版 PDF 清晰度与大书可靠性（`0.14.0+18`）

- 清晰度：导出确认框新增「标准 / 高清」ChoiceChip，默认为标准（`maxWidth=1240`、JPEG 80）；高清用 WebView 原始宽度、JPEG 86。选项与「当前章节 / 整本书」一起提交；成功文案显示「（标准清晰度）/（高清清晰度）」。重新打开阅读器回到标准默认。
- 截图降采样：`captureWebView` 增加 `maxWidth`，`WebViewPageCapture` 按输出宽高直接建 Bitmap，`Canvas.scale` 后 `webView.draw`；保留软件层 + `postDelayed(120ms)` 防空白首帧。PDF MediaBox 宽 595 pt、高按截图像素宽高比取整：竖屏 595×833（标准图 1240×1735），横屏 595×343（高清图 2800×1615）。
- 写入器：删除 Kotlin `WebViewPdfWriter`（原 `android.graphics.pdf.PdfDocument`）及 `writePdfFromImages` 通道分支；`packages/reader_pdf/lib/src/pdf_image_writer.dart` 新增 `writeJpegPagesPdf`，以 PDF 1.4 顺序写 Catalog/Pages + 每页 contents + DCTDecode JPEG XObject + xref/trailer；每次只把一页 JPEG 读入内存（JPEG 宽高从 SOF 读取），最后 `readPdfPageGeometries` 解析并 `importPdf`。这是纯 Dart 实现，`reader_pdf` 测试可直接校验。
- 收尾与取消：`_exportFinalizing` 在页面循环结束后、恢复 CFI 与写 PDF 阶段禁用取消按钮（显示「正在完成 PDF…」）；finish 后再检查一次 `_exportCancelRequested`。此前 0.13.0+17 release 的 11 页取消测试通过：开始后约 500ms 点「取消生成」→「已取消导出」、回到第三版序言 0%，书库未新增文档，成功竞态产生的那份 PDF 已删除。
- 测试：新增 `packages/reader_pdf/test/pdf_image_writer_test.dart` 3 个测试：4×3 JPEG 写 2 页可被 dart_mupdf 读为 595×446 几何；空图片列表拒绝且不创建文件；非 JPEG 抛异常并删除残缺 PDF。CI run #59 共 **106 tests**（domain 30 + ink 7 + app 32 + reader_epub 14 + reader_pdf 9 + storage 14）。
- 真机（MatePad Air / HarmonyOS 4.2 / Huawei WebView 114）：
  - 清晰度/体积：竖屏「第三版序言」11 页标准：4,173,733 bytes（旧高清 16,572,674，约 −75%），1240×1735 每页，595×833；放大可读。横屏选高清导 1 页：119,561 bytes、2800×1615、595×343；标准/高清选择均进入 `quality=` 日志。
  - 整本真实书：9.2 MB《回到马克思》standard 整本导出成功，**568 页**；解码后 PDF 216,515,297 bytes；pypdf 与 pypdfium2 均读 568 页；抽查第 1/2/101/284/568 页 MediaBox 595×833 且渲染非空白；约 5 分钟（22:00:18 截图已 43 页，22:05:11 完成），期间无 OOM/崩溃。完成后成功框显示「《回到马克思（手写版）》…568 页（标准清晰度）」。
  - 新写入器手写闭环：打开 standard 3 页 PDF（原 94,614 bytes，PDFium 可读）；关闭仅手写笔画 1 条（首次 450ms 快速 swipe 未计，800ms 成功）；「导出带笔记 PDF」保存 97,036 bytes，page1 content 从 31 → 16,620 bytes，pypdfium2 渲染可见黑色笔迹。导出文件与测试 PDF 均删除。
  - release 0.14.0+18 冒烟：覆盖安装后 6 本书与状态保留；示例 EPUB3 standard 整本 3 页成功；原进度保持 68%；删除测试 PDF 后 6 本。最终清理：书库 6 本、EPUB3 68%、回到马克思第四版序言 0%、自动旋转设置恢复为 1。
- 证据边界：没有失败注入测试/UI 级失败回放；没有采集峰值内存（只证明 568 页未 OOM）；没有对真实书多页手写导出做验收；图像型 PDF 仍不可选字/搜索，来源关联/导出设置元数据未做。详见 ADR-0011。
- 版本 `0.14.0+18`；APK：`artifacts/PDF-Reader-0.14.0-epub-pdf-quality-arm64.apk`，28,834,235 bytes，SHA-256 `BA600C0B313DBA98C752C6BE9585D17F8C7E638337C9A3DC1A5D6AEDF070D107`；`aapt2` versionCode 18 / versionName 0.14.0。

## 证据

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 全 workspace 分析 | `dart run melos analyze` | 6 包零问题（--fatal-infos --fatal-warnings） |
| M3 CI | `dart run melos test` | **通过**：[run #30](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/47365718111)，75 tests（domain 30 + ink 7 + app 24 + reader_pdf 6 + storage 8） |
| M4 真机缩放 | 29 页文档 + ADB 手指 | 右上角放大到 125% 后重置回 100%；125% 下书写并复位，笔迹位置对齐且强杀重开后仍在（20 条）；蓝笔预设绘制可见、强杀重开后保留；首次打开固定 100% |
| M4 CI | `dart run melos test` | **通过**：[run #35](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51626858932)，80 tests（domain 30 + ink 7 + app 29 + reader_pdf 6 + storage 8） |
| M4.1 画笔设置真机 | 29 页文档 + ADB 手指 | 底部面板显示画笔种类/粗细/颜色（无额外参数）；选铅笔+蓝色+9.0 pt 后绘制可见（笔迹 46→47）；0.8.0+10 安装成功 |
| M5 CI | `dart run melos test` | **通过**：[run #37](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51632664615)，88 tests（domain 30 + ink 7 + app 30 + reader_epub 4 + reader_pdf 6 + storage 11） |
| M5.1 CI | `dart run melos test` | **通过**：[run #41](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51641018653)，91 tests（domain 30 + ink 7 + app 30 + reader_epub 6 + reader_pdf 6 + storage 12） |
| M6.2 CI | `dart run melos test` | **通过**：[run #47](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51803675322)，98 tests（domain 30 + ink 7 + app 32 + reader_epub 11 + reader_pdf 6 + storage 12）；新增翻页笔迹时序 widget 测试 |
| M6.2 真机翻页 | G0 样本 / 0.11.1+15 | 临时在第 2 页画 1 条笔迹，回第 1 页再翻回第 2 页：页面与笔迹正常叠加；撤销后笔迹 0；恢复“仅手写笔”设置；系统无 screenrecord，逐帧时序由 widget 测试覆盖 |
| M7 CI | `dart run melos test` | **通过**：[run #53](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51811609177)，102 tests（domain 30 + ink 7 + app 32 + reader_epub 13 + reader_pdf 6 + storage 14）；新增 EPUB 批注 CRUD、备份 v5/v4、v1→v5 迁移、2 个桥模型测试 |
| M8 CI | `dart run melos test` | **通过**：[run #55](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51899666426)，head `5a97047`；103 tests（domain 30 + ink 7 + app 32 + reader_epub 14 + reader_pdf 6 + storage 14）；新增 EPUB 定版 PDF page bridge 模型测试 |
| M9 CI | `dart run melos test` | **通过**：[run #59](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51959567207)，head `e43dfbf`；106 tests（domain 30 + ink 7 + app 32 + reader_epub 14 + reader_pdf 9 + storage 14）；新增 3 个 JPEG 页 PDF 写入器测试 |
| M7 真机（EPUB 3） | MatePad Air / 0.12.0+16 | 选文 → 高亮 → 批注 `m7note` → 列表 → 重开/改色/点高亮/跳转/125% 字号重排/删除；详情见 M7 节 |
| M8 真机（EPUB 3，release） | MatePad Air / 0.13.0+17 | 从 68% 整本导出 3 页 → 书库新增《山中读书：EPUB 3 示例（手写版）》→ 页面正文正确 → 关闭仅手写笔画 1 条；原 EPUB 进度 68% 保持，删除后书库 6 本 |
| M8 真机（真实书，debug） | 《回到马克思》/ Huawei WebView 114 | 第四版序言 1 页；第三版序言 11 页（pypdf 11 页、每页 1 图 1840×2575、16,572,674 bytes）；版权文字页和下一页马克思像/故居图片页正确导出；最终清理回 6 本书、原书回第四版序言 0% |
| M8 手写导出闭环 | 0.13.0+17 release / 3 页示例 | 生成 PDF 写 1 条 → 导出带笔记 PDF 到 Downloads（735,772 bytes）；pypdf 3 页、595×833；pypdfium2 第 1 页渲染可见笔迹；随后删除测试 PDF 与下载文件，书库 6 本 |
| M8 证据边界 | 日志 + pypdf + 截图 | 取消/失败路径、整本真实大书未真机专项；PDF 为图像型，文字不可选/搜索 |
| M9 真机清晰度 | debug 0.14.0+18 / MatePad Air | 标准 11 页 4,173,733 bytes（旧高清 16,572,674）；图像 1240×1735、框 595×833；高清 1 页 119,561 bytes、2800×1615、595×343 |
| M9 真机整本 | 9.2 MB《回到马克思》/ standard 0.14.0+18 debug | 568 页、216,515,297 bytes、约 5 分钟、无 OOM；pypdf 与 pypdfium2 均 568 页；抽查 1/2/101/284/568 页非空白；成功框显示 568 页标准清晰度 |
| M9 手写导出 | standard 3 页 / 0.14.0+18 debug | 1 条笔迹后导出 97,036 bytes（原 94,614）；page1 content 31→16,620 bytes；pypdfium2 可见笔迹；随后删除测试 PDF 与文件 |
| M9 取消 | 0.13.0+17 release / 第三版序言 11 页 | 开始约 500ms 点取消 →「已取消导出」、第三版序言 0%、无新文档；竞态产生的成功 PDF 已删除 |
| M9 release 冒烟 | 0.14.0+18 release / EPUB3 | 安装覆盖保留 6 本书；示例 standard 整本 3 页成功；原进度 68% 保持；清理回 6 本 |
| M7 真机（真实书） | 《回到马克思》第四版序言 | 选文 → 高亮 → 退出重开高亮仍在 → 删除；无残留 |
| M5.1 真机真实书 | 9.2 MB《回到马克思》EPUB | 打开版权信息图片页：马克思像、特里尔故居照片正常显示（图片 blob URL，naturalWidth>0）；书库/阅读页书名显示“回到马克思”（原“未命名 EPUB”自动修复）；0.9.1+12 release 安装后复验通过 |
| M5 真机 EPUB2 | HarmonyOS / Huawei WebView 114.0.5.302 | 导入“山中读书：EPUB 2 示例”；打开显示中文正文；下一页→第二章 68%；目录 3 项，跳第三章 100%；字号 120%、羊皮纸主题生效；返回后库显示 100%，重开恢复第三章/100%/120%/羊皮纸 |
| M5 真机 EPUB3 | 同上 | 导入“山中读书：EPUB 3 示例”；打开章节；目录 3 项，跳第二章 68% |
| M5 备份 | 真机 ZIP + 离线检查 | 43,976,749 bytes、manifest schemaVersion 4；ZIP 含 2 个 `.epub`、`epub_reading_states` 2 行（EPUB2 sepia 120%、EPUB3 light 100%） |
| M5 备份→删除→恢复 | 真机 | 删除 EPUB3 后书库仅剩 EPUB2；恢复最新备份后 EPUB3 回来且库行显示“已读 68%” |
| 用户人工验收 | 2026-12-25 对话 | M-Pencil 在导入 PDF 上书写/导出、真机双指缩放拖动：通过（用户确认，无 agent 日志） |
| 导出真机 | 29 页 / 7 条手指笔迹 | 输出 887,180 bytes，`%PDF-1.7`；`pypdf` 读 29 页且第 8 页文字可提取；`pypdfium2` 渲染可见笔迹；无 crash |
| 备份→删除→恢复 | 真机 + 备份库检查 | 备份 43,788,458 bytes（DB + 2 PDF + manifest）；删除 29 页文档后书库只剩 469 页；恢复后两本回来，第 8 页 1 条笔迹恢复 |
| 几何/UserUnit | 纯 Dart 解析 fixture + 最小 `/UserUnit 2` PDF | 3 页 MediaBox/旋转/显示尺寸、UserUnit=2 通过 |
| v1→v4 迁移 | 手工 v1 SQLite → schema v4 | 测试通过；真机旧 v3 库升级到 `user_version=4`，新增 `epub_reading_states` |
| APK | `flutter build apk --release --target-platform android-arm64` | 0.4.0+6 成功；含 `libpdfium.so`/`libsqlite3.so` |
| M1 真机 | 用户手测 0.2.0+3 | “测试过，没问题”（无逐项日志） |
| M0 真机 | 0.1.0+1 / 0.1.1+2 | 跟手、压感、无误触翻页、笔迹原位；3 页几何含 90° 一致 |
| M2 真机（agent，2026-12-04） | MatePad Air / adb | 29 页 M1 文档懒抽取 29 条几何并保存；打开第 7 页；2 条手指笔迹；翻到第 8 页；退出重开恢复第 8 页；469 页文档打开第 20 页；均无 crash |
| 笔迹落盘 | 真机 + SQLite 检查 | 第 8 页 1 条笔迹；强杀重开后仍为第 8 页、笔迹 1 条；`user_version=3` |

## 已知问题

1. 导入 PDF 笔迹持久化已实现并做了“画一笔→强杀→重开”真机验证；但橡皮/清空/撤销/重做的逐项落库只做了单元/回调测试，尚未在真机上逐项点验。
2. M-Pencil 在导入 PDF 上的书写/导出已由用户人工验收通过（2026-12-25 对话）；30 分钟长时/延迟记录仍未做。
3. UserUnit≠1 只存储并拒绝手写；纯 Dart 解析器对异常 PDF/加密 PDF 的覆盖有限。
4. PDF 单页视图已有放大/平移；双页、连续滚动、469 页文档逐页几何校验/翻页体验仍需优化。
5. 导出目前只验证了 29 页文档；大文档/高亮/压力宽度的视觉精修、进度/取消和失败恢复尚未做。
6. 缩放：按钮、125% 书写与**用户真机双指验收已通过**；鼠标滚轮未真机验证。`仅手写笔` 关闭时单指用于书写，不支持捏合/拖动（仍可用按钮）。打开后 800ms 内的缩放手势会被忽略。
7. 画笔设置只在运行时生效（笔型/颜色/粗细重启回默认钢笔 1.8pt 黑）；笔型只以透明度权重区分，无真正笔触纹理或压感曲线；高亮笔可调粗细/颜色但仍是同一种高亮语义。
8. schemaVersion=5 的 EPUB 备份（含阅读状态与文字批注）由 storage 测试覆盖，v3/v4 旧备份仍可恢复；M5 时真机检查过 schema v4 备份，M7 后未重做真机备份/恢复。恢复仍是**合并**语义，尚未做“备份→清空→全量恢复”或迁移失败回滚演练。
9. M0 的 30 分钟长时手写/延迟记录仍未做；本机 Windows 缺 VS C++ 工具链，Flutter 测试在 CI 运行；无 AI、Windows 客户端和浏览器插件。
10. EPUB 已具备只读、选文高亮与文字批注（M7）、图像型定版 PDF 导出与手写复用（M8）；仍未做 EPUB 搜索、书签、脚注、固定版式 EPUB、文字型可搜索导出；自制 EPUB 2/3 与真实 9.2MB《回到马克思》已测；“书籍内脚本被 CSP 阻断”按 foliate-js 建议实现，未用恶意样本验证。M7 只存了 exactQuote/prefix/suffix，尚未在 CFI 解析后用它们做原文核对或“待关联”提示。
11. EPUB 阅读状态每次 relocate 保存（未节流）；WebView 的正文选择/链接跳转/缩放实际体验和 469 页 PDF 导出仍需后续测试。
12. EPUB manifest 补全目前只按扩展名补图片/CSS/字体/音视频资源；极端损坏的 OPF、未在 ZIP 内存在的引用或加密字体仍可能失败。书名自动修复只针对占位标题“未命名 EPUB”，不会覆盖用户已有正常书名。
13. M6.2 翻页时“笔迹先于页面”的修复由可控异步 widget 测试锁定绘制顺序；真机只复验了常规翻页显示，设备无 `screenrecord`，未做逐帧录屏证据。翻页图片尚未预加载，图片就绪前显示加载指示且不显示笔迹。
14. M7 选区来自系统长按长词/单字（如“条”“着”），通过系统选区手柄扩大选区、跨页长选文、批注列表的搜索/排序、导出批注尚未做；批注的编辑/删除没有撤销；批注表不含 tombstone/同步修订冲突处理。
15. M8/M9 的定版 PDF 是逐页图像：文字不可选/搜索，保留当前字号/主题（深色主题也会输出深色底），按屏幕分辨率截图；标准清晰度把 11 页真书从 16.6 MB 降到 4.17 MB，但重导高清才可恢复细节。整本 9.2 MB 真书 568 页已导出（216.5 MB，约 5 分钟，无 OOM），但未采集峰值内存；没有失败注入/UI 级失败回放；3 页示例的手写→带笔记 PDF 短链通过，真实书/多页手写导出未验收；取消在 0.13.0+17 通过，M9 只加收尾禁用态；按 spine section 取当前章节（不按 TOC 层级合并），未做页码/TOC 范围选择、来源关联或导出设置/引擎版本记录。

## 下一项最小任务

1. M9 已落地清晰度选项、Dart 流式 PDF 写入和整本 568 页实测；下一步补文字型可搜索 PDF、来源关联/设置元数据、失败注入与峰值内存、按页码或 TOC 选范围，并对真实书/多页手写导出做验收。之后继续 M7 遗留的选区手柄/跨页选文/批注搜索排序导出，以及搜索、脚注、固定版式 EPUB。
2. 补导出进度/取消、大文档（469 页）与失败恢复；再补“清空书库→全量恢复”和迁移回滚。
3. 长时 M-Pencil 记录、橡皮/清空/撤销逐项真机点验；优化大文档按页懒校验/懒抽取。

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

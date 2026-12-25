# PDF Reader UI 刷新报告

日期：2026-12-25  
UI 刷新版本：`0.11.0+14`（versionCode 14；后续追加修复 `0.11.1+15` 见第 9 节）<br>
分支：`codex/ui-polish`  
设备：HUAWEI MatePad Air（DBY2-W00），HarmonyOS 4.2 / Android API 31，1840×2800，120 Hz

## 1. 结果摘要

本轮用已安装的 `emil-design-eng` 与 `apple-design` skill 完成了两轮 UI 工作：

1. **M6 UI 刷新（0.10.0+13）**：暖纸/墨色主题；书库改为书卡与真实封面；PDF/EPUB 阅读器工具栏、底部页码条、画笔设置面板与目录/显示设置重新排版；补上按下反馈、减少动效适配与无障碍修正。
2. **M6.1 缩放与封面修复（0.11.0+14）**：按用户追加反馈，把页面缩放改为有边界的“笔记应用式”行为，并让书库优先显示文件自带封面。

最终 APK：[PDF-Reader-0.11.0-zoom-covers-arm64.apk](../../artifacts/PDF-Reader-0.11.0-zoom-covers-arm64.apk)  
大小：28,553,623 bytes  
SHA-256：`669116505C2594FD6CBA610C3D4A2838DEB581F72774CD79841BFA641D2C31CB`  
CI：**run #45 全绿**，97 tests（见第 5 节）  
未改：PDF 坐标/笔迹 schema、数据库迁移、导出、EPUB CSP/CFI runtime。

![最终书库：真实文件封面](<../../artifacts/screens/after-21-library-covers.png>)

## 2. M6 UI 刷新

### 2.1 主题与设计基线

- 新增 `apps/reader/lib/src/app_theme.dart`：暖纸（`#F6F1E8`）作底、墨色文字、深青作主操作色、赤陶色用于阅读进度和小面积强调。
- 统一 `ColorScheme`、字号层级、AppBar、Card、FilledButton/OutlinedButton、BottomSheet、Dialog、Slider、Tooltip、SnackBar、PopupMenu 的主题。
- 字体仍用系统字体，不额外打包字库；大标题收紧字距/行高，正文提高行高；数字标签使用等宽数字。
- `AppMotion` 统一 120–220 ms 的 ease-out；按下缩放、选中态等自定义动画会尊重系统“减少动态效果”，此时取消缩放动画时长，保留颜色反馈。
- 新增 `apps/reader/lib/src/pressable_surface.dart`：书卡和样本卡按下时 120 ms 内缩放到 0.985，松开恢复；InkWell 仍提供即时触摸高亮。

### 2.2 书库

- AppBar 只保留“G0 诊断与报告”和书库菜单；删掉顶部重复的两个导入图标与底部 FAB。
- 顶部统一为并排的「导入 PDF」主按钮和「导入 EPUB」次按钮，宽度不足时可换行。
- 书架按 1 / 2 / 3 列响应式卡片布局；每张卡包含封面、书名（最多两行）、格式/阅读状态/日期、阅读进度条和文档操作菜单。
- 数量徽标、空状态、错误状态、启动错误提示都统一到新主题；底部的技术性版权说明改为一句“本地优先 · 离线可用 · 阅读进度与笔迹自动保存”。
- 阅读进度条与页码进度条用 `ExcludeSemantics` 包裹，避免无障碍朗读被“0, / 68, / 31”这样的装饰数字打断。
- 没有可用封面的文件保留由书名首字生成的布面占位（例如两个无封面图的 `山中读书` 示例）。

### 2.3 PDF 阅读器与 G0 样本

- 三个手写工具从 icon-only 改为带文字的「手写笔 / 荧光笔 / 橡皮擦」分段选择组，选中项有浅色底与细小阴影。
- 「画笔」按钮直接显示当前颜色圆点与粗细值；保留 `画笔设置` 无障碍提示。撤销/重做/清空仍为图标按钮，保留 tooltip。
- AppBar 的导入 PDF 阅读页显示「标题 + PDF · N 页」双行标题；导出入口从图标改为带「导出」文字的按钮，tooltip 仍是“导出带笔记 PDF”。
- 底部页码条：进度线（赤陶色）+ 页码胶囊 `9 / 29` + 页尺寸；适配底部安全区。
- 移除原本常驻页面底部的重复尺寸信息条；指针读数只在落笔或擦除进行中临时显示，松手后隐藏。
- 页面/画布背景换成更柔和的暖色；缩放面板改为圆角浮层，按钮保持 48 dp 触控区。

![G0 样本阅读器](<../../artifacts/screens/after-02-sample-reader.png>)

### 2.4 画笔设置面板

- 头部显示当前工具与一句说明；增加实时笔触预览（当前颜色、粗细与笔型透明度）。
- 4 种笔型改为自定义选择块，选中后带勾与主色底；宽度值放在胶囊中。
- 8 个颜色点升级为 48 dp，带选中环与勾；`Tooltip` 的“黑色…紫色”名称与语义标签保留。
- 「完成」由 OutlinedButton 改为全宽 FilledButton。
- 修复首版中因 `Center` 撑满可用高度导致底部面板全屏的问题：`Center(heightFactor: 1)` 包在 `SafeArea(top:false)` 中；关闭动画 200 ms 比打开 280 ms 更快。

![画笔设置面板](<../../artifacts/screens/after-13-brush-sheet-fixed.png>)

### 2.5 EPUB 阅读器

- AppBar 增加「EPUB · 可重排版」副标题；目录与显示设置从图标改为带「目录」「显示」文字的按钮。
- 目录面板：数量徽标（63 项）、带层级的章节列表、右侧可点击箭头与关闭按钮。
- 显示设置：字号百分比胶囊、统一 Slider、带描边的主题 ChoiceChip、FilledButton「完成」。
- 底部栏与 PDF 阅读器一致：安全区 + 阅读进度线 + 上一页/下一页；中间保留章节名与百分比。
- 加载遮罩和错误提示跟随新的纸张底色与圆角样式。

![EPUB 阅读器](<../../artifacts/screens/after-05-epub-reader.png>)

## 3. 缩放修复（M6.1）

### 改动前

- 最小缩放到 50%，缩小后页面四周留下很大空白。
- `pan` 只有几何计算，没有边界约束；页面可以被拖出视口，缩回 100% 时也会停在偏到一边的位置。

### 改动后

- 最小缩放是 **1.0（适应页面）**，最大仍为 5.0；100% 再按缩小不变。
- 每个轴的平移范围：

  ```
  maxPan = max(0, (页面尺寸 × zoom - 视口尺寸) / 2)
  pan = clamp(pan, -maxPan, maxPan)
  ```

  - 页面的某个轴小于视口时，该轴自动居中（`pan = 0`）。
  - 页面大于视口时，最多平移到页边与视口边贴齐，不能露出页面以外的空白，也不能把页面拖走。
  - 按钮 `+/-`、鼠标滚轮、单指拖动、双指缩放以焦点缩放、适应页面重置全部走同一约束。
- 从 125% 缩回 100% 时，页面自动回到视口中心。
- 计算留在 `PageCanvas` 的内部状态中，不改 `PageFit` 的坐标合同，不改 PDF 用户坐标、笔迹、导出或持久化。

| 100% 适应页面 | 125%（按钮放大） |
| --- | --- |
| ![100% 基线](<../../artifacts/screens/after-22-zoom-baseline.png>) | ![125%](<../../artifacts/screens/after-23-zoom-125.png>) |

| 125% 向页外大范围拖动：页面贴住视口边缘，没有空白把页面带走 | 缩回 100%：自动居中 |
| --- | --- |
| ![拖到边界](<../../artifacts/screens/after-24-zoom-pan-clamped.png>) | ![回到 100%](<../../artifacts/screens/after-25-zoom-back-100.png>) |

真机实测：29 页 PDF → 100% → 125% → 向页外拖动 → 仍在视野内 → 缩小回 100% 居中 → 100% 再按缩小仍为 100%。  
新增 widget 测试 `zoom keeps the page in view and recenters at fit`；CI 通过。

## 4. 真实文件封面（M6.1）

### 4.1 来源

- **PDF**：用现有 `PdfrxDocumentHandle.openFile` 打开，渲染第 1 页为 256 px 宽 PNG（首个页面就是 PDF 的封面/首页）。
- **EPUB**：`packages/reader_epub/lib/src/epub_cover.dart` 的 `extractEpubCoverFile/Bytes` 只读 ZIP，不改原书。查找优先级：
  1. EPUB 3 manifest `properties="cover-image"`；
  2. EPUB 2 `<meta name="cover" content="id">` 指向的 manifest 项；
  3. `<guide><reference type="cover">`（若指向 XHTML，继续找其中首张图）；
  4. manifest 中 id/href 含 `cover` 或 `封面` 的栅格图片；
  5. 第一条 spine 文档里的首张图（兼容 OPF manifest 缺图片项的真实书）；
  6. 首个栅格 manifest 图片；
  7. 归档内文件名含 `cover` / `封面` 的栅格图片。
- 支持 URL 编码的 href（如 `Cover%20Art.png`）、`../` 相对路径、XHTML/SVG 中的 `<img>` / `<image>`，只接受 JPEG/PNG/WebP/GIF/BMP 并校验魔数。
- 真实《回到马克思》的 OPF 缺少图片 manifest 项，仍通过封面页/首条 spine 找到内置封面并显示；这是“优先保留文件封面”的关键场景。

### 4.2 缓存与回退

- `apps/reader/lib/src/book_cover_store.dart`：以 `sha256` 为键，把结果写到
  `library/.cover-cache/<sha256>.cover`（应用私有文档目录内，隐藏子目录）。
- **没有数据库 schema 改动**，没有新设置项，不改导入格式；封面是纯粹的派生缓存，可删可重建。
- 原文件缺失、无可用封面、损坏或解码失败时返回 null，保留原来的首字布面占位；不会影响图书打开或编辑。
- 备份 ZIP 只包含数据库和 `.pdf/.epub`，不包含封面缓存；恢复后可自动重新生成。
- 书库加载完成后在后台逐个补齐；先显示首字占位，真实封面就绪后替换。实际用到 `Image.file(cacheWidth: 280)`，避免按原图尺寸解码。

### 4.3 真机结果

- 真实封面显示成功：`对倒`、`西方马克思主义哲学的历史逻辑`、`历史哲学论纲`、`回到马克思`。
- 无内嵌封面示例：`山中读书：EPUB 2 示例`、`山中读书：EPUB 3 示例` 继续显示首字占位（预期回退）。
- 覆盖安装 `0.11.0+14` 后原 6 本书与阅读进度保留，封面已在书库中直接出现。

![书库真实封面](<../../artifacts/screens/after-21-library-covers.png>)

近看《回到马克思》封面缩略图：

![回到马克思封面近看](<../../artifacts/screens/after-21-cover-detail.png>)

## 5. 验证

### 5.1 本机与 CI

| 检查 | 结果 |
| --- | --- |
| `dart run melos analyze` | 全 workspace 零问题（fatal-infos + fatal-warnings） |
| `dart format --output=none --set-exit-if-changed apps/reader/lib apps/reader/test packages/reader_epub/lib packages/reader_epub/test` | 通过 |
| `dart test packages/domain packages/ink` | 37 tests 通过 |
| `flutter test packages/reader_epub/test/epub_cover_test.dart packages/reader_epub/test/epub_inspect_test.dart` | 11 tests 通过（新增 5 个 EPUB 封面测试） |
| `pnpm.cmd check`、`dart run tool/generate_fixtures.dart --check` | 通过 |
| M6 CI | [run #43](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51646885017) / [run #44](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51647402426) 全绿，91 tests |
| M6.1 CI | [run #45](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51648851467)，head `d6a7e45`，Contracts + Dart and Flutter 均 success，**97 tests**：domain 30 + ink 7 + app 31 + reader_epub 11 + reader_pdf 6 + storage 12 |

新增测试：

- `apps/reader/test/reader_screen_test.dart` — `zoom keeps the page in view and recenters at fit`：100% 再缩小不变；125% 大力拖动后 `pan` 被夹在页面边界；缩回 100% 时归零回中。
- `packages/reader_epub/test/epub_cover_test.dart` — EPUB 3 cover-image、EPUB 2 meta cover、guide cover 页、首条 spine 回退、无封面返回 null；包括 `%20` 路径与 manifest 缺图片项的写法。

本机 Flutter app widget tests 仍因缺 Visual Studio C++ 工具链、`pdfium_dart` 原生资源构建失败而无法运行，由 CI #45 覆盖。

### 5.2 构建与安装

- `flutter build apk --release --target-platform android-arm64`：成功。
- 设备 `dumpsys package`：`versionName=0.11.0`、`versionCode=14`；`aapt2 dump badging` 同样显示 `versionCode='14' versionName='0.11.0'`。
- `adb install -r` 覆盖安装成功；原书库 6 本与阅读进度保留。
- 另存 M6 版本：`artifacts/PDF-Reader-0.10.0-ui-polish-arm64.apk`，SHA-256 `C7FD1B5ED4B7C2AAFE1AF43AC3ACB9D81D0C1E48D7B565DA2E483635E5EF2011`。

### 5.3 真机截图索引

- 改造前：[书库](<../../artifacts/screens/before-library.png>)、[G0 样本](<../../artifacts/screens/before-sample-reader.png>)、[29 页 PDF](<../../artifacts/screens/before-imported-reader.png>)、[画笔设置](<../../artifacts/screens/before-brush-sheet.png>)
- M6：[书库](<../../artifacts/screens/after-11-library.png>)、[G0 样本](<../../artifacts/screens/after-02-sample-reader.png>)、[PDF 阅读器](<../../artifacts/screens/after-04-imported-reader.png>)、[画笔设置](<../../artifacts/screens/after-13-brush-sheet-fixed.png>)、[EPUB 阅读器](<../../artifacts/screens/after-05-epub-reader.png>)、[目录](<../../artifacts/screens/after-06-epub-toc.png>)、[显示设置](<../../artifacts/screens/after-07-epub-display-settings.png>)
- M6.1 封面：[真实封面书库](<../../artifacts/screens/after-21-library-covers.png>)、[封面近看](<../../artifacts/screens/after-21-cover-detail.png>)
- M6.1 缩放：[100% 基线](<../../artifacts/screens/after-22-zoom-baseline.png>)、[125%](<../../artifacts/screens/after-23-zoom-125.png>)、[拖到页边界](<../../artifacts/screens/after-24-zoom-pan-clamped.png>)、[缩回 100% 居中](<../../artifacts/screens/after-25-zoom-back-100.png>)、[100% 再缩小仍为 100%](<../../artifacts/screens/after-26-zoom-min-100.png>)

## 6. 代码与提交

- 分支：`codex/ui-polish`（已推送 origin；最终文档提交见分支 tip）
- M6：`82c39ee` UI 刷新；`84b5cb3`、`09e280a` 文档与 CI 证据
- M6.1：`62d39e1` 缩放边界；`d6a7e45` 真实封面
- 主要新增文件：
  - `apps/reader/lib/src/app_theme.dart`
  - `apps/reader/lib/src/pressable_surface.dart`
  - `apps/reader/lib/src/book_cover_store.dart`
  - `packages/reader_epub/lib/src/epub_cover.dart`
- 主要修改：`library_screen.dart`、`page_canvas.dart`、`reader_screen.dart`、`imported_reader_screen.dart`、`brush_settings_sheet.dart`、`epub_reader_screen.dart`、`app.dart`、`app_info.dart`、`pubspec.yaml`、`reader_epub.dart`、测试与交接文档。
- 交接记录：`docs/handoff.md`、`docs/compatibility.md`、`README.md`。

## 7. 未做与后续

- 本轮未改业务数据格式，也没有重跑长时手写、带笔记 PDF 导出、备份/恢复、EPUB 阅读整链的真机回归；之前的验证证据继续有效但未重复计作本轮验证。
- 双指捏合边界的专项真机点验未做；其缩放路径使用同一 `_constrainPan`，且有 CI widget 测试覆盖。
- 封面缓存在系统清除应用缓存、换设备或恢复备份后会重建；这是缓存语义，不是缺陷。
- 封面提取对无封面、损坏或 SVG-only 封面可能回退首字占位；合成示例的两个 `山中读书` EPUB 本身没有封面图。
- 可按用户后续反馈继续调整：缩放步进（当前 1.25×）、默认打开时 fit-width 还是 fit-page、真实封面的裁切/圆角比例等。

## 8. 结论

两项追加问题都已修复并真机确认：页面不再被缩成很小的图或拖出视野，缩回 100% 自动回中；书库显示 PDF 首页 / EPUB 内嵌封面，无封面才回退首字占位。整体 UI 刷新与回归通过 CI #43 → #45，最终安装包为 `PDF-Reader-0.11.0-zoom-covers-arm64.apk`。

## 9. 后续追加：M6.2 翻页笔迹时序（0.11.1+15）

- 用户反馈：翻页时先显示新页笔迹，再显示页面。`PageCanvas` 以 `pageIndex` 为 `ValueKey` 重建后，新页图片异步加载；加载前的 painter 虽然 `_image == null`，仍按新的 `pageIndex` 绘制了已保存/进行中的笔迹，导致笔迹短暂悬在空白页上。
- 修复（提交 `4c5ccc4`）：`_PagePainter` 只在 `_image != null && _imagePage == pageIndex` 时绘制该页笔迹（`showInk` 门控）；页面加载完成后页面与笔迹同帧出现。仅改绘制门控，不改坐标、笔迹 schema、持久化或导出。
- 回归测试：`reader_screen_test.dart` 新增 `page ink is revealed only when the page image is ready`，用 `Completer<ui.Image>` 控制 `loadPageImage`，断言图片完成前 `showInk=false`、完成后 `showInk=true`。
- CI：**run #47 全绿**（[51803675322](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51803675322)，head `4c5ccc4`），98 tests（domain 30 + ink 7 + app 32 + reader_epub 11 + reader_pdf 6 + storage 12）。
- 真机：MatePad Air 覆盖安装 0.11.1+15（versionCode 15），6 本书与阅读状态保留；G0 样本第 2 页临时 1 条笔迹，回第 1 页再翻回，页面正常、笔迹叠加；撤销后笔迹 0；恢复“仅手写笔”设置并返回书库。设备无 `screenrecord`，未逐帧录屏；时序由 widget 测试锁定。APK：`artifacts/PDF-Reader-0.11.1-page-ink-arm64.apk`，28,553,623 bytes，SHA-256 `2369248E898279AE227D925A198989F6DD96692B1C9BA1B3ED05F866AE81A4B1`。

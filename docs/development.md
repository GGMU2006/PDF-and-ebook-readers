# Development

本文件记录可复现的开发环境与命令。所有版本均为 M0 实测值；升级工具链时同步更新本文件和锁文件。

## 仓库位置

项目根是内层仓库：

```text
F:\Projects\PDF Reader\PDF-and-ebook-readers
```

父目录 `F:\Projects\PDF Reader` 也有一个空 `.git`。**不要**在父目录执行 `git add`／`git commit`；所有 Git 操作都在内层仓库进行。

## 工具链（实测）

| 组件 | 版本 | 位置/说明 |
| --- | --- | --- |
| Windows | 11 24H2，build 26100 | AMD64 |
| Flutter | 3.50.1 stable（2026-11-20） | `F:\SDK\flutter`，zip SHA-256 `33c1e3d4dd08f1136ddb9c7976cfd2b0ab20296f1565b78ba176a4cbb4e140eb` |
| Dart | 3.14.0 | Flutter 自带 |
| JDK | Temurin 21.0.13.1+2 (LTS) | `F:\SDK\jdk21` |
| Android SDK | cmdline-tools latest；platform-tools；platforms android-35/36；build-tools 36.0.0；NDK 28.2.13676358 | `F:\SDK\android-sdk` |
| Node.js | 24.18.0 | 系统安装 |
| pnpm | 12.25.1 | 用户 npm 前缀（`C:\Users\<user>\AppData\Roaming\npm`） |
| Git | 2.55.0.windows.3 | 系统安装 |
| pdfrx | 3.2.0 | `packages/reader_pdf` |
| Drift / drift_flutter | 2.35.4 / 0.3.1 | `packages/storage`，schema v5 |
| SQLite（sqlite3 native assets） | sqlite3 3.9.2 | 随 APK 构建 |
| dart_mupdf_donut | 1.0.0 | `packages/reader_pdf` 纯 Dart 页面几何解析（MediaBox/CropBox/Rotation/UserUnit） |
| file_selector | 1.1.0 | `apps/reader`，Android SAF 文件选择 |
| file_picker / share_plus | 13.4.1 / 13.3.1 | 备份保存对话框、分享回退 |
| archive | 4.7.1 | `packages/storage` 备份 ZIP；`reader_epub` 校验 EPUB ZIP |
| webview_flutter | 4.14.1 | `packages/reader_epub`，Android 系统 WebView（实测 Huawei 114.0.5.302） |
| webview_flutter_android | 4.14.1 | `packages/reader_epub`，提供 Android WebView id；原生 `epub_print` 通道按 id 截图 |
| foliate-js | commit `78914ae`，MIT | `tool/epub_reader/vendor` → esbuild 生成 `reader_bundle.js` |
| PDFium | `chromium/8125`（`bblanchon/pdfium-binaries`，pdfium_dart 0.4.4 固定并校验归档 SHA-256） | 构建时下载并打包进 APK |
| Melos | 8.10.1 | 根 workspace dev dependency |

M8—M9 的 EPUB 定版 PDF 导出是 Android-only：`MainActivity` 注册
`com.ggmu2006.pdfreader/epub_print` 通道的 `captureWebView`；
`apps/reader/android/app/src/main/kotlin/com/ggmu2006/pdfreader/WebViewPageCapture`
按 id 取原生 WebView，可选 `maxWidth`（标准 1240 / 高清原始宽度）与 JPEG 质量
（80 / 86），切软件层并 `postDelayed(120ms)` 后截图。0.14.0+18 起 PDF 封装改在
`packages/reader_pdf/lib/src/pdf_image_writer.dart` 的 `writeJpegPagesPdf` 纯 Dart
顺序写入（JPEG DCTDecode，每页单独读入）；旧的 Kotlin `WebViewPdfWriter` 与
`writePdfFromImages` 通道分支已删除。非 Android 平台不提供该入口；改 Chrome/WebView
版本或 `webview_flutter_android` 后，要重跑真机导出回归。

用户级环境变量已设置：`ANDROID_HOME`、`ANDROID_SDK_ROOT`、`JAVA_HOME`，并把 Flutter/JDK/Android 工具目录加入用户 PATH。**DSH 会话进程不会自动继承新环境变量**，命令中请用绝对路径或显式设置：

```powershell
$env:JAVA_HOME='F:\SDK\jdk21'
$env:ANDROID_HOME='F:\SDK\android-sdk'
$env:ANDROID_SDK_ROOT='F:\SDK\android-sdk'
$env:PATH="F:\SDK\flutter\bin;F:\SDK\jdk21\bin;F:\SDK\android-sdk\platform-tools;F:\SDK\android-sdk\cmdline-tools\latest\bin;$env:PATH"
```

Android SDK 许可已通过 `sdkmanager --licenses` 接受。若在另一台机器复现，需要重新接受许可。

## 安装步骤（新机器）

1. 下载并解压 Flutter 3.50.1 到 `F:\SDK\flutter`，校验 SHA-256（见上表）。
2. 下载 Temurin 21 JDK，解压到 `F:\SDK\jdk21`。
3. 解压 Android cmdline-tools 到 `F:\SDK\android-sdk\cmdline-tools\latest`，接受许可并安装：
   `platform-tools platforms;android-36 build-tools;36.0.0 ndk;28.2.13676358 cmake;3.22.1`
4. 安装 Node 24 与 pnpm 12.25.1。
5. `flutter config --no-analytics --android-sdk F:\SDK\android-sdk --jdk-dir F:\SDK\jdk21`。
6. 在仓库根执行 `flutter pub get` 和 `pnpm install`。

## 常用命令

```powershell
# 依赖（在仓库根）
flutter pub get
pnpm install --frozen-lockfile

# 静态检查（零问题，含 info/warning）
dart run melos analyze
dart analyze tool

# 测试
dart test packages/domain
dart test packages/ink
# Flutter 测试需要 Windows C++ 工具链编译 pdfrx 的 native asset；
# 未安装 Visual Studio 时本机无法运行，CI 在 Linux 上运行：
dart run melos test

# 格式
dart format --output=none --set-exit-if-changed packages apps/reader/lib apps/reader/test tool

# 合同
pnpm check

# 修改 packages/storage 的 Drift 表后重新生成（生成文件需提交）
cd packages/storage
dart run build_runner build
cd ../..

# Fixture 确定性
dart run tool/generate_fixtures.dart --check

# APK
flutter build apk --release --target-platform android-arm64
```

`dart` 可执行文件是 `F:\SDK\flutter\bin\cache\dart-sdk\bin\dart.exe`；`flutter` 是 `F:\SDK\flutter\bin\flutter.bat`。

## 本机限制

- **PDFium 不要从主 isolate 直接调用**：pdfrx 使用 worker isolate；0.3.0+4 用 `pdfium_dart` 在主 isolate 读取页面几何，真机触发 `Cannot invoke native callback from a different isolate` native crash。0.3.1+5 起几何抽取改用纯 Dart `dart_mupdf_donut`；0.6.0+8 的 PDF 导出通过 `PdfrxEntryFunctions.instance.compute` 在 pdfrx worker isolate 内调用 PDFium。新增 PDFium 写操作必须走 worker compute，不得直接 FFI。
- **没有 Visual Studio / Windows C++ 工具链**：`flutter test` 在 Windows 主机上会因 pdfrx 与 sqlite3 的 native asset 编译失败。真实依赖的 Flutter 测试在 CI Linux 运行；`melos analyze`、Android APK 构建不受影响。M0 曾用未提交的临时 `pdfrx` stub 验证部分 Widget；M1 起 storage/app 测试依赖 sqlite3 native assets，本机不运行，统一在 CI 验证（M5.1：91 tests）。
- 控制台首次 `flutter pub get` 可能提示插件需要 symlink/Developer Mode（并有非零退出码，但依赖仍解析成功）。当前无 Windows 桌面开发计划；如要开发 Windows 客户端，需要启用 Developer Mode 并安装 VS C++ 工具链。
- 本机曾遇到 Kotlin 增量缓存关闭失败（`Could not close incremental caches`），已在 `apps/reader/android/gradle.properties` 设置 `kotlin.incremental=false`。若问题消失，可在独立 PR 中重新评估。
- 没有检测到 Android 设备或 adb 连接；APK 需要手动安装到平板。

## APK 安装（平板）

1. `flutter build apk --release --target-platform android-arm64`。
2. 产物：`apps/reader/build/app/outputs/flutter-apk/app-release.apk`。
3. 通过文件传输或 `adb install -r <apk>` 安装；需要允许安装未知来源应用。
4. Release APK 当前使用 Flutter 模板的 debug 签名，仅用于内测，不可作为正式分发包。
5. 首次运行后打开“G0 诊断与报告”，运行 PDF 探测并复制报告。

## 离线模式

M1 应用不包含网络权限、AI 配置或远程请求；无需 API Key，断网可运行。内置 fixture 与导入的 PDF 都从本地读取；SQLite 数据库位于应用支持目录，书库文件位于应用文档目录。诊断报告仍只在用户点击时复制/保存。

## 数据位置（Android）

- SQLite：由 `drift_flutter` 放在应用私有支持目录，卸载应用会清除；当前 schema v5（v3 的页面几何/笔迹；v4 的 `epub_reading_states`；v5 的 `epub_text_annotations`），v1–v4 数据在打开时自动迁移。
- 导入 PDF：`getApplicationDocumentsDirectory()/library/<sha256>.pdf`，不可变副本；不覆盖用户原文件。
- 页面几何：导入时用纯 Dart 解析器读取 MediaBox/CropBox/旋转/UserUnit 并随版本存入 SQLite；M1 旧文档在打开时懒抽取。PDFium FFI 几何路径已因真机 isolate crash 移除。
- 笔迹：schema v3 的 `strokes` 表按 documentVersion/page 存合同 JSON；App 在添加/擦除/清空/撤销/重做后按页替换落库。
- EPUB：`packages/reader_epub` 校验 EPUB（ZIP/mimetype/container/OPF，拒绝加密）；`webview_flutter` 从 `tool/epub_reader` 生成的 bundle 加载 foliate-js。页面 CSP 只允许自有脚本与 blob/data 资源；书籍字节通过 `FlutterBridge` 分块 base64 传入。阅读状态写 `epub_reading_states`（CFI/fraction/fontScale/theme），重开恢复 CFI。
- EPUB 文字高亮/批注（M7）：`selectionchange` → `view.getCFI(index, range)` → `epubcfi(...)` range + `exactQuote` + 前后 40 字 → Flutter 浮条「高亮/批注」；`epub_text_annotations` 存颜色、可选批注、revision；`Overlayer.highlight` 绘制，`create-overlay` 重加、`show-annotation` 打开编辑，`goToCfi` 跳转。改字号/主题会触发 paginator 重排并重画 overlay。`ResizeObserver loop …` 是 Chromium 良性警告，`reportError` 中过滤，不作为阅读错误。
- 真实 EPUB 兼容：一些转换工具会重建 OPF 但丢掉 manifest 的图片项。`tool/epub_reader/main.js` 在 `view.open` 后读取 ZIP/container，把缺失的图片/CSS/字体/音视频资源补进 `resources.manifest`，foliate 才能把 `src` 重写为 blob URL。书名回退顺序：OPF `dc:title` → NCX `docTitle`（清理 `_流式`/`(copy)` 后缀）→ 清理 z-library 噪声的文件名 → `未命名 EPUB`；`LibraryScreen` 会对旧 `未命名 EPUB` 记录调用 `updateDocumentTitle` 自动修复。
- WebView 114 兼容：`main.js` 补 `Object.groupBy`/`Map.groupBy` polyfill（foliate-js 需要）。改 JS 后按 `tool/epub_reader/README.md` 用 esbuild 重新生成 `reader_bundle.js`。
- 备份：ZIP 同时包含 `.pdf`/`.epub` 与全部状态表；当前 schema 5，恢复接受 schema 3/4/5 备份（低版本里缺失的表跳过合并）。备份/恢复是合并语义；v5 备份含 EPUB 文字批注。
- 缩放/平移：`PageCanvas` 只变换视图坐标（围绕视口中心），输入点先逆变换回基础视图再用 `PageFit`/`PageGeometry` 映射 PDF 用户坐标；缩放不改变持久化数据。`penOnly` 打开时由 `GestureDetector` 处理双指捏合/单指拖动，关闭时单指用于书写；右上角按钮常驻。打开文档后 800ms 内忽略缩放手势，避免打开点击被新路由手势竞技场当成捏合。
- 画笔设置：`showInkBrushSettings` 底部面板把 4 种 `InkPenType`、`penWidthPt` 滑块、`penColor` 色板分开；高亮笔使用 `highlighterWidthPt`/`highlighterColor`。生成已有 `Brush` 合同（kind=pen + color/width/opacity），不新增字段、无需迁移；不提供压力/稳定度等参数。
- 翻页笔迹时序：`PageCanvas` 以 `pageIndex` 为 key 重建，新页图片异步加载；`_PagePainter.showInk` 仅在 `_image != null && _imagePage == pageIndex` 时绘制该页保存/进行中的笔迹，防止新页笔迹先出现在空白页上。页面和笔迹在图片就绪当帧一起出现；放大重渲染同一页时仍显示笔迹。
- 导出：`PdfExportService` 在 pdfrx worker isolate 内用 PDFium 把笔迹路径追加到原页面并保存；阅读器使用 `file_picker`/share 保存。导出不重建原文字对象。
- 备份：`VACUUM INTO` 生成 `reader.sqlite`，ZIP 内带 `manifest.json` 与 `library/*.pdf`；恢复用 `ATTACH` + `INSERT OR IGNORE` 合并，保留当前文档。
- 删除：级联删除版本/几何/笔迹/阅读位置，并清理不再被引用的私有 PDF。

## 依赖与许可证

| 依赖 | 许可证 |
| --- | --- |
| Flutter / Dart | BSD-3-Clause |
| pdfrx / pdfium_dart | 0.4.4（pdfium） | 阅读渲染；导出仅在 pdfrx worker isolate 内调用 |
| dart_mupdf_donut | MIT |
| PDFium（pdfium-binaries） | BSD-3-Clause |
| uuid | MIT |
| device_info_plus | BSD-3-Clause |
| path_provider | BSD-3-Clause |
| Melos | MIT |
| Ajv | MIT |

发布前仍需生成完整依赖/字体清单并逐项复核；上表不替代正式许可证审计。

## 常见问题

| 现象 | 处理 |
| --- | --- |
| `pnpm.ps1` 无法加载（执行策略） | 使用 `pnpm.cmd`，或 `Set-ExecutionPolicy -Scope Process Bypass` |
| `flutter pub get` 提示 symlink/Developer Mode | 仅影响 Windows 桌面插件；安装 APK 不需要，先忽略并记录 |
| `pdfium_dart` native asset 编译失败 | Windows 主机缺 C++ 工具链；在 CI Linux 运行测试，或安装 VS Build Tools 后重试 |
| `sqlite3` native asset 编译失败 | 同上；M1 的 storage/app 测试只在 CI 运行 |
| Drift 生成代码缺失或过期 | 在 `packages/storage` 运行 `dart run build_runner build`，提交 `.g.dart` |
| Kotlin incremental cache 关闭失败 | 已禁用 Kotlin 增量编译；仍有问题则 `flutter clean` 后重试 |
| Gradle 首次下载很慢 | 正常；依赖缓存在用户 `.gradle` |

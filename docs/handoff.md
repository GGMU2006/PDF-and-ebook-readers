# Handoff

> 状态：M0 短时真机通过；M1 用户手测通过；M2 预览（原生 PDF 几何 + 导入 PDF 手写）已实现、CI 通过，并在真机完成 29/469 页文档验证。
> 更新日期：2026-12-04。
> 本文件描述实际完成项；设计基线见根 `README.md`。

## 当前阶段

M2 预览：用纯 Dart PDF 解析器抽取导入 PDF 的 MediaBox/CropBox/旋转/`UserUnit`，Drift schema 升到 v2 并完成 v1→v2 迁移；导入 PDF 用真实页面几何 + `PageCanvas`/`InkController` 手写。笔迹当前只在内存，阅读位置继续持久化。版本 `0.3.1+5`。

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

## M1 已完成（保留）

- 书库、PDF 导入（file_selector/SAF）、SHA-256 去重、不可变副本、SQLite 阅读位置。
- 内置 G0 样本保留手写/橡皮/撤销/诊断。
- 0.2.0+3 已由用户手动测试反馈“没问题”（无逐项日志）。

## M2 预览已完成

- `packages/reader_pdf`：`readPdfPageGeometries` 用 `dart_mupdf_donut` 读取 MediaBox/CropBox/旋转/`UserUnit`；不依赖 PDFium FFI，也不再把引擎显示尺寸当作用户坐标。
- `packages/storage`：`schemaVersion=2`，新增 `PageGeometries`；`onUpgrade` 从 v1 创建该表；仓库支持导入时写入、替换和读取；有手工 v1 SQLite → v2 迁移测试。
- `apps/reader`：导入 PDF 时保存几何；M1 旧文档打开时懒抽取并保存；用真实几何 + `PageCanvas`/`InkController` 手写；翻页/阅读位置持久化。
- 安全门槛：打开时逐页比较原生显示尺寸与 pdfrx 渲染尺寸，超过 0.5pt 拒绝手写；UserUnit≠1 只存储几何、拒绝手写。
- 版本 `0.3.1+5`；APK：`artifacts/PDF-Reader-0.3.1-m2-preview-arm64.apk`，26,461,935 bytes，SHA-256 `122483756A1EFE4470DE502B263EADDE8E48CE24215A2AE9AD7F59BBEF6EC388`。

## 证据

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 全 workspace 分析 | `dart run melos analyze` | 5 包零问题（--fatal-infos --fatal-warnings） |
| M2 CI | `dart run melos test` | **通过**：[run #22](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/47351065289)，70 tests（domain 30 + ink 7 + app 22 + reader_pdf 5 + storage 6） |
| 几何/UserUnit | 纯 Dart 解析 fixture + 最小 `/UserUnit 2` PDF | 3 页 MediaBox/旋转/显示尺寸、UserUnit=2 通过 |
| v1→v2 迁移 | 手工 v1 SQLite → `ReaderDatabase` v2 | 迁移测试通过；真机 M1 数据库已升级到 `user_version=2` |
| APK | `flutter build apk --release --target-platform android-arm64` | 0.3.1+5 成功；含 `libpdfium.so`/`libsqlite3.so` |
| M1 真机 | 用户手测 0.2.0+3 | “测试过，没问题”（无逐项日志） |
| M0 真机 | 0.1.0+1 / 0.1.1+2 | 跟手、压感、无误触翻页、笔迹原位；3 页几何含 90° 一致 |
| M2 真机（agent，2026-12-04） | MatePad Air / adb | 29 页 M1 文档懒抽取 29 条几何并保存；打开第 7 页；2 条手指笔迹；翻到第 8 页；退出重开恢复第 8 页；469 页文档打开第 20 页；均无 crash |

## 已知问题

1. 导入 PDF 的笔迹只存在内存，切页/退出会丢失；阅读位置会保存。
2. 导入 PDF 只用手指笔迹验证过；**尚未用 M-Pencil 在导入 PDF 上做压感/长时验收**。
3. UserUnit≠1 只存储并拒绝手写；纯 Dart 解析器对异常 PDF/加密 PDF 的覆盖有限。
4. 单页视图，无缩放、双页、连续滚动；469 页文档逐页几何校验/翻页体验仍需优化。
5. schemaVersion=2 尚无备份/恢复/删除文档；v1→v2 已在真机数据库迁移，但未做回滚/失败恢复演练。
6. M0 的 30 分钟长时手写/延迟验收仍未做。
7. 本机 Windows 缺 VS C++ 工具链；storage/app/reader_pdf 的 Flutter 测试在 CI 运行。
8. 无 EPUB、AI、PDF 导出、Windows 客户端和浏览器插件。

## 下一项最小任务

1. 做备份/删除/恢复（App 内按钮，本地文件），并补真实 v1→v2 迁移/恢复演练。
2. 补导入 PDF 笔迹持久化，再让 M-Pencil 在导入 PDF 上做一轮压感/长时测试。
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

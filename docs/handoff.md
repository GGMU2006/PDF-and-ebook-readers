# Handoff

> 状态：M0 已通过短时真机验证；M1（书库/导入/SQLite/阅读位置）已实现、CI 通过并构建 APK，真机验证待完成。
> 更新日期：2026-12-02。
> 本文件描述实际完成项；设计基线见根 `README.md`。

## 当前阶段

M1：书库、PDF 导入、SQLite 持久化、阅读位置恢复。导入 PDF 先以 pdfrx 内置只读视图打开；内置 G0 样本保留手写。CI run #10 已通过；M1 尚未在真机验证。

## 提交

| 提交 | 内容 |
| --- | --- |
| `ca61d4f` | 仓库元数据、工程文档、契约与校验器 |
| `21f0465` | Dart workspace、domain/ink/reader_pdf、fixture |
| `3e3f9d2` | G0 Flutter 客户端、平台脚手架、内置样本 |
| `93510ce` | GitHub Actions 合同/Dart 检查 |
| `3a9be4f` | M0 APK、工具链与仓库证据 |
| `086ef02` | 诊断页测试滚动修复；CI run #3 全绿 |
| `897e218` | 提交历史措辞修正 |
| `2e2f806` | 指针遥测修复与自动 PDF 探测 |
| `c01750a` / `9369fa3` / `01f5c8d` | 首轮真机证据、WebView 版本、fixture 几何 |
| `a011358` | 0.1.1+2 CI 通过记录 |

M1 代码与文档的提交见 `git log --oneline` 最新条目。

## M1 已完成

- `packages/storage`：Drift `schemaVersion=1`，表 `Documents`、`DocumentVersions`、`LibraryAssets`、`ReadingStates`；`DriftLibraryRepository` 负责内容哈希、去重、不可变副本、书库列表和阅读位置 upsert。
- 导入 PDF 复制到应用文档目录 `library/<sha256>.pdf`；临时文件校验大小和哈希后原子改名；源文件不覆盖。
- `apps/reader`：书库首页、PDF 导入（file_selector/SAF）、导入 PDF 只读查看、阅读页自动保存/恢复、内置 G0 样本与诊断入口。
- `packages/reader_pdf`：`inspectPdfFile` 读取页数；`PdfReaderView` 封装 pdfrx 查看器。
- 版本 `0.2.0+3`；APK：`artifacts/PDF-Reader-0.2.0-m1-arm64.apk`，27,050,995 bytes，SHA-256 `DAD3ED57917232F0F811765A9188C1716A0095CDCA38705482AAD5DE45381649`。
- APK 包含 `libsqlite3.so`、`libpdfium.so`，无 INTERNET 权限；`com.ggmu2006.pdfreader` versionCode 3 / versionName 0.2.0。

## 证据

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 合同校验 | `node tool/contracts/validate.mjs` | 5 schemas / 11 examples 通过 |
| 域/笔迹测试 | `dart test packages/domain`、`dart test packages/ink` | 30 / 7 通过 |
| 全 workspace 分析 | `dart run melos analyze` | 5 包零问题（--fatal-infos --fatal-warnings） |
| Fixture | `dart run tool/generate_fixtures.dart --check` | 通过 |
| 本机 Flutter 测试 | — | **未执行**：sqlite3/pdfrx native assets 需要 Windows C++ 工具链 |
| M1 CI | `dart run melos test` | **通过**：[run #10](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46706257422)，66 tests（app 22 + storage 4 + domain 30 + ink 7 + reader_pdf 3） |
| M0 真机 | 0.1.0+1 / 0.1.1+2 | MatePad Air / HarmonyOS 4.2 / API 31 / M-Pencil 3；跟手、压感明显、无误触翻页、笔迹原位；3 页几何含 90° 一致 |
| APK | `flutter build apk --release --target-platform android-arm64` | 0.2.0+3 构建成功 |

## 已知问题

1. M1 APK 尚未安装到真机；导入、重启恢复、重复导入和文件缺失路径均未实机验证。
2. 导入 PDF 的查看视图是只读的，不支持手写；因为 pdfrx 3.2.0 不暴露 MediaBox/CropBox/UserUnit。需要先补原生几何抽取，才能安全持久化 PDF 用户坐标笔迹。
3. 数据库 schemaVersion=1 尚无迁移、备份/恢复和删除文档功能；卸载应用会丢失数据库与导入副本。
4. M0 的 30 分钟长时手写/延迟验收仍未做；`PdfReaderView` 阅读体验（缩放、双页、翻页）也尚未真机验证。
5. 本机 Windows 缺 VS C++ 工具链；storage/app 的 Flutter 测试只能在 CI 运行。
6. 无 EPUB、AI、PDF 导出、Windows 客户端和浏览器插件。

## 下一项最小任务

1. 推送 M1 后在 CI 跑通 `melos test`（storage 5 个仓库测试 + app 测试）。
2. 安装 0.2.0+3：导入一个自有 PDF，确认书库列表、页数、打开、翻页、退出重开后的页码恢复；重复导入同一文件不新增条目。
3. 修复实机发现的问题；随后补 PDFium 原生 MediaBox/CropBox/UserUnit 抽取，再为导入 PDF 开放手写。
4. 再补迁移、备份与删除功能。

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

设备登记和 M0 证据见 `docs/compatibility.md`；架构决定见 `docs/adr/`。

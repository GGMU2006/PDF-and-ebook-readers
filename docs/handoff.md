# Handoff

> 状态：M0 短时真机通过；M1 用户手测通过；M2 预览（原生 PDF 几何 + 导入 PDF 手写）已实现、CI 通过，真机待验证。
> 更新日期：2026-12-02。
> 本文件描述实际完成项；设计基线见根 `README.md`。

## 当前阶段

M2 预览：通过 PDFium FFI 抽取导入 PDF 的 MediaBox/CropBox/旋转，扫描明文 `/UserUnit`，Drift schema 升到 v2 并支持 v1→v2 迁移；导入 PDF 用真实页面几何 + `PageCanvas`/`InkController` 手写。笔迹当前只在内存，阅读位置继续持久化。版本 `0.3.0+4`。

## 提交

| 提交 | 内容 |
| --- | --- |
| `ca61d4f` … `3a9be4f` | 工程底座、合同、fixture、M0 客户端与 CI |
| `2e2f806` / `c01750a` / `9369fa3` / `01f5c8d` | 指针遥测、真机证据、WebView、fixture 几何 |
| `1ab2903` / `c628265` / `4483e9f` | M1 storage、书库/导入/阅读位置、文档 |
| `3db752f` | M1 用户手测记录 |
| `9d76b14` | PDFium 原生页面几何抽取 |
| `d0ebacb` | Drift schema v2 + PageGeometries + v1→v2 迁移 |
| `b7b384e` | 导入 PDF 使用原生几何手写 |
| `aa78844` / `ec5990f` | geometry 测试初始化修复、格式化 |

## M1 已完成（保留）

- 书库、PDF 导入（file_selector/SAF）、SHA-256 去重、不可变副本、SQLite 阅读位置。
- 内置 G0 样本保留手写/橡皮/撤销/诊断。
- 0.2.0+3 已由用户手动测试反馈“没问题”（无逐项日志）。

## M2 预览已完成

- `packages/reader_pdf`：`readPdfPageGeometries` 用 `pdfium_dart` FFI 直接读 MediaBox/CropBox/`FPDFPage_GetRotation`；对明文 `/UserUnit` 做扫描并按页应用；不依赖 pdfrx 的只读查看器。
- `packages/storage`：`schemaVersion=2`，新增 `PageGeometries`（每页 media/crop/rotation/userUnit）；`onUpgrade` 从 v1 创建该表；仓库支持导入时写入、`savePageGeometries` 替换、`pageGeometriesFor` 读取；有 v1→v2 真实 SQLite 迁移测试。
- `apps/reader`：导入时抽取几何并随 PDF 一起入库；打开导入 PDF 时若无几何则懒抽取并保存；用 `PageCanvas` + `InkController` 手写；翻页/阅读位置持久化。
- 安全门槛：打开时逐页比较原生显示尺寸与 pdfrx 渲染尺寸，超过 0.5pt 拒绝手写；UserUnit≠1 当前只存储几何、拒绝手写，避免错位。
- 版本 `0.3.0+4`；APK：`artifacts/PDF-Reader-0.3.0-m2-preview-arm64.apk`，26,395,615 bytes，SHA-256 `18D5A76D66BB9F5E23B6AF803F57D3CD86CF5817AA308EA9DD9CA69199577177`。

## 证据

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 全 workspace 分析 | `dart run melos analyze` | 5 包零问题（--fatal-infos --fatal-warnings） |
| M2 CI | `dart run melos test` | **通过**：[run #20](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46819049189)，70 tests（domain 30 + ink 7 + app 22 + reader_pdf 5 + storage 6） |
| 原生几何 | `reader_pdf/test/pdf_page_geometry_test.dart` | 3 页 fixture 的 MediaBox/旋转/显示尺寸、UserUnit=2 最小 PDF、v1→v2 迁移均通过 |
| APK | `flutter build apk --release --target-platform android-arm64` | 0.3.0+4 成功，含 `libpdfium.so`/`libsqlite3.so` |
| M1 真机 | 用户手测 0.2.0+3 | “测试过，没问题”（无逐项日志） |
| M0 真机 | 0.1.0+1 / 0.1.1+2 | 跟手、压感、无误触翻页、笔迹原位；3 页几何含 90° 一致 |
| M2 真机 | — | **未执行** |

## 已知问题

1. M2 尚未真机验证：原生几何抽取、schema v1→v2 迁移、导入 PDF 手写和尺寸检查都只在 CI/夹具上验证过。
2. UserUnit 通过扫描明文页字典提取；压缩对象流中的 UserUnit 可能缺失，非 1 的页面当前被渲染/手写门槛拒绝（只存储几何）。
3. 导入 PDF 的笔迹只存在内存，切页/退出会丢失；本轮只持久化阅读位置。
4. 导入 PDF 使用单页视图，尚未做缩放、双页、连续滚动；与内置样本的阅读体验不同。
5. schemaVersion=2 尚无备份/恢复/删除文档；v1→v2 迁移未在真实 M1 数据库上演练。
6. M0 的 30 分钟长时手写/延迟验收仍未做。
7. 本机 Windows 缺 VS C++ 工具链；storage/app/reader_pdf 的 Flutter 测试在 CI 运行。
8. 无 EPUB、AI、PDF 导出、Windows 客户端和浏览器插件。

## 下一项最小任务

1. 安装 0.3.0+4，导入一个自有 PDF，确认几何/手写/翻页/阅读位置；再打开一个 M1 时期导入的 PDF，确认懒抽取与 v2 迁移。
2. 做备份/删除/恢复 + 真实 v1→v2 迁移演练；随后补笔迹持久化。
3. 方便时补 30 分钟长时手写与 M2 边界日志（CropBox/旋转/异常 PDF）。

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

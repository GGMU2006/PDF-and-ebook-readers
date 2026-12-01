# Handoff

> 状态：M0 实现完成；release APK 已构建，真机与 CI 证据待补充。
> 更新日期：2026-12-02。
> 本文件描述实际完成项；设计基线见根 `README.md`。

## 当前阶段

M0：工程底座 + G0 验证工具。**G0 尚未通过**，真机尚未验证。代码已推送到 `origin/main`。

## 提交

| 提交 | 内容 |
| --- | --- |
| `ca61d4f` | 仓库元数据、工程文档、契约与校验器 |
| `21f0465` | Dart workspace、domain/ink/reader_pdf、fixture |
| `3e3f9d2` | G0 Flutter 客户端、平台脚手架、内置样本 |
| `93510ce` | GitHub Actions 合同/Dart 检查 |
| `3a9be4f` | M0 APK/工具链/仓库证据 |
| `086ef02` | 诊断页测试滚动修复（CI run #3 通过） |

后续文档与证据更新的提交见 `git log --oneline`。

## 已完成

- 工具链安装与固定：Flutter 3.50.1 / Dart 3.14.0、Temurin 21、Android SDK 36 / NDK 28.2、Node 24.18.0、pnpm 12.25.1。
- 内层仓库初始化、远程 origin、仓库元数据与文档骨架。
- `contracts`：5 个 JSON Schema、版本文件、6 个正例、5 个反例、Node/Ajv 校验器。
- `packages/domain`：页面几何/仿射变换、PDF/EPUB 锚点、批注、版本常量、错误码；单元测试通过。
- `packages/ink`：笔迹模型、校验、包围盒、整笔命中、契约 JSON；单元测试通过。
- `packages/reader_pdf`：pdfrx 适配层、`PageFit`；`flutter analyze` 通过；本机 Flutter 测试待 CI。
- `apps/reader`：首页、内置 3 页 PDF 样本、压感手写/荧光笔/整笔橡皮/撤销重做/清空/仅手写笔、G0 诊断与 JSON 报告；`flutter analyze` 通过；本机 Flutter 测试待 CI。
- 确定性 fixture 生成器与 `--check`。
- release ARM64 APK：`com.ggmu2006.pdfreader` 0.1.0 (versionCode 1)，minSdk 24 / target 36，23,904,090 bytes，SHA-256 `AD813FCC25023C7ABA60F30EF1AA487CB90E5D9B829222DFB1FC3DB2D6FDD077`；无 INTERNET 权限，内置 fixture 已打包。
- GitHub Actions 工作流：已写入，待首次推送后记录结果。

## 证据

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 合同校验 | `node tool/contracts/validate.mjs` | 5 schemas / 11 examples 通过 |
| 域测试 | `dart test packages/domain` | 30 个测试通过 |
| 笔迹测试 | `dart test packages/ink` | 7 个测试通过 |
| 全 workspace 分析 | `dart run melos analyze` | 4 包零问题（--fatal-infos --fatal-warnings） |
| Fixture 确定性 | `dart run tool/generate_fixtures.dart --check` | 4 文件一致 |
| Flutter 测试（本机） | 临时 pdfrx stub + `flutter test` | app 19 个、reader_pdf 3 个通过；stub 仅用于绕过本机 VS 缺失，不提交 |
| Flutter 测试（真实依赖） | `dart run melos test`（CI ubuntu-latest） | **CI run #3 通过**：domain 30 + ink 7 + app 19 + reader_pdf 3 |
| APK | `flutter build apk --release --target-platform android-arm64` | 成功；22.8 MB / 23,904,090 bytes；SHA-256 `AD813FCC…FDD077`；本地交付路径 `F:\Projects\PDF Reader\artifacts\PDF-Reader-0.1.0-m0-arm64.apk` |
| 推送 | `git push -u origin main` | 成功；远端 `086ef02` |
| CI | GitHub Actions [run #3](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46689288222) | **success**：Contracts + Dart/Flutter |
| 真机 | 华为平板安装/手写 | 未执行（无设备连接） |

## 已知问题

1. Windows 主机没有 Visual Studio C++ 工具链，真实 pdfrx 依赖下本机 `flutter test` 因 native asset（pdfium gate 库）失败；**真实依赖测试已在 CI Linux 通过**（run #3）。启用本机测试仍需安装 VS Build Tools 的 C++ 工作负载或使用 CI。
2. 为在本机提前验证 Widget 逻辑，曾使用未提交的临时 `pdfrx` stub 运行 app/reader_pdf 测试；它不替代真实依赖的 CI 证据，也不允许进入发布构建。
3. pdfrx 3.2.0 不暴露原始 MediaBox/CropBox/UserUnit；M0 使用 fixture 清单，任意 PDF 几何抽取未实现。
4. Kotlin 增量缓存关闭失败，已在 `apps/reader/android/gradle.properties` 设置 `kotlin.incremental=false`。
5. 没有 Android 设备/adb 连接；APK 需手动安装。
6. 笔记不持久化、无导出、无 EPUB/AI/Windows/插件。
7. `flutter pub get` 的 symlink/Developer Mode 警告只影响 Windows 桌面插件开发。

## 下一项最小任务

1. 在有 VS C++ 工具链的环境（或 CI）跑通 `melos test`，记录结果。
2. 在真实华为平板上安装 release APK，按 `docs/compatibility.md` 的清单完成 G0-1/G0-2/G0-3 手写与坐标记录。
3. 根据报告修复坐标/掌触/延迟问题；补充 PDFium 原生几何抽取（MediaBox/CropBox/UserUnit）。
4. 之后才进入存储/导入/持久化里程碑。

## 运行方式

```powershell
flutter pub get
dart run melos analyze
dart test packages/domain
dart test packages/ink
pnpm check
flutter build apk --release --target-platform android-arm64
```

安装 APK 后打开内置样本与“G0 诊断与报告”，复制诊断 JSON 反馈。设备信息登记表见 `docs/compatibility.md`。

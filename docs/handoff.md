# Handoff

> 状态：M0 实现完成；0.1.1+2 已真机验证自动 PDF 探测与 3 页几何（含旋转 90°）；WebView 版本已登记，长时手写验收与 EPUB/WebView 实测仍待补。
> 更新日期：2026-12-02。
> 本文件描述实际完成项；设计基线见根 `README.md`。

## 当前阶段

M0：工程底座 + G0 验证工具。G0-1/G0-2 有短时真机正向证据；0.1.1+2 的 PDF 探测确认 3 页引擎尺寸/旋转与 fixture 清单一致（含 `/Rotate 90`），G0-3 的 fixture 几何部分通过，但任意 PDF 原生几何抽取与 PDF 导出仍未实现。系统 WebView 为 Huawei WebView 114.0.5.302；长时手写与 EPUB/WebView 实测未验证。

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

0.1.1+2 诊断修复与真机证据的提交见 `git log --oneline`。

## 已完成

- 工具链固定：Flutter 3.50.1 / Dart 3.14.0、Temurin 21、Android SDK 36 / NDK 28.2、Node 24.18.0、pnpm 12.25.1。
- `contracts`：5 个 JSON Schema、版本文件、正反例、Node/Ajv 校验器；Dart 编解码对齐。
- `packages/domain`：页面几何/仿射变换、PDF/EPUB 锚点、批注、版本常量、错误码。
- `packages/ink`：笔迹模型、校验、包围盒、整笔命中、契约 JSON。
- `packages/reader_pdf`：pdfrx 适配层、`PageFit`。
- `apps/reader`：3 页 PDF 样本、压感手写/荧光笔/整笔橡皮/撤销重做/清空/仅手写笔、G0 诊断 JSON。
- 0.1.1+2 修复：压感统计只取已接受的 move；最近指针日志保留 down/up/cancel、move 按 1/8 采样；诊断页自动运行 PDF 探测。
- 首轮真机（0.1.0+1，MatePad Air / HarmonyOS 4.2 / Android API 31 / 120 Hz / M-Pencil 3）：41 条笔迹、13,965 采样点；主观反馈跟手、压感明显、无误触翻页、笔迹在原位。
- 第二轮真机（0.1.1+2）：自动 PDF 探测 open 25 ms / render 14 ms（800 px）；3 页几何全部匹配，page 3 `/Rotate 90` 为 842×595；17,900 指针事件、123 条笔迹、14,930 采样，压感 0.014–0.9999；最近日志保留 down/up；详见 `docs/compatibility.md`。报告通过 MTP 拉取。
- release ARM64 APK：
  - 0.1.1+2：23,904,094 bytes，SHA-256 `0F2B5B1A48BD1D31527FE7DAF61ABC274877D6784DA0513239FD73EC7C013752`
  - 本地交付：`F:\Projects\PDF Reader\artifacts\PDF-Reader-0.1.1-m0-arm64.apk`
  - 无 INTERNET 权限；PDFium 与 fixture 已打包。

## 证据

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 合同校验 | `node tool/contracts/validate.mjs` | 5 schemas / 11 examples 通过 |
| 域测试 | `dart test packages/domain` | 30 个测试通过 |
| 笔迹测试 | `dart test packages/ink` | 7 个测试通过 |
| 全 workspace 分析 | `dart run melos analyze` | 4 包零问题（--fatal-infos --fatal-warnings） |
| Fixture 确定性 | `dart run tool/generate_fixtures.dart --check` | 4 文件一致 |
| Flutter 测试（本机） | 临时 pdfrx stub + `flutter test` | app 21 个、reader_pdf 3 个通过；stub 不提交 |
| Flutter 测试（CI） | `dart run melos test`（ubuntu-latest） | 0.1.0+1：[run #3](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46689288222)；0.1.1+2：[run #6](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46694770519) **通过**（app 21） |
| 首轮真机 | 0.1.0+1 + 诊断 JSON | 41 strokes / 13,965 samples；帧 p95 total 12.4 ms；主观正向 |
| 第二轮真机 | 0.1.1+2 + 自动 PDF 探测 | 3 页几何匹配（含 90°）；open 25 ms / render 14 ms；17,900 指针事件 / 123 笔迹；压感 0.014–0.9999；无崩溃 |
| APK | `flutter build apk --release --target-platform android-arm64` | 0.1.1+2 成功；22.8 MB；哈希见上 |
| 推送 | `git push -u origin main` | 成功；远端随本轮提交更新 |

## 已知问题

1. Windows 主机没有 Visual Studio C++ 工具链，真实 pdfrx 依赖下本机 `flutter test` 因 native asset（pdfium gate 库）失败；真实依赖测试在 CI Linux 运行。
2. 本机 Widget 逻辑曾用未提交的临时 `pdfrx` stub 验证；它不替代真实依赖 CI，也不进入发布构建。
3. pdfrx 3.2.0 不暴露原始 MediaBox/CropBox/UserUnit；M0 使用 fixture 清单，任意 PDF 几何抽取未实现。
4. 0.1.1+2 真机报告已补齐 `pdfProbe`；几何通过，但仅限内置 fixture。系统 WebView 版本已登记为 Huawei WebView 114.0.5.302，EPUB/复杂 HTML 尚未实测。
5. 尚未做 30 分钟长时掌触、断笔/拖尾观察和高速摄像延迟测量；暂不能宣布 G0-2 全部通过。
6. 笔记不持久化、无导出、无 EPUB/AI/Windows/插件。
7. 0.1.1+2 release 仍为 debug 签名，仅内测。

## 下一项最小任务

1. 补 30 分钟连续书写与掌触测试（断笔、拖尾、误画/误翻页、发热/掉帧）；WebView 114.0.5.302 的 EPUB 兼容性留到 EPUB 阶段实测。
2. 用新报告确认 fixture 几何结论并记录；之后补 PDFium 原生 MediaBox/CropBox/UserUnit 抽取，覆盖任意 PDF。
3. 再进入存储/导入/持久化里程碑；PDF 导出仍属后续。

## 运行方式

```powershell
flutter pub get
dart run melos analyze
dart test packages/domain
dart test packages/ink
pnpm check
flutter build apk --release --target-platform android-arm64
```

设备登记和 G0 状态见 `docs/compatibility.md`；架构决定见 `docs/adr/`。

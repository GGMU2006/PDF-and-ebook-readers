# Compatibility

本文件只记录**实际执行过**的验证；没有运行的项目写明“未验证”。M0 不宣称 G0 通过。

## 实测环境

| 项目 | 值 | 证据 |
| --- | --- | --- |
| Windows | Windows 11 24H2，build 26100，AMD64 | `OSVersion`/注册表 |
| Flutter | 3.50.1 stable | `flutter --version` |
| Dart | 3.14.0 | `dart --version` |
| JDK | Temurin 21.0.13.1+2 | `java -version` |
| Android SDK | platforms 35/36；build-tools 36.0.0；NDK 28.2.13676358；cmdline-tools latest | `sdkmanager` 安装记录 |
| Node / pnpm | 24.18.0 / 12.25.1 | 版本命令 |
| 本机 Dart 测试 | domain 30、ink 7 通过 | `dart test` |
| 本机 Flutter 测试 | **真实依赖未执行**（Windows 缺 VS C++，pdfrx native asset 无法编译）；使用临时 stub 时 app 19 + reader_pdf 3 通过 | `flutter test` 日志 |
| Flutter 测试（CI） | **通过**：domain 30 + ink 7 + app 19 + reader_pdf 3 | [run #3](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46689288222) |
| APK | `apps/reader/build/app/outputs/flutter-apk/app-release.apk`；22.8 MB / 23,904,090 bytes；SHA-256 `AD813FCC25023C7ABA60F30EF1AA487CB90E5D9B829222DFB1FC3DB2D6FDD077` | `flutter build apk --release --target-platform android-arm64` |
| APK 身份 | `com.ggmu2006.pdfreader`，versionName 0.1.0 / code 1，minSdk 24，targetSdk 36，label “PDF Reader” | `aapt2 dump badging` |
| APK 权限/资源 | 无 INTERNET 权限；`assets/flutter_assets/assets/fixtures/g0-basic.pdf` 存在 | `aapt2 dump permissions`、`tar -tf` |
| 真机 | **未连接设备，未验证** | 无 adb 设备 |

## 目标设备登记（待用户填写）

| 字段 | 值 |
| --- | --- |
| 华为平板型号 | 待填 |
| HarmonyOS 版本 | 待填 |
| Android API / 内核 | 待填（以系统信息为准，不能只看 HarmonyOS 版本号） |
| 系统 WebView 版本 | 待填（设置 → 应用 → Android System WebView） |
| 手写笔型号 | 待填 |
| 是否可安装 APK | 待填 |

## G0 状态矩阵

| 验证 | 状态 | 说明 |
| --- | --- | --- |
| G0-1 平台与 WebView | **部分／未验证** | release APK 构建成功（无 INTERNET、内置 PDF fixture、minSdk 24）；真机未测；WebView 版本尚未采集（EPUB 里程碑接入 WebView 后补充） |
| G0-2 手写 | **工具就绪／未实机** | 压感笔、荧光笔、整笔橡皮、撤销/重做、仅手写笔；无原生低延迟预览、无局部擦除/套索；延迟和掌触必须实机测 |
| G0-3 坐标与导出 | **部分／导出未实现** | `PageGeometry` 单元测试覆盖旋转/CropBox/UserUnit；fixture 含 90° 页；PDF 导出尚未实现；真机未测 |
| G0-4 EPUB 与定版 | **未开始** | 无 EPUB 运行时、无定版 PDF |
| G0-5 翻页与输入 | **未开始** | 无卷页动画、无双页 |
| G0-6 数据与插件 | **部分** | 5 个 Schema、正反例、Node/Dart 校验通过；`.readerpack` 导入导出和插件未实现 |

## 已知限制

1. pdfrx 3.2.0 只暴露旋转后的页面宽高与旋转，**不暴露原始 MediaBox/CropBox/UserUnit**。M0 用 fixture 清单提供几何；任意用户 PDF 的几何抽取是 G0-3 的下一项任务。
2. 手写坐标按 CropBox 左上角显示空间换算，fixture 页面均为 0 原点、UserUnit=1；CropBox 偏移/非默认 UserUnit 只有单元测试，没有真机视觉验证。
3. 笔记不持久化；进程重启后丢失。诊断报告只保存环境/统计，不保存正文。
4. 没有导出、没有 EPUB、没有 AI、没有 Windows 客户端和浏览器插件。
5. Release APK 使用 debug 签名，仅供内测。
6. 本机 Windows 缺 VS C++ 工具链；真实 pdfrx 依赖的 Flutter 测试已在 CI Linux 通过（run #3）。临时 stub 只用于本机 Widget 逻辑自测，未提交，且不替代 CI 记录。

## 真机 G0 操作清单

1. 安装 APK，打开“打开内置 PDF 样本”，确认 3 页（竖版、横版、旋转 90°）显示正常、文字可辨认。
2. 用真实手写笔连续书写 30 分钟；期间手掌自然放在屏幕上。记录：是否出现手掌笔迹、误翻页、断笔、明显拖尾、压感线宽差异。
3. 切换 3 页并在不同页写字；撤销/重做/整笔擦除；再切页确认笔迹留在原页。
4. 旋转设备横竖屏，重复书写与撤销。
5. 打开“G0 诊断与报告” → “打开并渲染内置 PDF”；记录打开/渲染耗时与几何一致性。
6. 返回阅读页再写几笔，进入诊断页“复制 JSON”，把报告粘贴反馈；或使用“保存 JSON”并导回电脑。
7. 记录设备型号、HarmonyOS 版本、Android API、系统 WebView 版本、手写笔型号。

暂停条件：出现无法取消的掌触墨迹、已保存笔迹丢失、坐标明显错位或 PDF 页尺寸/旋转不匹配时，停止扩展功能，先修 G0-2/G0-3。

## 报告中的字段

诊断 JSON 包含：`reportVersion`、`generatedAtMs`、`appVersion`、`ui`（屏幕/DPR/刷新率/文字缩放）、`environment`（系统、型号、Android API 或 Windows 版本、构建模式）、`telemetry`（指针类型/阶段/压感/倾斜统计、最近事件、帧耗时 p50/p95、笔迹计数）、`pdfProbe`（页数、打开/渲染耗时、每页引擎尺寸 vs fixture 期望）。

不包含：正文、提示词、API Key、令牌、完整文件路径。

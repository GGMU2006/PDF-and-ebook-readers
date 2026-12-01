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
| 本机 Flutter 测试 | **真实依赖未执行**（Windows 缺 VS C++，pdfrx native asset 无法编译）；使用临时 stub 时 app 21 + reader_pdf 3 通过 | `flutter test` 日志 |
| Flutter 测试（CI） | **通过**：domain 30 + ink 7 + app 19 + reader_pdf 3（0.1.0+1 阶段） | [run #3](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46689288222) |
| Flutter 测试（CI，0.1.1+2） | **通过**：domain 30 + ink 7 + app 21 + reader_pdf 3（新增遥测测试） | [run #6](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46694770519) |
| 首轮真机 APK | 0.1.0+1 / versionCode 1；23,904,090 bytes；SHA-256 `AD813FCC25023C7ABA60F30EF1AA487CB90E5D9B829222DFB1FC3DB2D6FDD077` | 用户平板实测 |
| 修复版 APK | 0.1.1+2 / versionCode 2；23,904,094 bytes；SHA-256 `0F2B5B1A48BD1D31527FE7DAF61ABC274877D6784DA0513239FD73EC7C013752` | `flutter build apk --release --target-platform android-arm64` |
| APK 身份 | `com.ggmu2006.pdfreader`，versionName 0.1.1 / code 2，minSdk 24，targetSdk 36，label “PDF Reader” | `aapt2 dump badging` |
| APK 权限/资源 | 无 INTERNET 权限；`assets/flutter_assets/assets/fixtures/g0-basic.pdf`、`libpdfium.so`、`libpdfrx_pdfium_gate.so` 存在 | `aapt2 dump permissions`、`tar -tf` |

## 目标设备登记

| 字段 | 值 |
| --- | --- |
| 华为平板 | HUAWEI MatePad Air（型号 DBY2-W00） |
| HarmonyOS 版本 | 4.2.0.252(C00E100R3P5) |
| Android API / 内核 | API 31（Android 12），`androidRelease=12`，8 核 |
| 屏幕 | 逻辑 1244.44 × 817.78，DPR 2.25，刷新率约 120 Hz（物理约 2800 × 1840） |
| 系统 WebView 版本 | **待填**（设置 → 应用 → Android System WebView） |
| 手写笔 | HUAWEI M-Pencil 3 |
| 是否可安装 APK | 是；0.1.0+1 release 内测包安装并运行 |

## 首轮真机反馈（0.1.0+1，2026-12-02）

用户回传诊断 JSON 与主观反馈。**不是完整 G0 报告**：报告中没有 `pdfProbe`，WebView 版本也未采集。

| 项 | 实测值/反馈 |
| --- | --- |
| 运行时长 | 324,665 ms（约 5.4 分钟） |
| 笔迹 | 41 条；13,965 个采样点；单条最长 2,349 点 |
| 指针 | 采样窗口内全部为 `stylus`；倾斜值存在（约 0.513 rad） |
| 压感 | 窗口内 move 压力约 0.50（连续），说明压感事件可用 |
| 帧耗时（600 帧） | build p50 420 µs / p95 3,288 µs；raster p50 1,397 µs / p95 6,156 µs；total p50 2,186 µs / p95 12,391 µs |
| 主观体验 | 笔迹跟手、无误触翻页、压感明显、笔迹在原位、无其他问题 |
| 缺失 | 未运行 PDF 探测；WebView 版本未知；未做 30 分钟长时掌触与高速摄像延迟测量 |

首轮诊断实现的统计缺陷（已在 0.1.1+2 修复）：

- 压感 min/max 只统计 `down/up`，导致把抬手时的低压力计入，报告出现 0.0427 的无意义范围；现改为只统计已接受的 `move`。
- 最近指针环形缓冲区被长笔迹的 move 淹没，`down/up` 被挤掉；现固定保留 `down/up/cancel`，move 按 1/8 采样。
- 诊断页不会自动跑 PDF 探测，用户容易忘记；0.1.1+2 进入诊断页会自动运行一次。

## G0 状态矩阵

| 验证 | 状态 | 说明 |
| --- | --- | --- |
| G0-1 平台与 WebView | **部分通过** | release APK 在 MatePad Air / HarmonyOS 4.2 / Android API 31 / 120 Hz 上安装运行约 5.4 分钟，未在报告中看到崩溃；Stylus 事件、PDF 阅读与手写链路可用；无 INTERNET 权限。WebView 版本未采集 |
| G0-2 手写 | **部分通过（主观）** | M-Pencil 3 上跟手、压感明显、无误触翻页、切页/旋转后笔迹在原位；单条长笔迹 2,349 点；p95 total 12.4 ms @120 Hz。仍缺 30 分钟长时掌触、断笔/拖尾观察与高速摄像延迟数据；无原生低延迟预览、局部擦除/套索 |
| G0-3 坐标与导出 | **部分** | `PageGeometry` 单元测试覆盖旋转/CropBox/UserUnit；真机上用户反馈笔迹在原位；首轮报告缺 PDF 几何探测，导出尚未实现 |
| G0-4 EPUB 与定版 | **未开始** | 无 EPUB 运行时、无定版 PDF |
| G0-5 翻页与输入 | **未开始** | 无卷页动画、无双页 |
| G0-6 数据与插件 | **部分** | 5 个 Schema、正反例、Node/Dart 校验通过；`.readerpack` 导入导出和插件未实现 |

## 已知限制

1. pdfrx 3.2.0 只暴露旋转后的页面宽高与旋转，**不暴露原始 MediaBox/CropBox/UserUnit**。M0 用 fixture 清单提供几何；任意用户 PDF 的几何抽取是 G0-3 的下一项任务。
2. 手写坐标按 CropBox 左上角显示空间换算，fixture 页面均为 0 原点、UserUnit=1；CropBox 偏移/非默认 UserUnit 只有单元测试，没有真机视觉验证。
3. 笔记不持久化；进程重启后丢失。诊断报告只保存环境/统计，不保存正文。
4. 没有导出、没有 EPUB、没有 AI、没有 Windows 客户端和浏览器插件。
5. Release APK 使用 debug 签名，仅供内测；0.1.1+2 是诊断修复包，不是正式发布版。
6. 本机 Windows 缺 VS C++ 工具链；真实 pdfrx 依赖的 Flutter 测试在 CI Linux 运行（run #3 通过）。临时 stub 只用于本机 Widget 逻辑自测，未提交。
7. 首轮真机只做了短时主观测试；G0-2 的延迟/长时掌触验收仍需按第 12 节方法测量。

## 下一轮真机操作（0.1.1+2）

1. 安装修复版 APK（可覆盖 0.1.0+1；签名相同）。
2. 打开“打开内置 PDF 样本”，继续短时书写/切页/旋转；如条件允许，补一次 30 分钟长时掌触测试。
3. 直接进入“G0 诊断与报告”：**PDF 探测现在会自动运行一次**；等待完成后再复制 JSON。
4. 把 JSON 与系统 WebView 版本反馈；如出现断笔、拖尾、掌触误画，记录发生页面和操作。
5. 暂停条件：出现无法取消的掌触墨迹、已保存笔迹丢失、坐标明显错位或 PDF 页尺寸/旋转不匹配时，停止扩展功能，先修 G0-2/G0-3。

## 报告中的字段

诊断 JSON 包含：`reportVersion`、`generatedAtMs`、`appVersion`、`ui`（屏幕/DPR/刷新率/文字缩放）、`environment`（系统、型号、Android API 或 Windows 版本、构建模式）、`telemetry`（指针类型/阶段/压感/倾斜统计、采样后的最近事件、帧耗时 p50/p95、笔迹计数）、`pdfProbe`（页数、打开/渲染耗时、每页引擎尺寸 vs fixture 期望）。

0.1.1+2 的指针统计中：`entries` 是总事件数；`recentPointers` 是采样日志（move 1/8，down/up/cancel 全保留）；`pressureMin/Max` 只取已接受的 move。不包含：正文、提示词、API Key、令牌、完整文件路径。

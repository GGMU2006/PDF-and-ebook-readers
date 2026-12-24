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
| 本机 Flutter 测试 | M0 使用临时 stub 时 app 21 + reader_pdf 3；M1 的 storage/app 依赖 sqlite3 native asset，本机未运行 | `flutter test` 日志 |
| Flutter 测试（CI） | **通过**：domain 30 + ink 7 + app 19 + reader_pdf 3（0.1.0+1 阶段） | [run #3](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46689288222) |
| Flutter 测试（CI，0.1.1+2） | **通过**：domain 30 + ink 7 + app 21 + reader_pdf 3（新增遥测测试） | [run #6](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46694770519) |
| Flutter 测试（CI，M1 0.2.0+3） | **通过**：domain 30 + ink 7 + app 22 + reader_pdf 3 + storage 4 = 66 | [run #10](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46706257422) |
| Flutter 测试（CI，M4.1 0.8.0+10） | **通过**：domain 30 + ink 7 + app 29 + reader_pdf 6 + storage 8 = 80 | [run #35](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51626858932) |
| 首轮真机 APK | 0.1.0+1 / versionCode 1；23,904,090 bytes；SHA-256 `AD813FCC25023C7ABA60F30EF1AA487CB90E5D9B829222DFB1FC3DB2D6FDD077` | 用户平板实测 |
| 修复版 APK | 0.1.1+2 / versionCode 2；23,904,094 bytes；SHA-256 `0F2B5B1A48BD1D31527FE7DAF61ABC274877D6784DA0513239FD73EC7C013752` | `flutter build apk --release --target-platform android-arm64` |
| M1 APK | 0.2.0+3 / versionCode 3；27,050,995 bytes；SHA-256 `DAD3ED57917232F0F811765A9188C1716A0095CDCA38705482AAD5DE45381649`；含 libsqlite3/pdfium；无 INTERNET | 构建 + `aapt2`/`tar -tf` |
| M4.1 画笔设置 APK | 0.8.0+10 / versionCode 10；27,737,517 bytes；SHA-256 `050E30BFA50DB5B4CBCCCDF5042C17F0E78A8CFE0E32BE7751EAD40BD756DCB6`；含 libsqlite3/pdfium；无 INTERNET | 构建 + 真机安装 |
| APK 身份 | `com.ggmu2006.pdfreader`，versionName 0.8.0 / code 10，minSdk 24，targetSdk 36，label “PDF Reader” | `aapt2 dump badging` |
| APK 权限/资源 | 无 INTERNET 权限；`assets/flutter_assets/assets/fixtures/g0-basic.pdf`、`libpdfium.so`、`libpdfrx_pdfium_gate.so` 存在 | `aapt2 dump permissions`、`tar -tf` |

## 目标设备登记

| 字段 | 值 |
| --- | --- |
| 华为平板 | HUAWEI MatePad Air（型号 DBY2-W00） |
| HarmonyOS 版本 | 4.2.0.252(C00E100R3P5) |
| Android API / 内核 | API 31（Android 12），`androidRelease=12`，8 核 |
| 屏幕 | 逻辑 1244.44 × 817.78，DPR 2.25，刷新率约 120 Hz（物理约 2800 × 1840） |
| 系统 WebView 版本 | Huawei WebView **114.0.5.302**（设置 → 应用和服务 → 应用管理 → Huawei WebView） |
| 手写笔 | HUAWEI M-Pencil 3 |
| 是否可安装 APK | 是；0.1.0+1、0.1.1+2、0.2.0+3、0.3.1+5、0.4.0+6、0.5.0+7、0.6.0+8、0.7.0+9、0.8.0+10 release 内测包均安装并运行 |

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

## 第二轮真机探测（0.1.1+2，2026-12-02）

- ADB 未建立连接（设备仅暴露 MTP/WPD）；通过 Windows MTP 从
  `/storage/emulated/0/Android/data/com.ggmu2006.pdfreader/files/g0-report-2026-12-01T17-02-44-889264Z.json`
  拉取报告，未修改设备数据。
- 本报告包含自动 PDF 探测，修复后的指针统计也生效。

| 项 | 实测值 |
| --- | --- |
| appVersion | 0.1.1+2 |
| PDF 探测 | 3 页；open 25 ms；render 14 ms（800 px 宽）；`geometryMatches=true` |
| 页面几何 | 3 页 engine 尺寸/旋转与 fixture 期望全部一致；page 3 为 842×595 / rotation 90 |
| 指针 | 总事件 17,900；down 154 / move 17,606 / up 140；stylus 17,886 / touch 14；压感 0.0142–0.9999；倾斜样本 17,606；最近日志 200 条保留 down/move/up |
| 笔迹 | 123 条；14,930 个采样；最长单笔 923 点 |
| 帧耗时（600 帧） | build p50 242 / p95 1,108 µs；raster p50 1,638 / p95 9,050 µs；total p50 2,184 / p95 13,989 µs |
| 结论 | 自动探测与 3 页几何（含旋转 90°）通过；修复后的统计合理；短时无崩溃。WebView 版本仍未知，30 分钟长测未做 |

## M1 验证（用户手测）

M1 新增书库、PDF 导入、SQLite 持久化与阅读位置恢复。代码与 APK 已构建，CI run #10 通过（66 tests）。**2026-12-02 用户手动测试反馈“测试过，没问题”**；未提供逐项日志、截图或报告，因此下表按“用户整体反馈”记录，不把未单独说明的边界项当作已逐项验证。

| 项目 | 状态 |
| --- | --- |
| 用户按上一轮清单手动测试（导入、书库、打开/翻页、重开恢复等） | 通过（用户口头反馈；未提供逐项日志） |
| 重复导入同一文件去重、文件被删除/缺失等边界 | 未单独记录 |
| SQLite native asset（libsqlite3） | APK 已打包；CI 仓库测试通过；用户手测未报错 |

已知边界（M1 阶段）：导入 PDF 仅只读查看；schemaVersion=1 无迁移/备份/删除；阅读位置只保存 PDF 页索引。M2 预览已改为原生几何 + 手写。

## M2 预览（原生几何 + 导入 PDF 手写，已真机）

M2 预览最初用 `pdfium_dart` FFI 抽取几何，但 0.3.0+4 在真机打开导入 PDF 时触发 `Cannot invoke native callback from a different isolate` native crash。0.3.1+5 改用纯 Dart 的 `dart_mupdf_donut` 解析 MediaBox/CropBox/旋转/`UserUnit`；这是对原 PDFium FFI 方案的明确偏离。导入 PDF 使用真实几何 + `PageCanvas`/`InkController` 手写；0.4.0+6 起笔迹按页持久化；0.5.0+7 增加书库备份/删除/合并恢复。

| 项目 | 状态 |
| --- | --- |
| 3 页 fixture 的 MediaBox/CropBox/旋转抽取 | **CI 通过**（纯 Dart 解析） |
| UserUnit 明文页字典 | **CI 通过**（最小 `/UserUnit 2` PDF）；非 1 页面拒绝手写 |
| schema v1→v2→v3 迁移 | **CI 通过** + 真机 v2 数据库已升到 `user_version=3` |
| M1 29 页旧文档懒抽取几何 | **真机通过**：抽取 29 条并保存，打开第 7 页 |
| 导入 PDF 手写/翻页 | **真机通过（手指）**：2 条笔迹，翻到第 8 页 |
| 笔迹持久化 | **真机通过**：第 8 页 1 条笔迹，强杀重开后仍为第 8 页、笔迹 1 条 |
| 书库备份/删除/恢复 | **真机通过**：备份 43,788,458 bytes；删除 29 页文档；恢复后两本回来，第 8 页 1 条笔迹恢复 |
| 退出重开恢复阅读位置 | **真机通过**：第 8 页恢复 |
| 469 页文档打开 | **真机通过**：打开第 20 页，无 crash |
| 带笔记 PDF 导出 | **真机通过**：29 页、7 条手指笔迹导出 887,180 bytes；`pypdf` 读 29 页且第 8 页文字可提取；`pypdfium2` 渲染可见笔迹 |
| 缩放按钮 / 适应页面 | **真机通过**：100% → 125% → 100%；首次打开保持 100% |
| 125% 缩放后书写 | **真机通过**：手指书写、复位 100% 后笔迹位置对齐，强杀重开后保留 |
| 画笔预设 | 0.7.0 真机验证蓝笔；0.8.0+10 已改为独立画笔设置（见下） |
| 双指捏合 / 拖动 | CI widget 测试通过；真机双指未执行 |
| 原生显示尺寸 vs pdfrx 渲染尺寸检查 | 已启用；本次两本文档通过 |
| 0.8.0+10 APK 安装 | **真机通过**（versionCode 10） |

已知边界：UserUnit≠1 只存储并拒绝手写；单页视图无连续滚动；恢复是合并语义、尚未做全量/回滚演练；导入 PDF 尚未用 M-Pencil 做压感验收；导出尚未覆盖 469 页大文档、高亮/压力宽度精修、进度/取消；`仅手写笔` 关闭时单指用于书写，捏合/拖动需用按钮。

## M4 缩放与画笔（0.7.0+9）

| 项目 | 状态 |
| --- | --- |
| 右上角放大/缩小/适应按钮与百分比 | **真机通过** |
| 100% 首次打开不误缩放 | **真机通过**（修复打开点击被手势竞技场识别为缩放） |
| 缩放后坐标映射/持久化 | **真机通过**：125% 下书写，复位 100% 后位置对齐，强杀重开保留 |
| 多画笔预设 | **真机通过**：蓝笔颜色持久化；钢笔/细笔/铅笔/红笔菜单可选 |
| 双指捏合 | CI widget 测试通过；真机未执行 |
| 鼠标滚轮 | 未真机验证 |
| 预设跨重启记忆 | 未实现（重启回默认钢笔） |

## M4.1 独立画笔设置（0.8.0+10）

| 项目 | 状态 |
| --- | --- |
| 画笔种类/粗细/颜色分开展示 | **真机通过**：底部面板含“画笔种类”“粗细”“颜色”三块 |
| 不显示额外参数（压力灵敏度/笔画稳定/出墨速度） | **真机通过**：面板无这些项 |
| 4 种笔型 + 8 色色板 + 0.5–12 pt 粗细 | 面板可见；铅笔+蓝色+9.0 pt 真机绘制生效（笔迹 46→47） |
| 高亮笔粗细/颜色 | 控件存在；未逐项真机验证 |
| 设置跨重启记忆 | 未实现（回默认钢笔/黑/1.8 pt） |

## M3 导出（带笔记 PDF，已真机）

`PdfExportService` 在 pdfrx 的 worker isolate 内通过 PDFium 追加笔迹路径并保存；不得从 UI isolate 直接调用 PDFium。导出保留原文字/页面对象，笔迹按压力分段生成矢量路径，高亮使用笔刷透明度。

| 项目 | 状态 |
| --- | --- |
| 29 页 / 7 条笔迹导出 | **真机通过**：887,180 bytes，`%PDF-1.7` |
| 外部读取文字 | **通过**：`pypdf` 29 页，第 8 页文字仍可提取 |
| 外部渲染笔迹 | **通过**：`pypdfium2` 渲染第 8 页可见笔迹 |
| 469 页大文档导出 | 未执行 |
| 高亮/压力宽度视觉精修 | 未专项验收 |
| 导出进度/取消/失败恢复 | 未实现 |

## G0 状态矩阵

| 验证 | 状态 | 说明 |
| --- | --- | --- |
| G0-1 平台与 WebView | **部分通过** | release APK 在 MatePad Air / HarmonyOS 4.2 / Android API 31 / 120 Hz 上安装运行；0.1.1+2 会话 17,900 个指针事件、123 条笔迹，未见崩溃；Stylus、PDF 阅读与手写链路可用；无 INTERNET 权限。WebView 版本已登记为 Huawei WebView 114.0.5.302；EPUB/复杂 HTML 尚未实测 |
| G0-2 手写 | **部分通过（短时）** | M-Pencil 3 上跟手、压感明显（0.014–0.9999）、无误触翻页、切页/旋转后笔迹在原位；123 条/14,930 采样，单笔最长 923 点；touch 14 次均未被当作笔。仍缺 30 分钟长时掌触、断笔/拖尾观察与高速摄像延迟数据；无原生低延迟预览、局部擦除/套索 |
| G0-3 坐标与导出 | **fixture 几何通过／导出未实现** | 0.1.1+2 PDF 探测显示 3 页引擎尺寸/旋转与 fixture 清单完全一致（含 page 3 的 `/Rotate 90`），用户反馈笔迹在原位；M2 已补任意 PDF 的 MediaBox/CropBox/UserUnit 解析与导入 PDF 手写，PDF 导出仍未实现 |
| G0-4 EPUB 与定版 | **未开始** | 无 EPUB 运行时、无定版 PDF |
| G0-5 翻页与输入 | **未开始** | 无卷页动画、无双页 |
| G0-6 数据与插件 | **部分** | 5 个 Schema、正反例、Node/Dart 校验通过；`.readerpack` 导入导出和插件未实现 |

## 已知限制

1. pdfrx 3.2.0 只暴露旋转后的页面宽高与旋转，不暴露原始 MediaBox/CropBox/UserUnit；M2 用纯 Dart 解析器补齐，但解析器对异常/加密 PDF 的覆盖仍需扩大。
2. 手写坐标按 CropBox 左上角显示空间换算，fixture 页面均为 0 原点、UserUnit=1；CropBox 偏移/非默认 UserUnit 只有单元测试，没有真机视觉验证。
3. 笔记不持久化；进程重启后丢失。诊断报告只保存环境/统计，不保存正文。
4. 没有导出、没有 EPUB、没有 AI、没有 Windows 客户端和浏览器插件。
5. Release APK 使用 debug 签名，仅供内测；0.1.1+2 是诊断修复包，不是正式发布版。
6. 本机 Windows 缺 VS C++ 工具链；真实 pdfrx 依赖的 Flutter 测试在 CI Linux 运行（0.1.1+2 的 [run #6](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46694770519) 通过）。临时 stub 只用于本机 Widget 逻辑自测，未提交。
7. 真机目前只有短时会话（首轮约 5.4 分钟；第二轮报告未记录独立时长）；G0-2 的 30 分钟长时掌触、断笔/拖尾与高速摄像延迟验收仍未做。
8. WebView 版本已登记为 Huawei WebView 114.0.5.302；尚未做 EPUB/复杂 HTML/MathML/脚注的 WebView 兼容性实测，不能仅凭版本号判断 EPUB 支持范围。
9. M1 已由用户手动测试并反馈“没问题”，但没有逐项日志/截图；重复导入去重、文件缺失、进程重启恢复等边界仍未单独记录。
10. M2–M4 已真机验证，但只用**手指**验证导入 PDF 笔迹，尚未用 M-Pencil 做压感/长时验收；UserUnit≠1 只存储并拒绝手写；橡皮/清空/撤销/重做尚未逐项真机点验；备份恢复是合并语义，尚未做全量/回滚演练；导出只测 29 页，尚未测 469 页大文档、高亮/压力精修和进度/取消；双指捏合仅 CI widget 测试，真机双指未执行；画笔设置的笔型/颜色/粗细重启不记忆，笔型只以透明度权重区分。0.3.0+4 的 PDFium FFI 版本会 native crash，已由 0.3.1+5 纯 Dart 解析修复；0.4.0+6 增加笔迹持久化；0.5.0+7 增加备份/删除/恢复；0.6.0+8 增加带笔记 PDF 导出；0.7.0+9 增加缩放/平移与画笔预设；0.8.0+10 将画笔种类、粗细、颜色拆开。

## 剩余真机操作

0.1.1+2 的短时书写、自动 PDF 探测与报告拉取已完成；WebView 版本已登记；M1 已由用户手测通过；M2 0.5.0+7 已完成 29/469 页、手指笔迹、强杀恢复、备份→删除→恢复；M3 0.6.0+8 已完成 29 页带笔记导出；M4 0.7.0+9 已完成缩放按钮、125% 书写和蓝笔持久化；M4.1 0.8.0+10 已完成独立画笔设置。还需：

1. 用 M-Pencil 在导入 PDF 上书写，检查压感、延迟、掌触误画/误翻页；真机双指捏合/拖动；再点验橡皮/清空/撤销/重做的落库，补 30 分钟长时记录。
2. 导出 469 页大文档，检查耗时/体积/进度与取消；精修高亮透明度和压力宽度；补“清空书库→全量恢复”和回滚演练。
3. EPUB 阶段用实际样本验证 Huawei WebView 114.0.5.302 的排版/脚注/MathML 支持；本轮 PDF/手写不依赖 WebView。
4. 暂停条件：出现无法取消的掌触墨迹、已保存笔迹丢失、坐标明显错位或 PDF 页尺寸/旋转不匹配时，停止扩展功能，先修 G0-2/G0-3。

## 报告中的字段

诊断 JSON 包含：`reportVersion`、`generatedAtMs`、`appVersion`、`ui`（屏幕/DPR/刷新率/文字缩放）、`environment`（系统、型号、Android API 或 Windows 版本、构建模式）、`telemetry`（指针类型/阶段/压感/倾斜统计、采样后的最近事件、帧耗时 p50/p95、笔迹计数）、`pdfProbe`（页数、打开/渲染耗时、每页引擎尺寸 vs fixture 期望）。

0.1.1+2 的指针统计中：`entries` 是总事件数；`recentPointers` 是采样日志（move 1/8，down/up/cancel 全保留）；`pressureMin/Max` 只取已接受的 move。不包含：正文、提示词、API Key、令牌、完整文件路径。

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
| Flutter 测试（CI，M5 0.9.0+11） | **通过**：domain 30 + ink 7 + app 30 + reader_epub 4 + reader_pdf 6 + storage 11 = 88 | [run #37](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51632664615) |
| Flutter 测试（CI，M5.1 0.9.1+12） | **通过**：domain 30 + ink 7 + app 30 + reader_epub 6 + reader_pdf 6 + storage 12 = 91 | [run #41](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51641018653) |
| Flutter 测试（CI，M6.2 0.11.1+15） | **通过**：domain 30 + ink 7 + app 32 + reader_epub 11 + reader_pdf 6 + storage 12 = 98（新增翻页笔迹时序 widget 测试） | [run #47](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51803675322) |
| Flutter 测试（CI，M7 0.12.0+16） | **通过**：domain 30 + ink 7 + app 32 + reader_epub 13 + reader_pdf 6 + storage 14 = 102（新增 EPUB 批注 CRUD、备份 v5/v4、v1→v5 迁移、2 个桥模型测试） | [run #53](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51811609177) |
| Flutter 测试（CI，M8 0.13.0+17） | **通过**：domain 30 + ink 7 + app 32 + reader_epub 14 + reader_pdf 6 + storage 14 = 103（新增 EPUB→PDF bridge page 模型测试） | [run #55](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51899666426) |
| Flutter 测试（CI，M9 0.14.0+18） | **通过**：domain 30 + ink 7 + app 32 + reader_epub 14 + reader_pdf 9 + storage 14 = 106（新增 3 个 JPEG 页 PDF 写入器测试） | [run #59](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51959567207) |
| 首轮真机 APK | 0.1.0+1 / versionCode 1；23,904,090 bytes；SHA-256 `AD813FCC25023C7ABA60F30EF1AA487CB90E5D9B829222DFB1FC3DB2D6FDD077` | 用户平板实测 |
| 修复版 APK | 0.1.1+2 / versionCode 2；23,904,094 bytes；SHA-256 `0F2B5B1A48BD1D31527FE7DAF61ABC274877D6784DA0513239FD73EC7C013752` | `flutter build apk --release --target-platform android-arm64` |
| M1 APK | 0.2.0+3 / versionCode 3；27,050,995 bytes；SHA-256 `DAD3ED57917232F0F811765A9188C1716A0095CDCA38705482AAD5DE45381649`；含 libsqlite3/pdfium；无 INTERNET | 构建 + `aapt2`/`tar -tf` |
| M5.1 EPUB 修复 APK | 0.9.1+12 / versionCode 12；28,422,043 bytes；SHA-256 `920657C1B82DBC53162D70D838E70D05B21F6EF5B582ADF4A836BFF8F5FCDDD2`；含 libsqlite3/pdfium、WebView 插件；无 INTERNET | 构建 + 真机真实书复验 |
| M6 UI 刷新 APK | 0.10.0+13 / versionCode 13；28,553,623 bytes；SHA-256 `C7FD1B5ED4B7C2AAFE1AF43AC3ACB9D81D0C1E48D7B565DA2E483635E5EF2011`；`adb install -r` 覆盖安装成功，原书库与阅读状态保留 | 构建 + 真机安装 |
| M6.1 缩放边界与真实封面 APK | 0.11.0+14 / versionCode 14；28,553,623 bytes；SHA-256 `669116505C2594FD6CBA610C3D4A2838DEB581F72774CD79841BFA641D2C31CB`；`adb install -r` 覆盖安装成功，原 6 本书与进度保留 | 构建 + 真机安装 |
| M6.2 翻页笔迹时序 APK | 0.11.1+15 / versionCode 15；28,553,623 bytes；SHA-256 `2369248E898279AE227D925A198989F6DD96692B1C9BA1B3ED05F866AE81A4B1`；`adb install -r` 覆盖 0.11.0+14，原 6 本书与阅读状态保留 | 构建 + 真机安装 |
| M7 EPUB 高亮批注 APK | 0.12.0+16 / versionCode 16；28,817,335 bytes；SHA-256 `F3F4A40ECD49968DF9A04D3FE33331AAF95F0644575446CAB2BCE76F7DC61C36`；`adb install -r` 覆盖 0.11.1+15，原 6 本书与阅读状态保留（v4→v5 迁移） | 构建 + 真机安装 |
| M8 EPUB 定版 PDF APK | 0.13.0+17 / versionCode 17；28,834,235 bytes；SHA-256 `8190967BAFDFF634EE6D8EBB700AA7B0CABF7E457A36FF303009271B562E66CF`；`adb install -r` 覆盖 0.12.0+16，原 6 本书与状态保留 | 构建 + 真机安装 |
| M9 EPUB PDF 清晰度/大书 APK | 0.14.0+18 / versionCode 18；28,834,235 bytes；SHA-256 `BA600C0B313DBA98C752C6BE9585D17F8C7E638337C9A3DC1A5D6AEDF070D107`；覆盖 0.13.0+17 后 6 本书与状态保留 | 构建 + 真机安装 |
| APK 身份 | `com.ggmu2006.pdfreader`，versionName 0.14.0 / code 18，minSdk 24，targetSdk 36，label “PDF Reader” | `aapt2 dump badging` / `dumpsys package` |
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
| 是否可安装 APK | 是；0.1.0+1、0.1.1+2、0.2.0+3、0.3.1+5、0.4.0+6、0.5.0+7、0.6.0+8、0.7.0+9、0.8.0+10、0.9.0+11、0.9.1+12、0.10.0+13、0.11.0+14、0.11.1+15、0.12.0+16、0.13.0+17、0.14.0+18 release 内测包均安装并运行 |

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
| 双指捏合 / 拖动 | **用户人工验收通过**（2026-12-25 对话）；CI widget 测试也通过 |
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
| 双指捏合 | CI widget 测试通过；**用户人工验收通过**（2026-12-25） |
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

## M5 EPUB 阅读（0.9.0+11）

| 项目 | 状态 |
| --- | --- |
| EPUB 导入校验 | **真机通过**：EPUB 2/3 自制样本导入；ZIP/mimetype/container/OPF 校验；加密/DRM 拒绝 |
| 阅读渲染 | **真机通过**：Huawei WebView 114.0.5.302 + foliate-js；中文正文显示 |
| 目录 / 翻页 | **真机通过**：3 项目录；下一页 68%；目录跳第三章 100%（EPUB2）、跳第二章 68%（EPUB3） |
| 字号 / 主题 | **真机通过**：字号 120%、羊皮纸主题生效 |
| CFI 阅读位置恢复 | **真机通过**：返回再打开恢复第三章/100%/120%/羊皮纸；库行显示“已读 100%” |
| 备份含 EPUB | **真机检查**：schema 4、2 个 `.epub`、2 行 EPUB 状态（43,976,749 bytes） |
| EPUB 备份→删除→恢复 | **真机通过**：删除 EPUB3 后恢复最新备份，EPUB3 回来并显示已读 68% |
| 旧 v3 备份兼容 | storage 测试通过（跳过新表合并） |
| 真实 EPUB 图片 | **真机通过**（0.9.1+12）：9.2 MB《回到马克思》版权信息页马克思像/故居照片正常；原缺失图片 manifest 项已从 ZIP 补全 |
| 真实 EPUB 书名 | **真机通过**：无 OPF title 的书回退 NCX docTitle 为“回到马克思”；库中旧“未命名 EPUB”自动修复，重开仍为“回到马克思” |
| WebView 114 兼容 | `Object.groupBy`/`Map.groupBy` 已补 polyfill；CSP 限制书籍脚本 |
| 图片 | **真机通过**（0.9.1+12，真实书马克思像/故居照片）；脚注/复杂排版/固定版式/大文件未验证 |
| EPUB 选文/高亮/文字批注 | **真机通过（M7 0.12.0+16）**；手写卡片/搜索未实现 |

## M6 UI 刷新（0.10.0+13）

仅改 `apps/reader/lib/src/` 展示层与版本号；不改 PDF 坐标、笔迹 schema、存储迁移、导出或 EPUB runtime。

| 项目 | 状态 |
| --- | --- |
| 安装与数据保留 | **真机通过**：`adb install -r` 覆盖 0.10.0+13；设备报告 versionName `0.10.0` / versionCode `13`，原书库 6 本与阅读状态仍显示 |
| 书库 | **真机截图确认**：暖纸主题、两列书卡、初始字封面、进度条、顶部并排导入按钮；UI dump 不再有进度条数字前缀 |
| PDF 阅读器 | **真机截图确认**：G0 样本与 29 页《历史哲学论纲》分别打开，带文字工具组、画笔色点/粗细、导出按钮、底部页码胶囊与进度条 |
| 画笔设置 | **真机截图确认**：笔触预览、4 种笔型、粗细胶囊、8 色色板；修复底部面板全高问题后复验 |
| EPUB | **真机截图确认**：`回到马克思` 的阅读页、目录面板（63 项）、显示设置面板；顶部有文字按钮与底部进度条 |
| 自动检查 | 本机：`dart run melos analyze` 全绿；`dart format --set-exit-if-changed apps/reader/lib apps/reader/test` 通过；`dart test packages/domain packages/ink` 37 项通过；`pnpm.cmd check`、fixture check 通过。**CI run #43**（[51646885017](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51646885017)，head `84b5cb3`）Contracts + Dart and Flutter 全部 success |
| Flutter widget tests | **CI 通过**：run #43 的 `dart run melos test` 91 tests 通过（30+7+30+6+6+12）；本机未执行（缺 Visual Studio C++ 工具链，`pdfium_dart` 原生资源构建失败） |
| 回归边界 | 本轮只做 UI 展示层优化；未重跑长时手写、导出、备份恢复、EPUB 真机完整回归，旧证据不重复计为本轮结果 |

## M6.1 缩放边界与真实封面（0.11.0+14）

| 项目 | 状态 |
| --- | --- |
| 安装与数据保留 | **真机通过**：`adb install -r` 覆盖 0.11.0+14；设备报告 versionName `0.11.0` / versionCode `14`，书库仍为 6 本且阅读状态保留 |
| 真实封面（PDF） | **真机截图确认**：`历史哲学论纲` 与 `西方马克思主义哲学的历史逻辑` 首屏覆盖了首字占位，显示文件第一页缩略图；PDF 由 `PdfrxDocumentHandle` 渲染第 1 页 |
| 真实封面（EPUB） | **真机截图确认**：`对倒`、`回到马克思` 显示内嵌封面（真实《回到马克思》封面来自其封面页图片）；`山中读书` EPUB2/3 示例无封面图，按预期回退首字占位 |
| 封面缓存 | `BookCoverStore` 缓存到 `library/.cover-cache/<sha256>.cover`（内容哈希，不改 schema）；备份不包含该目录，恢复后可按原文件重建 |
| 缩放最小值 | **真机截图确认**：100% 时继续点缩小仍为 `100%`；最小缩放 1.0 = fit page |
| 缩放平移边界 | **真机截图确认**：29 页 PDF 100% → 125% → 向页外大范围拖动后页面边缘贴在视口边缘、页面仍在视野内 → 缩小回 100% 居中；100% 再缩小仍为 100% |
| 自动检查（本机） | `dart run melos analyze` 全绿；format 通过；纯 Dart 37 tests 通过；`flutter test packages/reader_epub/test/epub_cover_test.dart packages/reader_epub/test/epub_inspect_test.dart` 11 tests 通过；contracts/fixtures 通过 |
| CI | **run #45 全绿**（[51648851467](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51648851467)，head `d6a7e45`）：Contracts + Dart and Flutter success；`dart run melos test` 97 tests 通过（30+7+31+11+6+12），包含新增的缩放边界与 EPUB 封面测试 |
| 回归边界 | 本轮未改 PDF 坐标/笔迹 schema/导出/EPUB runtime；未重跑长时手写、导出、备份恢复或 EPUB 阅读整链；双指边界的专项真机点验未做（widget 逻辑测试通过） |

## M6.2 翻页笔迹时序（0.11.1+15）

| 项目 | 状态 |
| --- | --- |
| 用户反馈复现 | 翻页时新页笔迹在页面图片加载完成前出现；根因是 `PageCanvas` 按页重建后 `_image == null` 时 painter 仍绘制笔迹 |
| 修复 | `_PagePainter.showInk = _image != null && _imagePage == pageIndex`；保存/进行中的笔迹均仅在当前页图片就绪后绘制；重新渲染同一页（放大）不被隐藏 |
| 自动化 | **CI 通过**：新增 widget 测试用 `Completer<ui.Image>` 延迟 `loadPageImage`，验证加载前 `showInk=false`、加载后 `showInk=true`；CI run #47，98 tests 全绿 |
| 真机 | **通过**：0.11.1+15 覆盖安装，versionName `0.11.1` / versionCode `15`，6 本书与进度保留；G0 样本第 2 页临时 1 条笔迹，回第 1 页再翻回，页面正常且笔迹叠加；撤销后笔迹 0；恢复“仅手写笔”设置并返回书库 |
| 证据边界 | 设备无 `screenrecord`，未逐帧录屏；绘制顺序由可控异步 widget 测试锁定 |
| 回归边界 | 未改笔迹 schema/坐标/持久化/导出；只改 `PageCanvas` 绘制门控与版本号 |

## M7 EPUB 选文/高亮/文字批注（0.12.0+16）

| 项目 | 状态 |
| --- | --- |
| 选文 | **真机通过（EPUB 3 示例 + 《回到马克思》）**：长按正文出现系统选区及 Flutter 浮条「高亮 / 批注 / 取消选择」，显示选文摘录 |
| 高亮 | **真机通过**：快捷高亮默认金黄；编辑面板 4 色（金黄/草绿/天蓝/玫瑰）可改色；`Overlayer.highlight` 画 SVG 高亮；改色后黄色变绿 |
| 批注 | **真机通过**：编辑面板输入 `m7note` → 列表 1 条 → 退出重开仍显示；点高亮重新打开编辑面板；删除后恢复无批注 |
| CFI 锚点 | **真机通过**：选文生成 `epubcfi(...)` range，存储 `exactQuote`、前后 40 字上下文；未做 CFI 重解析后的原文核对/待关联提示 |
| 重排 | **真机通过**：字号 100%→125% 后高亮随文字移动到新换行处；恢复 100% |
| 批注列表 | **真机通过**：从第 3 章 100% 打开第 2 章批注行后跳回第二章 68%；列表含引用、批注、编辑入口 |
| 持久化/迁移 | **通过**：schema v5 `epub_text_annotations`，v4→v5 覆盖安装后 6 本原书保留；同版本同 CFI 去重；更新只改颜色/批注并 revision+1；文档删除级联 |
| 备份 | **storage 测试通过**：schema v5 备份包含批注并可恢复；schema v4 旧备份可恢复（无批注表）；schema v3 旧备份仍可恢复；备份→删除→恢复真机未重做 |
| CI | **run #53 全绿**（[51811609177](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/51811609177)，head `21e6b8c`）：Contracts + Dart and Flutter success；102 tests（30+7+32+13+6+14） |
| 证据边界 | 选区手柄拖动、跨页长选文、列表搜索/排序、批注导出、撤销删除未验证；ResizeObserver 良性警告已过滤（避免错误横幅） |

## M8 EPUB 定版 PDF 与手写（0.13.0+17）

| 项目 | 状态 |
| --- | --- |
| 入口 | **真机通过**：EPUB AppBar「导出」→ 说明当前字号/主题、图像型 PDF →「当前章节」/「整本书」；进度遮罩显示 N 页与百分比，有取消按钮，导出时其他 AppBar 操作禁用 |
| 示例 EPUB 3（release） | **真机通过**：从 68% 整本导出 3 页；打开新 PDF 第 1 页是第一章正文；原 EPUB 仍已读 68%；成功后书库 7 本，删除测试文档后回 6 本 |
| 当前章节 | **真机通过**：《回到马克思》第四版序言 1 页，正文与彩色标题正确；第三版序言 11 页，首尾页正文正确；TOC 的「版权信息」指向文字 section，下一页图片 section 单独导出（各 1 页）均正确 |
| 页面封装 | **通过**：pypdf 读 11 页，全部 595×833 pt、每页 1 张 1840×2575 图片；11 页文件 16,572,674 bytes；无空白首帧（第一版曾空白，软件层 draw 延 120ms 后修复） |
| 图片与手写 | **真机通过**：马克思像与特里尔故居照片正确保留；在 debug 构建的示例生成 PDF 上关闭「仅手写笔」手指写 1 条，笔迹计数 1；复用现有 PDF 手写工具 |
| 恢复/清理 | **真机通过**：导出前 CFI、fraction、章节标签在成功/退出后恢复；最终书库 6 本书、EPUB3 示例 68%、回到马克思第四版序言 0%；临时导出目录在 finally 删除（成功路径观察，失败路径仅代码） |
| 手写→带笔记导出闭环 | **真机通过（release 0.13.0+17）**：示例生成 PDF 写 1 条 →「导出带笔记 PDF」→ 系统下载目录保存 735,772 bytes → 提示「带笔记 PDF 已导出」；pypdf 3 页、pypdfium2 渲染第 1 页可见笔迹；之后删除测试文件与生成 PDF，书库 6 本 |
| 数据/权限 | 无 schema 变化（仍 v5）；未新增 INTERNET 权限，CSP 仍 `script-src 'self'`；新 PDF 通过 `readPdfPageGeometries` 与 `importPdf` 入书库 |
| 未验证 | 取消按钮真机命中、失败恢复、整本 9.2MB 真实书、真实书/多页手写 PDF 导出、文字型可搜索 PDF；逐页图像上限/内存未知 |

## M9 定版 PDF 清晰度与大书可靠性（0.14.0+18）

| 项目 | 状态 |
| --- | --- |
| 清晰度选项 | **真机通过**：导出确认框显示「导出清晰度」标准/高清，默认标准；标准 1240 px/页 + JPEG 80，高清原始宽度 + JPEG 86；可与当前章节/整本书一起选择；成功文案显示清晰度 |
| 标准 vs 高清 | **真机通过（竖屏）**：第三版序言 11 页标准 4,173,733 bytes，像素图 1240×1735、页面 595×833（旧高清 16,572,674 bytes，约 −75%）；横屏高清 1 页 119,561 bytes、2800×1615、页面 595×343；放大可读 |
| 流式写入 | **通过**：`reader_pdf.writeJpegPagesPdf` 顺序写 PDF 1.4（JPEG DCTDecode + xref），每次只读一页；新增 3 个纯 Dart 测试：两页 4×3 JPEG→595×446 几何、空列表、坏 JPEG 清理残缺文件；pypdf/pypdfium2 均可读生成文件 |
| 整本真实书 | **真机通过（debug 0.14.0+18）**：9.2 MB《回到马克思》标准清晰度整本 **568 页 / 216,515,297 bytes**；pypdf 与 pypdfium2 均 568 页；抽查第 1/2/101/284/568 页 MediaBox 595×833 且渲染非空白；约 5 分钟（22:00:18 43 页 → 22:05:11 完成），无 OOM/崩溃 |
| 手写→导出 | **真机通过（standard 3 页）**：打开新写入器生成 PDF → 关「仅手写笔」→ 写 1 条 → 导出带笔记 PDF 97,036 bytes（原 94,614）；page1 content 31→16,620 bytes；pypdfium2 可见黑色笔迹 |
| 取消/收尾 | **真机通过（0.13.0+17 release）**：11 页导出开始约 500ms 后点「取消生成」→「已取消导出」、回第三版序言 0%、书库未新增；M9 在循环结束后的恢复/写 PDF 阶段用 `_exportFinalizing` 禁用取消并显示「正在完成 PDF…」 |
| release 冒烟 | **通过**：0.14.0+18 覆盖安装后 6 本书与状态保留；示例 EPUB3 standard 整本 3 页成功；原进度 68% 保持；最终书库 6 本、回到马克思第四版序言 0%、自动旋转恢复 |
| 未验证 | 失败注入/UI 级失败回放、峰值内存、真实书/多页手写导出、文字型可搜索 PDF、来源关联；失败仅验证写入器坏 JPEG 清理 |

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
| G0-1 平台与 WebView | **通过（M5 真机）** | release APK 在 MatePad Air / HarmonyOS 4.2 / Android API 31 / 120 Hz 上安装运行；0.1.1+2 会话 17,900 个指针事件、123 条笔迹，未见崩溃；Stylus、PDF 阅读与手写链路可用；无 INTERNET 权限。Huawei WebView 114.0.5.302 已实测 EPUB 2/3 阅读；复杂 HTML 仍有风险 |
| G0-2 手写 | **短时 + 用户人工验收；长时待补** | M-Pencil 3 上跟手、压感明显、无误触翻页、切页/旋转后笔迹在原位；123 条/14,930 采样，单笔最长 923 点；用户 2026-12-25 确认 M-Pencil 导入 PDF 书写/导出、真机双指缩放通过；仍缺 30 分钟长时掌触、断笔/拖尾观察与高速摄像延迟数据；无原生低延迟预览、局部擦除/套索 |
| G0-3 坐标与导出 | **fixture 几何通过／导出真机通过** | 0.1.1+2 PDF 探测显示 3 页引擎尺寸/旋转与 fixture 清单完全一致；M2 已补任意 PDF 的 MediaBox/CropBox/UserUnit 解析与导入 PDF 手写；M3 0.6.0+8 带笔记 PDF 导出通过 29 页真机与外部渲染验证（469 页未测） |
| G0-4 EPUB 与定版 | **部分通过（M5 只读 + M7 文字批注 + M8/M9 图像型定版 PDF）** | EPUB 2/3 导入、阅读、目录、字号/主题、CFI 恢复、备份、选文高亮/文字批注、当前章节/整本逐页图像 PDF 与手写复用已真机通过；标准/高清和真实书整本 568 页已导出；无文字型可搜索 PDF、搜索、脚注、固定版式 EPUB；复杂排版未验证 |
| G0-5 翻页与输入 | **部分** | 有缩放/平移与上下页按钮；无卷页动画、无双页、无滚轮真机验证 |
| G0-6 数据与插件 | **部分** | contract 正反例、Node/Dart 校验通过；schema v5、离线备份；`.readerpack` 导入导出和插件未实现 |

## 已知限制

1. pdfrx 3.2.0 只暴露旋转后的页面宽高与旋转，不暴露原始 MediaBox/CropBox/UserUnit；M2 用纯 Dart 解析器补齐，但解析器对异常/加密 PDF 的覆盖仍需扩大。
2. 手写坐标按 CropBox 左上角显示空间换算，fixture 页面均为 0 原点、UserUnit=1；CropBox 偏移/非默认 UserUnit 只有单元测试，没有真机视觉验证。
3. PDF 笔迹、阅读位置、EPUB CFI/字号/主题/选文高亮/文字批注已持久化；PDF 文字批注尚未实现。诊断报告只保存环境/统计，不保存正文。
4. EPUB 已有图像型定版 PDF 导出与手写复用（M8/M9）：标准 11 页 4.17 MB、真实书整本 568 页 216.5 MB（约 5 分钟）；文字不可选/搜索；没有 AI、Windows 客户端和浏览器插件，也没有文字型 EPUB→PDF。
5. Release APK 使用 debug 签名，仅供内测；0.1.1+2 是诊断修复包，不是正式发布版。
6. 本机 Windows 缺 VS C++ 工具链；真实 pdfrx 依赖的 Flutter 测试在 CI Linux 运行（0.1.1+2 的 [run #6](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/runs/46694770519) 通过）。临时 stub 只用于本机 Widget 逻辑自测，未提交。
7. 真机目前只有短时会话（首轮约 5.4 分钟；第二轮报告未记录独立时长）；G0-2 的 30 分钟长时掌触、断笔/拖尾与高速摄像延迟验收仍未做。
8. WebView 版本为 Huawei WebView 114.0.5.302；自制 EPUB 2/3 样本与真实《回到马克思》已验证基础渲染、目录、字号/主题、CFI、图片与文字批注，但脚注、MathML、复杂排版、固定版式和大书籍未测，不能仅凭版本号判断 EPUB 支持范围。
9. M1 已由用户手动测试并反馈“没问题”，但没有逐项日志/截图；重复导入去重、文件缺失、进程重启恢复等边界仍未单独记录。
10. M2–M5、M7、M8 与 M9 已真机验证；用户 2026-12-25 人工验收 M-Pencil 导入 PDF 书写/导出与真机双指缩放通过。仍缺：M-Pencil 30 分钟长时、橡皮/清空/撤销/重做逐项真机点验、备份全量/回滚演练、469 页 PDF 导出与进度/取消；画笔设置的笔型/颜色/粗细重启不记忆，笔型只以透明度权重区分。EPUB 已支持选文高亮/文字批注（M7）、图像型定版 PDF 导出/手写复用/示例手写导出（M8）和标准/高清/整本 568 页（M9），但仍无文字型可搜索导出、搜索、脚注、固定版式 EPUB；取消真机通过，失败注入未测；M7 未用 exactQuote/上下文做 CFI 重解析后的核对。0.3.0+4 的 PDFium FFI 版本会 native crash，已由 0.3.1+5 纯 Dart 解析修复；0.4.0+6 增加笔迹持久化；0.5.0+7 增加备份/删除/恢复；0.6.0+8 增加带笔记 PDF 导出；0.7.0+9 增加缩放/平移与画笔预设；0.8.0+10 将画笔种类、粗细、颜色拆开；0.9.0+11 增加 EPUB 最小阅读流程；0.9.1+12 修复真实 EPUB 图片与书名；0.10.0+13/ui、0.11.0+14 缩放与封面、0.11.1+15 翻页笔迹时序、0.12.0+16 增加 EPUB 选文高亮与文字批注、0.13.0+17 增加 EPUB 图像型定版 PDF 与手写复用、0.14.0+18 增加清晰度选项与流式 PDF 写入。

## 剩余真机操作

0.1.1+2 的短时书写、自动 PDF 探测与报告拉取已完成；WebView 版本已登记；M1 已由用户手测通过；M2 0.5.0+7 已完成 29/469 页、手指笔迹、强杀恢复、备份→删除→恢复；M3 0.6.0+8 已完成 29 页带笔记导出；M4/M4.1 已完成缩放与画笔设置并由用户人工验收 M-Pencil/双指；M5 0.9.0+11 完成 EPUB 2/3 最小阅读。还需：

1. M9 已落地清晰度选项（标准/高清）、Dart 流式 PDF 写入和整本 568 页；下一步补文字型可搜索导出、来源关联/设置元数据、失败注入与峰值内存、按页码/TOC 选范围，并对真实书/多页手写导出做验收。之后是搜索、脚注/复杂排版/固定版式 EPUB 与更多真实书。
2. 导出 469 页大文档，检查耗时/体积/进度与取消；精修高亮透明度和压力宽度；补“清空书库→全量恢复”和回滚演练。
3. 补 30 分钟 M-Pencil 长时、橡皮/清空/撤销逐项落库；评估 EPUB relocate 写入节流。
4. 暂停条件：出现无法取消的掌触墨迹、已保存笔迹丢失、坐标明显错位或 PDF 页尺寸/旋转不匹配时，停止扩展功能，先修 G0-2/G0-3。

## 报告中的字段

诊断 JSON 包含：`reportVersion`、`generatedAtMs`、`appVersion`、`ui`（屏幕/DPR/刷新率/文字缩放）、`environment`（系统、型号、Android API 或 Windows 版本、构建模式）、`telemetry`（指针类型/阶段/压感/倾斜统计、采样后的最近事件、帧耗时 p50/p95、笔迹计数）、`pdfProbe`（页数、打开/渲染耗时、每页引擎尺寸 vs fixture 期望）。

0.1.1+2 的指针统计中：`entries` 是总事件数；`recentPointers` 是采样日志（move 1/8，down/up/cancel 全保留）；`pressureMin/Max` 只取已接受的 move。不包含：正文、提示词、API Key、令牌、完整文件路径。

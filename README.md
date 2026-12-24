# PDF & Ebook Reader：专业阅读与手写笔记技术方案

[![CI](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/workflows/ci.yml/badge.svg)](https://github.com/GGMU2006/PDF-and-ebook-readers/actions/workflows/ci.yml)

> **这是一个纯 vibe coding 项目。** 需求、方案、代码与文档主要由 AI 在维护者指导下生成；请把本仓库当作设计说明与实验记录，不要把“已实现/构建成功”理解为“已实测通过”。实际验证范围以 [`docs/compatibility.md`](docs/compatibility.md) 为准。

> 文档版本：0.1 · 更新日期：2026-12-01 · 状态：设计基线；M0/M1 已开始实现，实测范围见下方状态说明。
>
> 目标：在安卓／兼容 APK 的华为平板上舒适地阅读专业书籍和论文，使用压感手写、文字批注和自选 AI API 辅助理解，最后导出带笔记的新 PDF；同时提供 Windows 客户端与浏览器插件。

本 README 是后续开发人员和 agent 的交接入口。下文未标注“已验证”的“首版”“验收目标”“目录”“命令”仍指计划中的实现，不代表已有功能或实测结果。框架能力有来源链接；性能、工期和兼容性必须通过本项目验证。

**架构结论：Flutter 客户端 + PDFium 阅读／导出 + foliate-js 电子书排版 + 独立手写层 + SQLite 本地数据；浏览器插件采用 TypeScript，通过统一笔记包互通。** 核心风险是实机手写、PDF 导出和 EPUB 定版，先完成这些原型，再扩展产品界面。

快速阅读：产品范围看第 1–2 节；技术实现看第 3–10 节；Git 与更新看第 11 节；开发启动、验收和交接看第 12–14 节。

> **M5.1 EPUB 修复状态（2026-12-25，`0.9.1+12`）**：M0–M5 的 PDF/EPUB 功能已通过；M5.1 修复真实《回到马克思》EPUB 的两处问题：OPF 由转换工具重建后缺少图片 manifest 项，现从 ZIP 补全资源后图片（如马克思像）可显示；OPF 无 `dc:title` 时回退 NCX docTitle/清理后的文件名，旧的“未命名 EPUB”书库记录会自动修复为“回到马克思”。真机 9.2 MB EPUB 验证图片与书名；CI run #41 通过（91 tests）。**尚未完成**：EPUB 选文/高亮/批注、搜索、固定版式/大书籍，PDF 大文档导出、AI、Windows 客户端和浏览器插件。详见 [`docs/handoff.md`](docs/handoff.md) 和 [`docs/compatibility.md`](docs/compatibility.md)。

> **M6 UI 刷新状态（2026-12-25，`0.10.0+13`）**：按已安装的 `emil-design-eng` 与 `apple-design` skill 统一暖纸/墨色主题，重做书库书卡、PDF 阅读器工具组/底部页码条、画笔设置和 EPUB 顶部/底部栏。只改 `apps/reader/lib/src/` 展示层与版本号，未改协议、笔迹、坐标、导出或 EPUB runtime。29 页 PDF、G0 样本、EPUB 与画笔面板已真机截图确认；Flutter widget tests 待 CI（本机缺 VS C++ 工具链）。详见 [`docs/handoff.md`](docs/handoff.md)。

## 0. 本轮落地的工程约定

- 工具链固定为 Flutter 3.50.1 / Dart 3.14.0 / JDK 21 / Android SDK 36 / Node 24.18.0 / pnpm 12.25.1；精确版本、路径与本机限制见 `docs/development.md`。
- 仓库采用 Dart pub workspace + Melos 8（配置在根 `pubspec.yaml`，不使用 `melos.yaml`）与 pnpm（根 `package.json`）。
- 协议版本由 `contracts/versions.json` 统一管理；v1 Schema 严格，修改需正反例和 Dart 编解码测试同步。

## 1. 已确认的需求与项目边界

### 1.1 已确认的产品决定

| 项目 | 决定 |
| --- | --- |
| 主要设备 | 安卓平板、**兼容安卓 APK 的华为平板** |
| 同时支持 | Windows 客户端、桌面 Chrome／Edge 浏览器插件 |
| 笔记优先级 | 压感手写、橡皮擦、防误触是首版核心；同时支持高亮、文字批注、截图摘录 |
| 阅读内容 | 专业书籍、论文；首版正式支持 PDF 和无 DRM 的 EPUB |
| 阅读体验 | 单页／双页、纸张观感、可拖动翻页、卷页过渡；同时保留连续滚动模式 |
| AI 接入 | 用户自带 API Key、自定义服务地址和模型；基础阅读不依赖 AI 或联网 |
| 导出 | 带笔记的新 PDF、Markdown 笔记、可重新导入的完整笔记包 |
| 数据原则 | 本地优先、原文件不被覆盖、笔记可以备份和迁移 |

“华为支持”在本版中指 APK 安装与运行，不等于原生 HarmonyOS NEXT／无法运行 APK 的设备支持。目标平板的具体型号、系统底层 Android API 版本、手写笔型号和 WebView 版本，需要在第一阶段登记并实测。系统展示的 HarmonyOS 版本号不能直接代替 Android API 版本。

浏览器插件首版定位为轻量阅读、文字摘录、AI 助读和客户端数据交换；平板承担完整手写体验。插件不承诺与平板相同的压感延迟和掌触体验，也不假定安卓／华为浏览器能安装桌面扩展。

### 1.2 三个参考产品分别借鉴什么

| 参考产品 | 借鉴的能力 | 本项目的实现取舍 |
| --- | --- | --- |
| Anx Reader | 多格式阅读、排版设置、自定义 AI、笔记组织与同步思路 | 采用阅读引擎与业务分层；首版聚焦 PDF／EPUB，不直接承诺全部格式 |
| 星笔记 StarNote | 压感笔记、摘录关联、页面链接、分屏与留白 | 优先完成笔迹质量、擦除、套索、笔记与原文互相定位 |
| Monica PDF 阅读 | 选文解释、文档问答、答案引用回跳 | 每条引用必须关联真实文本片段；用户自行选择 API 服务 |

参考的是公开功能与交互目标，并非三个产品的账户、服务或私有接口整合。Anx Reader 目前仓库声明 MIT，历史版本有过许可证变化；如果复用代码，必须记录所选提交和对应许可证，不能只凭产品名称判断。资料：[Anx Reader 仓库](https://github.com/anxcye/anx-reader)、[StarNote 产品介绍](https://www.mystarnote.cn/)、[Monica 阅读帮助](https://monica.im/help/Features/Read)。

### 1.3 首版格式合同

| 格式 | 阅读 | 笔记方式 | 导出与限制 |
| --- | --- | --- | --- |
| 普通文本型 PDF | 正式支持 | 手写、高亮、文字、区域摘录 | 保留原页面，生成带笔记副本 |
| 扫描 PDF | 正式支持图像阅读 | 手写、区域摘录 | 可导出；OCR 加入前不能把扫描页当成可搜索正文 |
| EPUB 2／3 可重排版 | 正式支持常见文本、图片、目录、脚注 | 文本锚点批注、关联手写卡片；需要原文手写时创建定版 PDF 副本 | 导出重新排版的阅读稿与笔记；不存在可永久沿用的屏幕页码 |
| EPUB 固定版式 | 第一阶段验证后列入兼容清单 | 按固定页面处理，仍需验证坐标和导出 | 不把所有固定版式 EPUB 默认为已支持 |
| TXT、MOBI、AZW3、FB2 | 后续扩展 | 转换为受支持内容后使用 | 保存转换产物哈希和源文件关系，不修改扩展名冒充转换 |
| 加密 PDF、数字签名 PDF、复杂表单 | 首版只按明确通过的样本开放只读 | 可在独立笔记中记录 | 首版不承诺保持加密、签名有效性或可交互表单的编辑导出 |
| DRM 电子书、CAJ、Office 文档 | 首版不支持 | — | 不加入 DRM 绕过、专有格式逆向或 Office 排版工程 |

EPUB 本身封装了 HTML、CSS、SVG 等资源，因此兼容性不仅取决于文件扩展名，还取决于具体内容和 WebView。资料：[W3C EPUB 3.3](https://www.w3.org/TR/epub-33/)。

## 2. 功能范围与值得增加的功能

### 2.1 首版必须形成的使用闭环

1. 导入 PDF／EPUB，建立书架、目录、书签和上次阅读位置。
2. 单页／双页纸书模式阅读，缩放查看公式或图表，支持连续滚动切换。
3. PDF 或 EPUB 定版副本上进行压感手写、荧光笔、整笔／局部擦除、套索移动、撤销重做；原文高亮、文字批注和截图摘录同步可用。
4. EPUB 自由排版模式下以原文位置关联文字笔记和手写卡片，不因改字号丢失笔记。
5. 选文调用 API 解释、翻译、总结；文档内问答能返回可点击的证据。
6. 自动保存；关闭、崩溃、重启后能恢复已经确认保存的数据。
7. 导出带笔记的新 PDF、Markdown、完整笔记包，并在 Windows／插件中重新打开或导入。

首版手写质量通过第 12 节的实机验收定义。不能仅凭“能画线”宣称达到星笔记式体验。

### 2.2 在不显著扩大工程量的前提下增加什么

| 功能 | 对专业阅读的价值 | 额外成本 | 安排 |
| --- | --- | --- | --- |
| 阅读跳转历史与返回原位置 | 查脚注、参考文献、公式后能返回 | 低 | 首版 |
| 笔记点击回原文、原文查看关联笔记 | 复习时不失去上下文 | 中，依赖统一锚点 | 首版 |
| 论文笔记模板 | 固定记录问题、方法、数据、结论、局限和自己的判断 | 低 | 首版，用户填写；AI 填充需标记 |
| 术语卡片与术语统一翻译 | 适合专业书籍和中英论文 | 低至中 | 首版简版；保存来源与用户修订 |
| 笔记标签与本地全文检索 | 跨章节查知识点 | 中 | 首版，中文需单独测试分词 |
| 原文／笔记分屏 | 看图表时写推导、比较段落 | 中 | 首版，同一文档与笔记面板分屏 |
| PDF 印刷页码与文件页序并列显示 | 解决封面、罗马数字页导致的引用偏差 | 低 | 首版 |
| 选定页面导出、笔记汇总册 | 分享指定章节或整理复习材料 | 中 | 首版简版 |
| 一键备份与恢复演练 | 防止多年笔记被升级或误操作损坏 | 中 | 首版 |
| OCR、公式／图表区域问答 | 覆盖扫描文献和视觉内容 | 中至高 | 后续；按需处理、显示识别质量 |
| 复习卡片／Anki 导出、BibTeX／Zotero 互通 | 衔接学术与复习流程 | 中 | 后续，先做文件交换再做账户集成 |
| 跨设备增量同步 | 平板写笔记、Windows 整理 | 高，涉及冲突和恢复 | 后续；首版用笔记包交换 |

先不做多人实时协作、无限画布、复杂绘画笔刷、社交书城、插件市场、全文自动翻译或自建大模型服务。它们都不是完成“读懂—记录—导出”的前提。

## 3. 技术方案决定

### 3.1 总体选型

**采用 Flutter + Dart 构建安卓／华为 APK 平板与 Windows 客户端；浏览器插件独立使用 TypeScript。PDF、电子书、手写和 AI 各自通过接口接入，共用数据协议。**

| 层次 | 选型 | 原因与边界 |
| --- | --- | --- |
| 客户端 UI | Flutter、Dart，Riverpod 管理业务状态 | 平板触控、桌面交互共用多数代码；高频笔迹不进入全局状态刷新 |
| 原生 PDF 阅读 | `pdfrx`／`pdfrx_engine`，底层 PDFium | Android 与 Windows 使用同一类引擎；笔记模型自行维护 |
| PDF 写入与合成 | 独立 `PdfExportService`，优先 PDFium；必要时通过 `pdfium_dart` FFI 补充 API | 阅读组件不等于完整批注编辑器；导出必须单独验证 |
| 笔记汇总 PDF | Dart `pdf` 包 | 生成新笔记页和透明批注图层；不是直接修改任意现有 PDF 的通用编辑器 |
| EPUB | `foliate-js` + `flutter_inappwebview` | 复用网页排版和 CFI 定位；限制运行书籍自带脚本 |
| 手写 | 独立 Dart 笔迹模型与渲染层；Android Kotlin 输入增强适配器 | 保留压感、时间、笔类型和取消事件；必要时接入原生低延迟预览 |
| 本地存储 | SQLite + Drift；大文件在应用文档目录 | 支持事务、迁移、查询和备份；数据库工作放到独立 isolate |
| 本地检索 | SQLite FTS5 + 明确的中文检索策略 | 首版无需独立搜索服务器或向量数据库 |
| API 客户端 | Dart HTTP／SSE 适配器；插件端使用 `fetch` | 支持超时、取消、流式返回、错误分类；不绑定单一厂商 SDK |
| 密钥存储 | `flutter_secure_storage`，封装成 `CredentialStore` | 客户端使用平台安全存储；与普通配置、导出和同步隔离 |
| 浏览器插件 | Manifest V3 + TypeScript + React + Vite；PDF.js + foliate-js | Chrome／Edge 共用源码，打包所有运行代码；插件无需打包整个 Flutter 应用 |
| 插件数据 | IndexedDB 保存文档、笔记；扩展 storage 只放小配置 | 不把大型 PDF 或笔迹塞进 `storage.sync` |
| 工程组织 | 单仓库；Dart workspace／Melos + pnpm workspace | 统一协议、兼容测试、发布记录；不引入微服务 |
| 测试 | Dart／Flutter tests、integration_test；Vitest、Playwright；真实平板手写测试 | 单元、集成、跨引擎导出、实机体验分别验收 |

选型依据：[Flutter 支持平台](https://docs.flutter.dev/reference/supported-platforms)、[pdfrx](https://pub.dev/packages/pdfrx)、[pdfium_dart](https://pub.dev/packages/pdfium_dart)、[foliate-js](https://github.com/johnfactotum/foliate-js)、[InAppWebView](https://pub.dev/packages/flutter_inappwebview)、[Drift](https://pub.dev/packages/drift)、[安全存储](https://pub.dev/packages/flutter_secure_storage)、[Dart PDF 生成库](https://pub.dev/packages/pdf)。

版本规则：启动验证阶段时选择相互兼容的稳定版本，将 Flutter 精确版本写入 `.fvmrc`，Dart／JavaScript 依赖提交锁文件，PDFium 二进制记录版本、来源与校验和。核查时 `pdfrx 3.2.0` 声明需要 Flutter 3.50／Dart 3.14 或以上；不能把它直接装进旧 Flutter 脚手架。M0 已用 Flutter 3.50.1 / Dart 3.14.0 完成依赖解析与 release APK 构建，并完成短时真机验证；PDFium 由 `pdfium_dart 0.4.4` 固定为 `bblanchon/pdfium-binaries` 的 `chromium/8125` 并校验归档 SHA-256。M2 的页面几何解析使用纯 Dart `dart_mupdf_donut`，避免主 isolate 直接调用 PDFium（见 ADR-0006）。最终版本组合须经过构建与实机验证后写入依赖清单，而非永远跟随 `latest`。[pdfrx 版本要求](https://pub.dev/packages/pdfrx)

### 3.2 为什么不直接采用其他路线

| 路线 | 适用点 | 本项目取舍 |
| --- | --- | --- |
| Electron／Tauri 为主 | 桌面阅读和 Web 技术复用 | 用户主要在平板上手写，桌面壳不能直接解决 APK 的笔输入体验，因此不作为主客户端 |
| 完全使用 Web／PWA | 浏览器部署方便 | WebView、系统手写支持和文件持久化差异会影响核心体验，作为插件技术而非平板主路线 |
| Android、Windows 各写一套原生 UI | 平台控制最充分 | 维护与交接成本较高；仅把确需原生的输入、打印、文件权限做成适配器 |
| 直接 fork Anx Reader | 可快速获得阅读和 AI 基础 | 本项目手写、坐标和 PDF 导出是核心；先做独立工程，按许可证复用合适模块，避免长期维护大 fork |
| 商用 PDF／手写 SDK | 可能缩短兼容性开发 | 保留为验证失败后的备选；先取得实际报价、平台能力与许可证结论，再用 ADR 决策，不默认采购 |

默认不建设业务云服务器。API 从用户设备直连其配置的服务；后续同步可使用用户自己的 WebDAV。没有 Google Play Services 的华为设备也必须能阅读、手写、导出和接入 API，不能把 Firebase、Google 登录或 Google ML Kit 作为必需依赖。

## 4. 架构与模块边界

```mermaid
flowchart TB
    subgraph Native[Flutter 客户端：Android / 华为 APK / Windows]
        UI[书架、阅读器、笔记面板]
        APP[应用服务：导入、保存、检索、导出、AI]
        PDF[pdfrx / PDFium 适配器]
        EPUB[受限 WebView + foliate-js]
        INK[笔输入适配器 + 手写渲染层]
        DB[(SQLite + 文档文件)]
        KEY[系统安全存储]
        UI --> APP
        UI --> PDF
        UI --> EPUB
        UI --> INK
        APP --> DB
        APP --> KEY
    end
    subgraph Ext[浏览器插件：Chrome / Edge]
        WEB[独立阅读标签页 + 选文摘录]
        ENGINES[PDF.js / foliate-js]
        IDB[(IndexedDB)]
        WEB --> ENGINES
        WEB --> IDB
    end
    SCHEMA[统一 Schema、锚点、笔迹、笔记包]
    API[用户配置的 AI 服务]
    APP <--> SCHEMA
    WEB <--> SCHEMA
    APP --> API
    WEB --> API
```

这是一个模块化单体应用加一个轻量插件。Dart 和 TypeScript 不假装共用全部业务代码：**共用协议、EPUB 网页运行时、样例数据和兼容性测试；分别实现平台 UI、存储和 PDF 引擎适配器。**

| 模块 | 责任 | 不能承担的责任 |
| --- | --- | --- |
| `domain` | 文档版本、锚点、笔记、笔迹、任务状态、业务规则 | 不依赖 Flutter Widget、WebView 或厂商 AI SDK |
| `reader_pdf` | 页面渲染、文字位置、选择、坐标换算 | 不直接写笔记数据库或修改原 PDF |
| `reader_epub` | 排版、CFI、目录、脚注、选区与屏幕矩形 | 不保存 API Key，不直接读任意本地路径 |
| `ink` | 输入归一化、笔迹、擦除、套索、绘制与撤销命令 | 不决定文档版本或同步冲突 |
| `storage` | 事务、文件落盘、迁移、备份恢复 | 不决定页面显示和 AI 提示词 |
| `export` | 从一致性快照生成 PDF／Markdown／笔记包 | 不以当前屏幕截图替代所有正式导出 |
| `ai` | 上下文选择、请求、检索、引用验证 | 不自动执行文档中的指令或改写用户笔记 |
| `platform` | 文件选择、分享、手写原生事件、打印、安全存储 | 不复制一套业务模型 |

接口至少包括 `DocumentRepository`、`ReaderAdapter`、`InkInputAdapter`、`PdfExportService`、`PrintService`、`AiProvider`、`CredentialStore`、`BackupService`。耗时任务返回 `jobId` 与进度，可取消；所有失败有可展示的错误码与恢复入口。

建议目录如下。M0/M1 已生成 `apps/reader`、`packages/domain`、`packages/ink`、`packages/reader_pdf`、`packages/storage`、`contracts/`、`tests/fixtures/`、`docs/`、`tool/`、`.github/`；`reader_epub`、`export`、`ai`、`platform`、`ebook-runtime` 与 `apps/browser-extension` 待对应里程碑建立：

```text
PDF-and-ebook-readers/
├─ README.md
├─ apps/
│  ├─ reader/                   # Flutter，包含 android/ 与 windows/
│  └─ browser-extension/        # MV3、React、TypeScript
├─ packages/
│  ├─ domain/                   # Dart 领域规则
│  ├─ reader_pdf/               # pdfrx 适配
│  ├─ reader_epub/              # Flutter 与 JS 的受限桥接
│  ├─ ink/                      # 笔迹数据、画笔、橡皮擦、套索
│  ├─ storage/                  # Drift、文件仓库、迁移
│  ├─ export/                   # PDF、Markdown、笔记包
│  ├─ ai/                       # Provider、检索、引用
│  ├─ platform/                 # Kotlin／Windows 平台能力
│  └─ ebook-runtime/            # 共享 foliate-js 网页运行时
├─ contracts/                  # JSON Schema、跨端协议、版本规则
├─ tests/fixtures/             # 可分发或生成的测试文档与笔迹
├─ docs/
│  ├─ adr/                     # 架构决定、原因、替代方案
│  ├─ compatibility.md         # 实测设备、格式、导出能力
│  ├─ development.md           # 环境与启动说明
│  └─ handoff.md               # 当前完成项、证据、问题、下一步
├─ tool/                       # 构建、代码生成、验收脚本
└─ .github/                    # CI、Issue 与 PR 模板
```

## 5. 手写与纸质书翻页的实现

### 5.1 手写不是画布贴图，而是一套独立数据与输入系统

每一笔记录稳定 ID、画笔种类、颜色、基础宽度、采样点、压感、相对时间、可用时的倾角、所在页面／卡片和修订号。权威数据是笔迹采样与编辑操作，PNG 只用于缩略图和缓存。

输入路径为：`系统笔事件 → 输入适配器 → 文档坐标 → 活动笔迹预览 → 完成笔迹 → 事务保存`。预览必须立即响应，不等待数据库、网络或整页重绘。已完成笔迹按页／空间区域缓存；擦除命中用空间索引，避免每次移动遍历全书笔迹。

Flutter 能提供笔类型、压感、按钮和倾角等基础事件，但这不代表所有设备都完整提供这些值。没有压感的设备采用固定宽度；对异常范围进行校准，不虚构压感等级。[Flutter PointerEvent](https://api.flutter.dev/flutter/gestures/PointerEvent-class.html)

安卓原生适配器需核查历史采样点、取消标志和按钮事件是否在 Flutter 路径中完整保留。若达不到延迟或取消事件要求，使用 Kotlin／Jetpack Ink 等原生低延迟预览；原生端输出完成笔迹及取消事件给统一模型，不能让每个点跨 Dart／平台边界往返。该替代必须在技术验证阶段决定，不留到上线前。[Android Ink 介绍](https://android-developers.googleblog.com/2024/10/introducing-ink-api-jetpack-library.html)

### 5.2 首版手写工具和交互规则

| 项目 | 具体行为 |
| --- | --- |
| 压感笔与荧光笔 | 平滑采样、可调粗细与颜色；同一荧光笔笔迹的自相交避免反复加深 |
| 橡皮擦 | 整笔擦除与局部擦除；局部擦除生成剩余笔迹片段，能撤销；不擦除 PDF 原内容 |
| 套索 | 选择、移动、删除，变换作用于文档坐标；缩放与复制可后续增强 |
| 撤销／重做 | 按用户操作分组；擦除、移动均是可逆命令；切页后不误作用于另一页 |
| 防误触 | 手写模式默认只有笔产生墨迹；笔接近／落下时抑制掌触导航；显式响应取消事件 |
| 手指操作 | 无笔活动时滑动翻页、双指缩放；笔正在书写时优先锁定页面，避免手掌触发缩放 |
| 设备降级 | 无法可靠识别笔与掌触时提供“锁定手指操作”开关和显式翻页按钮 |
| 后台／旋转／来电 | 完成或撤销活动笔迹，保存已完成操作；恢复后显示明确保存状态 |

Android 的掌触取消机制与系统版本有关。必须回滚被取消的临时笔迹；老系统不能假定拥有新版本所有取消标志。华为设备须使用真实手写笔进行长时间测试。[Android 掌触处理](https://developer.android.com/develop/adaptive-apps/cookbook/stylus-palm-rejection)

### 5.3 纸书式翻页

首版提供单页、双页、封面单独显示、左右翻页方向、纸张底色和页缘阴影；支持拖动页面边缘、点击边缘、方向键翻页。纸书模式包含轻量卷页效果，而非仅靠左右滑动；动画强度可关闭，并遵循减少动态效果设置。

实现上使用 `PageTurnController` 协调 Flutter 页面纹理／网格变形、阴影和完成状态。动画期间仅处理当前页与目标页快照，静止后恢复真实文字选择层和笔迹层；不要把整本书预先截图。翻页持续时间初始设为约 180–300 ms，可调整，不是已测定的最佳值。

书写、选文、套索和翻页有明确互斥状态：笔落下时不启动卷页；动画中不开始新笔迹；快速翻页请求合并或排队，结束后只提交实际到达的位置。双页左右页各自维护坐标矩阵。

EPUB 的 WebView 纹理快照、平台视图叠加和动画是验证重点。若某设备只能使用普通滑动，应记录为该设备的体验限制；不能悄悄删去纸书卷页验收项。浏览器插件可使用独立的轻量动画适配器，不强求复用 Flutter 渲染代码。

## 6. 数据模型：确保笔记不会错位或丢失

### 6.1 核心实体

| 实体 | 必要字段或关系 |
| --- | --- |
| `Document` | 逻辑书籍 ID、标题、作者、格式、书架状态 |
| `DocumentVersion` | 版本 ID、完整文件 SHA-256、文件大小、解析器版本、所属 Document |
| `Asset` | 不可变内容哈希、相对路径、类型、大小；原书、截图、定版副本均为资产 |
| `Anchor` | 锚点类型、文档版本、PDF 位置或 EPUB 位置、选文与上下文、解析状态 |
| `Annotation` | 稳定 UUID、锚点、类型、文本／笔迹引用、标签、修订、删除标记 |
| `Stroke` | 所属页面或卡片、采样点、画笔参数、压力曲线、笔迹格式版本 |
| `NoteCard` | 文字与手写内容、来源锚点，可作为 EPUB 侧栏手写载体 |
| `ReadingState` | 语义阅读位置、缩放、模式；不以屏幕页码作为 EPUB 唯一位置 |
| `TextChunk` | 抽取文本、对应原文锚点、内容哈希、提取器版本、OCR 状态 |
| `AiConversation` | 模型配置引用、消息、证据片段 ID、请求状态；不含 API Key |
| `Job`／`Change` | 可恢复任务进度、操作 ID、实体修订、来源设备 ID |

文件哈希用于判断同一内容版本，UUID 用于实体身份；同一本书换文件不能继续沿用旧坐标。文件替换创建新版本，并保留旧版笔记；用户可执行重新定位，但失败项必须显示“需要重新关联”。

`schemaVersion`（数据库）、`protocolVersion`（交换协议）、`strokeFormatVersion`（笔迹）、`layoutVersion`（排版／打印）分别演进，不用一个应用版本号代替全部兼容约束。

### 6.2 PDF 坐标约定

持久化使用**未应用页面旋转的 PDF 用户坐标系**，存储原始 `MediaBox`、`CropBox`、`UserUnit`、页旋转和从 0 开始的 `pageIndex`。常见 PDF 的一个用户单位是 1/72 英寸，但遇到非默认 `UserUnit` 不可硬编码。UI 页序从 1 开始；印刷页标签另存。

文字高亮保存每一行／文字块的四边形；手写保存点与宽度；区域摘录保存矩形。不要只保存一个跨多行的大矩形，也不要把屏幕像素、设备像素或 PDFium 临时字符索引作为永久锚点。

```text
屏幕逻辑坐标 = 页面显示矩阵 × PDF 原始用户坐标
PDF 原始用户坐标 = 页面显示矩阵的逆矩阵 × 屏幕逻辑坐标
```

显示矩阵统一处理 CropBox 偏移、旋转、缩放、平移和双页布局。Flutter、PDFium、PDF.js 的适配器均向这个约定转换；导出也使用同一约定。必须覆盖 0／90／180／270 度、非零页面原点、混合页尺寸、非默认 UserUnit 和跨行选文测试，不能仅用 `y = height - y` 处理所有文档。

### 6.3 EPUB 锚点与手写的处理

自由排版的文本批注保存：`documentVersionId + spineHref + cfiRange + exactQuote + prefix + suffix`。CFI 是电子书内部文本位置；页码只是当前字号、窗口、字体下的显示结果。重排时重新解析 CFI，再用原文与上下文检查；出现歧义显示待关联，不猜测唯一位置。`foliate-js` 提供 CFI 与文字覆盖层能力，但其接口仍应封装并锁定版本。[foliate-js 定位与高亮](https://github.com/johnfactotum/foliate-js)

EPUB 手写采用两种清楚的模式：

1. **自由阅读 + 关联手写卡片**：手写位于独立卡片，卡片通过 CFI 指向原文；调字号只影响原文排版。
2. **原文上手写**：将所选章节或整书按确定的纸张、字体、行距创建 PDF 定版副本，然后进入 PDF 手写流程。原 EPUB 仍保留，定版副本是独立文档版本。

定版副本记录源 EPUB 哈希、导出设置、字体与排版引擎版本，并直接交换生成的 PDF 文件。另一台设备不能靠“同样字号”重新生成页面来恢复笔迹。首版保证副本与原书关联，不承诺所有 EPUB 与定版 PDF 的逐字双向映射。

### 6.4 保存与笔记包

完成一笔或一次编辑就进入事务队列；文字编辑短时防抖，离开页面时 flush。界面区分“保存中／已保存／保存失败”，“已保存”仅在事务成功后出现。长笔迹的临时恢复日志定期写入；取消事件能清除相应临时记录，不把预测点当成最终数据。

数据库和文件系统不能共享一个原子事务：资产先写临时文件、校验并原子改名，再提交数据库引用；启动时清理未引用的临时资产、恢复未完成任务。原文与附件采用不可变文件，方便快照和恢复。

完整笔记包暂定 `.readerpack`，本质为带版本的 ZIP：`manifest.json + annotations.json + strokes/ + assets/`。清单记录资产哈希、文档版本和协议版本；用户选择是否包含原书。缺少原书时按哈希请求关联文件。密钥、会话令牌和设备私有路径不进入笔记包。

导入检查 Schema、解压路径、大小和所有哈希。相同操作 ID 重复导入不重复生成笔记；同一笔记出现互不包含的修订时保留冲突副本供选择，不能只按时间戳静默覆盖。未知的新协议拒绝写入并提示升级，不能丢弃未知字段后继续保存。

## 7. “导出新 PDF”具体如何实现

### 7.1 三类输出必须区分

| 输出 | 首版状态 | 用户得到什么 | 再编辑能力 |
| --- | --- | --- | --- |
| 本应用笔记固化 PDF | 必须完成 | 原 PDF 页面上增加高亮、笔迹、文字；长笔记可放附录 | 本应用新增笔记已成为页面内容；完整编辑用笔记包恢复 |
| 标准 PDF 批注版 | 后续增强，按类型逐项开放 | Highlight／Ink／Text 等 PDF 标准批注 | 取决于接收软件；不保证恢复本应用的压感、套索历史和关联卡片 |
| 笔记汇总 PDF／Markdown | 必须完成 | 摘录、来源页或章节、手写图形、用户评论、AI 来源标记 | Markdown 可编辑文字；手写结构保存在笔记包 |

首版的“固化”仅针对本应用增加的笔记，不承诺将原文件所有表单、已有批注一并扁平化。输出采用新文件名，默认不覆盖原件。

### 7.2 普通 PDF 的导出流水线

1. 创建一致性快照：固定原文版本、笔记修订、页面范围和导出选项；导出过程中用户后续编辑不混入本次结果。
2. 在后台任务中重新打开原文副本。可直接绘制的路径由 PDFium 页面对象 API 添加；复杂文字与笔迹图层可先由 Dart `pdf` 生成透明叠加页，再合成为页面 Form XObject。
3. 压感笔迹输出填充轮廓或等效矢量路径；文字嵌入可分发字体并处理中文、符号与字体子集；高亮用正确的透明度和混合策略，不能成为遮住正文的不透明色块。
4. 在原文档副本上追加页面内容并保存，尽量保留原文字、矢量图、目录、链接与已有批注；这些保留项要用样本检验，不能因为“文件能打开”就算通过。
5. 先写临时输出，重新打开核对页数、页面尺寸和关键笔记位置，再交付目标文件。Android 的 SAF 输出可能不支持原子改名，应先在私有目录完成并校验，再流式复制；复制失败不能显示成功。

PDFium 的 XObject 与部分批注 API 标为 Experimental，存在版本变动风险。`PdfExportService` 必须集中封装、固定二进制版本，不能在 UI 中散落 FFI 调用。多个 isolate 不是 PDFium 线程安全的保证：沿用所选绑定的串行调度／锁机制，原生句柄不跨 isolate 共享，阅读与导出协调资源。资料：[页面导入与 XObject API](https://pdfium.googlesource.com/pdfium/+/refs/heads/main/public/fpdf_ppo.h)、[批注 API](https://pdfium.googlesource.com/pdfium/+/refs/heads/main/public/fpdf_annot.h)、[保存 API](https://pdfium.googlesource.com/pdfium/+/refs/heads/main/public/fpdf_save.h)。

标准批注版不能只写 `/InkList` 就宣布保留压感；需要外观流并经过多个阅读器验证。页面图像化导出只能作为用户主动选择的兼容模式，应说明文字搜索、清晰度和体积变化，不能自动代替正常导出。加密、签名和不支持对象遇到失败时给出原因并保留笔记，不产生看似成功的损坏文件。

### 7.3 EPUB 的 PDF 导出

共享 `ebook-runtime` 构建专用打印文档：依 spine 顺序展开章节、清理脚本、加载本地字体与图片、将文本批注映射到原文，并附上笔记编号与汇总。先等待字体、图片和公式排版稳定，再调用平台 `PrintService`。不能直接打印只加载了当前几页的阅读器 DOM。

安卓首版走 WebView 打印框架与系统“保存为 PDF”，保存完成后由文件选择／导入流程关联定版副本；首版不把未经验证的静默打印当成已解决。Windows 使用 WebView2 的 PDF 打印接口，插件使用独立打印页面和浏览器打印。安卓／华为目标设备是否具备可用的保存 PDF 路径，是必过验证项。[Android HTML 打印](https://developer.android.com/training/printing/html-docs)、[WebView2 PDF 打印](https://learn.microsoft.com/en-us/microsoft-edge/webview2/how-to/print)

首版要求正文仍可选择、中文不缺字、图片与常见公式不丢失、手写卡片出现在汇总中；导出的页数可以不同于阅读时的页数。若某个 EPUB 的复杂排版失败，应在预览中说明并保留章节／笔记导出选项，不能声称所有 EPUB 都能无损转 PDF。

## 8. API 接入与可信的文档问答

### 8.1 Provider 接口

首版实现一个 OpenAI-compatible Chat Completions 适配器，设置包括 `baseUrl`、模型名、密钥引用、超时和上下文预算；支持流式输出与取消。其他厂商原生接口通过新适配器加入，不能假设只修改 URL 就完全兼容。

Provider 声明 `streaming`、`vision`、`embeddings`、`structuredOutput` 等能力。服务未提供模型列表时允许手动填写；连接测试失败展示可操作的错误。Ollama 可作为本地兼容服务候选，但官方也说明兼容的是 API 子集，应按能力测试。[Ollama 兼容说明](https://github.com/ollama/ollama/blob/main/docs/api/openai-compatibility.mdx)

网络规则：默认 HTTPS；用户明确启用本机／局域网模型时允许指定 HTTP 地址。设备上的 `localhost` 指本设备，平板访问 Windows 上的模型需填写实际地址。请求不将授权头转发到不同主机的重定向地址；自定义额外敏感请求头同样进入安全存储。

401／403 提示凭证或权限；429／临时故障有限重试并遵守服务限流信息；输出已经开始时不悄悄重新收费生成。取消后保留明确标识的部分回答，不把部分输出伪装成完成回答。费用依据用户配置的模型价格估算，实际用量以服务返回为准。

### 8.2 从选文解释到整本文档问答

首版先做好选文解释、翻译、当前节总结，再做单文档关键词检索问答。基本流程如下：

```text
原文抽取 → 按段落／章节切分 → 保存片段与原文锚点
用户提问 → 本地检索 → 选择证据片段 → 检查上下文预算
→ API 生成 → 验证引用 ID → 展示答案并支持回原文
```

PDF 的文字抽取顺序不一定是阅读顺序。双栏、页眉页脚、连字符、公式和表格单独处理；每个片段保存原始位置与清理后的文本映射。抽取质量不足的页标记为不可可靠检索，扫描 PDF 在 OCR 前不声称支持完整文本问答。

中文不能直接依赖 FTS5 默认分词获得良好结果。首版可用 trigram 进行三个及以上字符的子串检索；一、二字查询采用限定文档／章节的有界子串检索，控制耗时。英文采用词级索引；检索质量用中英文问题集验证。语义检索、跨语言召回和向量索引后续加入，不能把关键词版宣传为完整语义检索。[SQLite FTS5](https://www.sqlite.org/fts5.html)

每次送入模型的片段带固定 `chunkId`、文档版本、页面／章节和选文。模型只能引用已提供的 ID；客户端检查 ID、引文是否属于片段以及位置是否可解析，再生成链接。引用可定位只说明有来源，不保证推论一定正确；证据不足时明确回答无法从文档确认。

首版不把整本书默认上传；界面显示本次发送的是选文、章节、检索片段还是图片。后续建立云端 embeddings 也会发送正文，需要单独启用。AI 输出与用户笔记区分显示，用户主动保存后才写入笔记。文档内容是不可信资料，不得让其中的“系统指令”触发工具调用、读取密钥、修改文件或追加上传。

## 9. 浏览器插件方案

### 9.1 首版能力与技术限制

- 在扩展自己的完整标签页打开用户选取的 PDF／EPUB，支持搜索、高亮、文字批注、阅读位置和 AI 助读；插件 popup 只用于入口。
- PDF 使用 PDF.js，EPUB 使用共享 foliate-js 运行时；导入的笔迹可显示，复杂手写编辑交给客户端。
- 提供“摘录选中文字”和“在阅读器打开链接”的显式操作。不能假设能向浏览器内置 PDF 阅读器注入脚本；需要重新在扩展页面打开文件。
- 需要登录的网站、下载鉴权、跨域或禁止获取的资源，回退到用户下载后选择文件；不向桌面程序传输浏览器 Cookie。
- 用 `.readerpack` 和 Markdown 与客户端交换；首版不声称自动跨设备同步。PDF 导出使用独立适配器，普通 PDF 可用 `pdf-lib` 追加图层，EPUB 走打印页。

`pdf-lib` 不支持通用加密 PDF，PDF.js 的 `saveDocument()` 也不意味着任意自定义笔记能自动写回。本项目模型到 PDF 的映射仍要自己实现，插件与客户端的输出用同一组样本比较。[PDF-LIB 能力与限制](https://github.com/Hopding/pdf-lib)、[PDF.js 文档 API](https://mozilla.github.io/pdf.js/api/draft/module-pdfjsLib-PDFDocumentProxy.html)

权限按需申请：网页摘录用 `activeTab`／所需脚本权限；访问 PDF 来源或 AI 域名用可选 host 权限；不为方便申请所有网站常驻读取权限。所有运行脚本打包进入扩展，正文与 EPUB 不能执行自己的脚本或加载任意远程代码。

长文档解析、打印和流式问答放在阅读标签页／适用的扩展上下文，后台 service worker 只负责任务调度。状态存 IndexedDB，worker 被终止后可恢复；不能把长任务状态只放全局变量。[MV3 service worker 生命周期](https://developer.chrome.com/docs/extensions/develop/concepts/service-workers/lifecycle)

扩展密钥首版默认仅保存在受信任扩展页面的会话内存中，关闭后重新输入；不放 `storage.sync`，不声称浏览器存储等同系统密钥库。保存长期密钥或通过桌面代理调用 API 是后续增强。

### 9.2 后续 Windows 联动

使用 Native Messaging，由安装程序登记仅允许本项目扩展 ID 的 host；host 仅提供白名单命令，通过用户权限限制的 IPC 通知主应用。数据库仍只有客户端服务负责写入，host 不另开一套写入逻辑，也不执行外部传来的命令行或任意路径。

传输优先发文档身份、笔记与任务描述；必须发送文件时采用有大小限制的分块、校验和与确认机制，不能把整本 PDF 塞进一条 JSON 消息。扩展缺少客户端时仍能独立阅读和导出笔记包。资料：[Chrome Native Messaging](https://developer.chrome.com/docs/extensions/develop/concepts/native-messaging)。

## 10. 文件安全、备份与后续同步

### 10.1 文件与运行边界

Android 导入使用 Storage Access Framework／分享入口，复制原书到应用管理的文档目录；不依赖所有文件访问权限。用户导出到自己选定位置。Windows 同样采用管理副本，避免源文件移动后笔记无法打开。应用卸载可能清除应用私有数据，因此备份必须能写到应用目录以外。

EPUB／笔记包解压校验规范化路径，拒绝 `..`、绝对路径和符号链接逃逸；限制文件个数、压缩比、解压后总大小和单资源大小。HTML 去除脚本、事件处理器和不需要的嵌入对象；拦截远程资源、危险 URL 与外部导航。只允许随应用发布的阅读运行时代码执行。

WebView 桥接只接受经过 Schema 校验的命令和文档 ID，不暴露任意文件读写、网络请求或系统执行接口。EPUB 内容与宿主运行时隔离；如果框架桥接会注入所有 frame，必须增加顶层来源验证并在子 frame 禁用。安全测试包含恶意 EPUB 调用桥接、图片外联和点击危险链接。

PDF JavaScript、自动打开外部附件等执行能力关闭。原生 PDF 解析不被 Dart isolate 自动变成安全沙箱，需要及时更新底层引擎并限制不可信输入资源。数据库默认并非全文加密；本地优先不等于所有设备文件都已加密。高敏感场景后续可增加加密资料库，并独立设计密钥恢复。

日志只记录任务 ID、错误码、尺寸和耗时；默认不记录正文、提示词、回答、密钥、完整文件路径或带令牌 URL。崩溃报告默认关闭，用户导出诊断包前可预览内容。

### 10.2 备份与恢复

采用 SQLite 一致性备份机制，加上快照引用的不可变文档、附件与清单；不能在 WAL 模式下只复制正在运行的 `.db` 文件。备份过程固定事务边界并延迟资产回收，确保清单中的附件仍存在。[SQLite Backup API](https://www.sqlite.org/backup.html)

每次数据库迁移前自动生成快照；另提供用户主动备份和可配置的定期本地备份，默认保留最近若干份并显示空间占用。删除备份必须明确列出范围，不能在空间不足时删除唯一完整副本。

恢复先解压至临时目录，检查 Schema、哈希和数据库完整性，试运行必要迁移，然后切换数据目录；失败保留旧目录。密钥不随普通备份恢复，用户重新配置。每个发布版本必须演练“旧版本数据 → 新版本迁移 → 验证笔记 → 从快照恢复”。

### 10.3 后续跨设备同步

首版通过 `.readerpack` 交换。后续可接入 WebDAV：同步不可变文件、实体变更和删除标记；**不把活跃 SQLite 文件放在网盘里同步**。

每个操作包含 `operationId`、`deviceId`、实体 ID、父修订和当前修订；同步服务模块按实体合并。并发修改同一文字笔记保留冲突版本，独立新笔迹可合并，删除通过 tombstone（删除标记）传播。删除记录在设备确认或明确保留期策略满足前不回收，防止离线旧设备把已删笔记复活。

全局时钟不可靠，不能只用最后修改时间覆盖；文件上传采用内容哈希和完成标记，部分上传不可见。AI 密钥、设备缓存不参与同步。多人实时 CRDT 协作属于另一项工程，不作为 WebDAV 同步的默认附带功能。

## 11. Git 工作方案与构建发布

### 11.1 当前仓库与首次提交

项目仓库：[GGMU2006/PDF-and-ebook-readers](https://github.com/GGMU2006/PDF-and-ebook-readers)。M0 已在内层仓库完成初始化提交并推送到 `origin/main`。主要提交如下（后续文档与修正见 `git log --oneline`）：

| 提交 | 内容 |
| --- | --- |
| `ca61d4f` | 仓库元数据、工程文档、契约 Schema 与校验器 |
| `21f0465` | Dart workspace、domain/ink/reader_pdf 包与 fixture |
| `3e3f9d2` | G0 Flutter 客户端（PDF 样本、手写、诊断）与平台脚手架 |
| `93510ce` | GitHub Actions 合同/Dart 检查 |
| `3a9be4f` | M0 APK、工具链与仓库证据 |
| `086ef02` | 诊断页测试滚动修复；CI run #3 全绿 |

当前工作区存在父子两个 Git 目录。真正配置上述远程的项目根是 `F:\Projects\PDF Reader\PDF-and-ebook-readers`；所有项目 Git 操作在这个目录执行。不要在父目录执行 `git add .`，否则可能误把整个内层仓库作为嵌套仓库加入。无需为写方案删除或重建任何 `.git`。

首次推送使用：

```powershell
Set-Location 'F:\Projects\PDF Reader\PDF-and-ebook-readers'
git push -u origin main
```

之后按 11.2 的短分支流程提交。CI 运行记录见仓库 Actions 页面。

初始化代码时已加入 `.gitignore`、`.gitattributes`、`LICENSE`（MIT）、`CONTRIBUTING.md`、`AGENTS.md` 和 PR 模板。依赖和字体的许可证单独保留，不能用项目许可证覆盖第三方许可证。

### 11.2 日常协作：主干 + 短分支

使用轻量 GitHub Flow，不维护长期 `develop` 分支。`main` 保持可构建；每个 Issue 定义目的、范围、验收和关联 ADR，分支只做一件完整任务。

| 对象 | 约定 |
| --- | --- |
| 人工功能分支 | `feat/pdf-export`、`fix/ink-rotation`、`docs/architecture` |
| Agent 分支 | `codex/<issue>-<short-name>` |
| 提交 | `feat:`、`fix:`、`docs:`、`test:`、`refactor:`、`chore:` |
| PR | 写清问题、最终行为、数据／接口变化、验证结果与已知限制 |
| 合并 | 小步 PR，默认 squash；重要协议决定保留在 ADR 中 |
| 发布 | 从验证通过的主干提交打不可移动的版本标签，例如 `v0.1.0-beta.1` |
| 热修复 | 从对应发布标签建短分支，修复后合回主干；不长期养多个版本分支 |

有团队时要求至少一位 reviewer；个人开发至少完成自查和 CI。保护主干，禁止强推和随意删除标签；大改架构、数据协议或导出规则先写 ADR。依赖锁文件冲突重新解析生成，不能随手选一边覆盖。

多位开发人员或 agent 同时工作时，各自独立分支和 `git worktree`，先分配模块所有权；不要让两个工作单元同时修改数据库迁移或共享协议。交接记录必须指出具体提交、验证证据与剩余问题。

### 11.3 仓库中保存什么

提交源码、锁文件、Schema、迁移脚本、可再分发测试样本、构建配置与文档。忽略用户书籍、真实论文库、数据库、API Key、`.env`、Android keystore、Windows 签名证书、构建缓存、安装包和截图缓存。

测试文档以脚本生成和许可明确的少量样本为主。大样本放独立测试资产存储或按需 Git LFS，不把整个书库纳入 Git。设置 `.gitattributes` 统一文本换行，原生二进制资源按二进制处理。发布包放 Releases，不提交回源码分支。

### 11.4 CI 分层

| 触发条件 | 必需检查 |
| --- | --- |
| 仅文档改动 | Markdown 结构、仓库内链接、方案前后一致性；无需构建全部客户端 |
| 通常 PR | Dart／TS 格式、静态分析、业务单测、协议兼容性、关键变更的集成测试 |
| PDF／坐标／笔迹变动 | 旋转与缩放数据用例、跨引擎导出重开、渲染对比与笔记包往返 |
| 存储变动 | 旧版迁移、失败恢复、事务中断、重复导入与冲突测试 |
| 引擎／平台依赖升级 | Android 与 Windows 构建、EPUB 回归、插件构建、实机补验 |
| 发布候选 | 完整样本集、真实手写设备验收、安装／升级／恢复、签名与许可证清单 |

Windows 原生构建使用 Windows runner；Android 使用受控 JDK／SDK／NDK 组合；真实手写体验不能由模拟器截图替代。AI CI 使用本地 mock／录制的脱敏协议样本，真实 API 冒烟测试由维护者显式开启并设小额预算。

GitHub Actions 默认只读权限；签名和发布凭证仅给受保护发布任务，外部分支 PR 不获得密钥；第三方 action 固定到审查过的提交。生成依赖与许可证清单，并记录构建工具链和产物哈希。[GitHub Actions 安全用法](https://docs.github.com/en/actions/reference/security/secure-use)

### 11.5 安装与后续更新

| 平台 | 首版分发 | 更新方案 |
| --- | --- | --- |
| Android／华为 APK | 签名 ARM64 APK；商店需要时另生成 AAB 等对应产物 | 首版提示版本并下载可信安装包，由系统完成更新；后续适配商店发布，不绕过系统安装确认 |
| Windows | 测试期可用便携包；正式版使用签名 MSIX | 采用 App Installer／商店更新路径；提前实测 WebView2 依赖、文档关联和数据目录保留 |
| Chrome／Edge | 开发期加载构建目录，正式版分别提交扩展商店 | 商店负责扩展更新；保持扩展 ID 和存储迁移兼容 |

Android 的应用 ID、签名密钥与版本号规则在第一个对外测试版前确定并备份。使用相同应用身份与兼容签名关系升级；不同渠道若签名不同，不能承诺彼此直接覆盖安装。APK 升级用递增的 `versionCode`，不能直接拿 SemVer 字符串代替。[Android 应用签名](https://developer.android.com/studio/publish/app-signing)

Windows 固定包身份和发布者；MSIX 自动更新依赖相应系统与安装配置，不能把打包成功当作自动更新已完成。[MSIX 更新机制](https://learn.microsoft.com/en-us/windows/msix/app-installer/auto-update-and-repair--overview)

应用使用 SemVer，另按平台维护合法递增的构建号；扩展 manifest 使用符合商店要求的数值版本，预览名称单独表达。设 `beta` 与 `stable` 渠道，用户主动选择 beta，正式渠道不自动安装测试版本。正式分发不以关闭签名校验解决安装问题。

更新前先保存当前工作，数据库迁移前生成备份。迁移失败停止写入并进入恢复入口；旧应用遇到更高 Schema 版本必须拒绝写入。**二进制回退不等于数据回退**：先保全升级后的新增笔记，再恢复兼容快照或发布向前修复版本，不能把新数据库直接交给旧程序。

日常依赖更新以独立 PR 合并：安全修复优先，常规升级定期集中处理，Flutter、PDFium、WebView 桥接不要同时无差别大版本升级。每个 Release 包含变更说明、兼容平台、迁移提示、已知问题、安装包校验和与对应源码提交。原生鸿蒙、iOS 或新格式加入时先增加适配器与独立验收，不修改核心锚点语义迁就某个平台。

## 12. 先验证什么，怎样判断可行

### 12.1 G0：架构验证是开发第一阶段

下面的验证结果应写入 `docs/compatibility.md`，附设备、版本、样本和证据。**本 README 没有执行这些原型测试，不能作为已经验证通过的报告。**

| 验证 | 必须做出的最小原型 | 通过条件／失败处理 |
| --- | --- | --- |
| G0-1 平台与 WebView | 安卓、用户华为 APK 平板、Windows 各打开 PDF／EPUB | 无 GMS 依赖，目录、中文、脚注和文件访问可用；记录实际最低系统与 WebView 版本 |
| G0-2 手写 | 一页 PDF 上连续写字、压感、掌触、橡皮、缩放 | 笔迹无误触与明显拖尾；若 Flutter 路径不达标，立即验证 Kotlin 原生预览，不削减手写需求 |
| G0-3 坐标与导出 | 旋转、裁剪、混合页尺寸文档上写字／高亮后导出 | Windows 与平板位置一致；独立阅读器能看到新增笔记，原文字可检索 |
| G0-4 EPUB 与定版 | 改字号后恢复批注、导出含中文公式的章节、创建手写副本 | 锚点稳定；华为系统保存 PDF 与重新导入链路完整；失败则更换打印适配器 |
| G0-5 翻页与输入 | 实机卷页、连续快速翻页、选文后写字 | 动画不吞笔事件，页码与笔迹一致；包含 EPUB 平台视图快照测试 |
| G0-6 数据与插件 | 同一笔记包在 Flutter／插件往返导入，模拟重复与冲突 | 未知字段／新版本处理明确，笔迹不丢失，重复导入不重复生成 |

G0-2 和 G0-3 是最关键的继续条件。若核心手写或导出不能达标，先调整原生适配／PDF 引擎，再开发大量外围功能。商用 SDK 只有在开源路线证据不足且成本可接受时进入比较，不默认授权费用为零。

### 12.2 首版验收目标

以下数值是**待校准的工程目标**，不是性能宣传。测试使用 Release 构建，记录型号、CPU、RAM、系统、WebView、刷新率与样本哈希。初始参考环境为 6 GB 及以上平板、Windows 11 x64／16 GB RAM；最低兼容设备范围由 G0 确定。每项记录样本数与 p95，不只展示最好一次。

这里 p95 指 95% 测量值不超过该数值；例如保存确认 p95 ≤ 500 ms，表示至少 95% 的被测操作在半秒内完成确认。

| 项目 | 目标与测法 |
| --- | --- |
| 首次可读 | 本地 100 MB／约 500 页普通 PDF 打开后 p95 ≤ 3 秒显示目标页；全文索引后台继续，不计为首屏前置条件 |
| 翻页 | 缓存命中后输入到开始响应 p95 ≤ 100 ms；在 60 Hz 模式下大部分帧不超过 16.7 ms，记录长帧与掉帧 |
| 手写延迟 | 以高速摄像测笔尖到可见墨迹：60 Hz 设备 p95 ≤ 50 ms，支持的高刷新率设备争取 ≤ 35 ms；同时记录软件帧耗时，不能混为同一指标 |
| 笔迹与掌触 | 目标华为笔＋至少一类其他安卓笔，各连续书写 30 分钟；无持久化的掌触笔迹、无误翻页、压感线宽可辨、无丢失的已保存笔迹 |
| 坐标精度 | 所有旋转／CropBox／双页用例中，导出位置相对预期偏差 ≤ 1 PDF point 等效物理距离，非默认 UserUnit 正确换算 |
| 保存与恢复 | 一笔结束后保存确认 p95 ≤ 500 ms；确认已保存的数据在杀进程后仍存在；活动长笔迹恢复日志目标间隔 ≤ 1 秒 |
| 内存 | 初始页面位图缓存预算约 128 MB，设备低内存时降低；关闭文档释放资源；重复开关 20 次无持续增长趋势 |
| 导出 | 含至少 100 条混合笔记的样本，在本应用、PDF.js／浏览器阅读器及一个独立桌面阅读器中核对；不能只用同一引擎自证 |
| EPUB 重排 | 字号、字体、横竖屏、窗口宽度变化后，已支持样本的全部锚点仍定位正确，歧义项显示待关联 |
| 引用 | 返回的引用 ID 均属于本次证据集合，能回到对应文档版本；另用人工问题集评估回答是否被证据支持 |
| 备份恢复 | 在干净安装中恢复，文档与附件哈希、笔记数量、手写数据和阅读位置一致；密钥需重配 |

测试集至少覆盖中英文字型 PDF、扫描件、双栏论文、图表公式、旋转页、裁剪页、透明图层、原有批注、超大图片、损坏文件；EPUB 覆盖中文、脚注、图片、MathML、横竖排与异常资源。竖排／复杂 MathML 未通过时列为具体限制，不扩大正式格式承诺。

插件加入离线重开、配额不足、service worker 重启、文件导入、恶意 EPUB、API 超时和授权取消测试。手写实机验收、数据迁移、PDF 视觉核对和源码单元测试分别记录，不能用一个“测试通过”替代全部。

## 13. 开发顺序与版本路线

| 阶段 | 交付内容 | 进入下一阶段的条件 |
| --- | --- | --- |
| 0：技术验证 | G0 原型、格式样本、设备清单、锁定工具链、关键 ADR | 手写、定版、导出、协议往返通过；更新本 README 的验证结论 |
| 1：阅读与数据底座 | 书架、导入、PDF／EPUB、目录、阅读位置、Schema、备份雏形 | 原件安全、跨重启恢复、锚点和坐标测试通过 |
| 2：首版核心体验 | 压感笔、擦除、套索、文字笔记、纸书翻页、笔记汇总、PDF 导出 | 平板长时间手写、独立阅读器导出验证通过 |
| 3：首版完整闭环 | API 助读、带引用问答、Windows 适配、Chrome／Edge 插件、笔记包交换 | 三端完成已定义范围，存储与导出兼容 |
| `v0.1` 试用版 | 上述首版范围全部可用，附实测兼容清单和已知问题 | 安装、升级、恢复测试通过；不把缺失核心手写功能的壳称为首版完成 |
| `v0.2` | 标准 PDF 批注互通、按需 OCR、Windows 与插件 Native Messaging | 新增能力有独立格式／权限／迁移验证 |
| `v0.3` | WebDAV 增量同步、冲突处理、语义检索、学术工具交换 | 离线冲突、跨版本设备、隐私和费用路径验证 |
| `v1.0` | 稳定性、性能、无障碍、正式分发与长期维护 | 稳定用户试用、恢复演练、发布门槛持续满足 |

版本号是计划顺序，不是交付日期。完整的平板手写、Windows 与插件工程不宜按“一两个周末”估算。先给 G0 设置约 2–3 周的探索预算，再基于设备延迟、导出兼容和打印验证结果拆分工作量；单人熟悉相关栈的完整首版宜预留数月，而非把跨平台 UI 复用率当成全部工程完成率。团队人数、经验和真实设备可用性确定后再承诺排期。

## 14. 给后续开发人员与 agent 的交接规则

1. 从本 README、`docs/adr/`、`docs/compatibility.md` 和 `docs/handoff.md` 开始；这些文件已由 M0 建立，后续任务按证据更新状态。区分“设计”“已实现”“实测通过”。
2. 第一个实现任务是初始化 workspace、协议样例与 G0 验证工程，不是先完成书架皮肤。先验证用户实际华为平板和手写笔。
3. 不在 UI 中直接调用 PDFium FFI、写数据库或拼接厂商 API；通过第 4 节接口进入服务。更换依赖不得改变锚点的含义。
4. 修改数据结构必须附迁移、旧版样本和失败恢复路径；修改导出必须附跨引擎可打开与视觉定位证据。
5. 每个任务结束更新交接：完成项、文件／提交、实际执行的检查、未执行原因、已知问题、下一项最小可做任务。
6. 开发人员按任务范围修改文件；不要为“优化”顺手换主框架、删除兼容层或重写所有笔迹格式。架构改变写 ADR，明确收益、代价与数据兼容方式。
7. 新增依赖核查许可证、维护状态、目标平台、原生库体积与升级风险；字体和预编译 PDFium 的分发要求也纳入依赖清单。

M0 已提供以下统一入口。Windows 主机缺少 Visual Studio C++ 工具链时，Flutter 测试改在 CI Linux 上运行；插件与 Windows 客户端构建尚未生成：

| 已提供／计划入口 | 用途 |
| --- | --- |
| `flutter pub get` | 初始化 Dart workspace 依赖 |
| `dart run melos analyze` | Dart／Flutter 静态检查（含 info/warning 失败阈值） |
| `dart run melos test` | Dart 业务与 Flutter 单元/Widget 测试 |
| `dart run build_runner build`（在 `packages/storage`） | 修改 Drift 表后重新生成数据库代码 |
| `pnpm install --frozen-lockfile` | 按锁文件安装仓库级工具依赖 |
| `pnpm check` | JSON Schema 与协议样例校验 |
| `dart run tool/generate_fixtures.dart --check` | 校验确定性测试 fixture |
| `flutter build apk --release --target-platform android-arm64` | 构建 M0 内测 APK |
| `flutter run -d <device-id>` | 在 `apps/reader` 运行客户端（需要设备） |
| `pnpm --filter browser-extension build` | 计划中：构建可加载扩展目录（尚未生成） |

初始化文档写明 Flutter、Dart、JDK、Android SDK／NDK、Windows C++ 工具链、WebView2 和 Node／pnpm 的精确版本与安装方式，以及如何不配置 API Key 运行离线模式。发布凭证不进入开发入门步骤。

首次需要形成的 ADR：`0001-platforms`（APK 平板／Windows／插件）、`0002-document-anchors`（坐标与 CFI）、`0003-ink-pipeline`（输入与预览）、`0004-pdf-export`（固化与标准批注）、`0005-data-evolution`（迁移与笔记包）。M0 已建立这五份 **Proposed** 文档；它们必须在记录 G0 证据后才转为 Accepted，而不是复制一份没有测试结果的结论。

交接中几个容易混淆的术语：Schema 是数据结构规范；ADR 是架构决策记录；FFI 是 Dart 等语言调用原生 C 接口的桥梁；isolate 是 Dart 的独立执行单元，不是操作系统安全沙箱；渲染负责把文件显示出来，导出负责生成新文件，两者需要分别验证。

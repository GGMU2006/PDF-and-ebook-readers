# ADR-0001：客户端平台与仓库结构

- 状态：Proposed（待 G0-1/G0-2 实机证据）
- 日期：2026-12-01

## 背景

用户主要在兼容 Android APK 的华为平板上用压感手写笔阅读专业书籍，同时需要 Windows 客户端和桌面 Chrome／Edge 浏览器插件。平板上的手写延迟、掌触取消和 PDF 导出兼容性是核心风险，不能由 Web 技术或桌面壳替代验证。

## 决定

1. 平板／桌面客户端使用 Flutter + Dart；Android／华为 APK 与 Windows 共用业务和 UI 代码。
2. 浏览器插件独立使用 TypeScript + Manifest V3，不复用 Flutter 渲染；通过 `.readerpack` 与客户端交换。
3. PDF 阅读使用 pdfrx（底层 PDFium），但 UI 只通过 `reader_pdf` 适配层访问；EPUB 后续使用受限 WebView + foliate-js。
4. 单仓库、Dart pub workspace + pnpm workspace；不引入微服务。
5. 不依赖 Google Play Services；目标设备无 GMS 也能阅读、手写、导出和配置 AI。
6. Windows 原生构建需要 Visual Studio C++ 工具链；在具备该工具链前，Windows 客户端不进入“已验证”状态。

## 备选方案与取舍

| 方案 | 不采用的原因 |
| --- | --- |
| Electron／Tauri 为主 | 不能直接解决 Android 手写笔输入与掌触取消 |
| 纯 Web／PWA | WebView 手写、文件持久化和系统集成差异影响核心体验 |
| Android／Windows 各写一套 UI | 维护成本高；只在确需原生处做适配器 |
| fork Anx Reader | 手写、坐标、导出是核心，长期维护大 fork 风险高 |

## 后果

- 需要维护 Dart 与 TypeScript 两套 UI，但共享协议、样例和兼容性测试。
- 原生能力（手写低延迟预览、打印、文件选择）通过平台适配器隔离。
- Windows／iOS／原生鸿蒙等平台加入时先新增适配器与独立验收，不改锚点语义。

## 验证计划

- G0-1：在真实华为平板上安装 APK，记录型号、Android API、WebView、无 GMS 运行情况。
- G0-2：真实手写笔延迟、掌触、取消事件、橡皮与缩放。
- Windows 构建在安装 VS C++ 工具链后单独验证，不与会话当前的 APK 验证混为一谈。

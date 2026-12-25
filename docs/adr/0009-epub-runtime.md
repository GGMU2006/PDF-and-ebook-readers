# ADR-0009: EPUB 最小阅读运行时

- 状态：Accepted（2026-12-25）
- 相关：ADR-0002（锚点）、ADR-0005（数据演进）、ADR-0007（备份）

## 决策

- 新增 Flutter 包 `reader_epub`：纯 Dart 校验 EPUB（ZIP、mimetype、container、OPF、spine；拒绝加密/DRM），UI 用 `webview_flutter` 加载本地受限 HTML。
- 排版复用 **foliate-js**（上游 commit `78914ae`，MIT）；所需模块保存在 `tool/epub_reader/vendor`，`main.js` 只暴露读取入口，esbuild 产出 `apps/reader` 包资源 `reader_bundle.js`。
- 页面 CSP 限制 `script-src 'self'`、`frame-src blob: data:`；**不添加 INTERNET 权限**。EPUB 字节从 Dart 通过 `FlutterBridge` 分块 base64 传入 JS，避免引入本地 HTTP 服务。
- 只支持无 DRM EPUB 2/3 重排版；书籍自带脚本按 foliate-js 的 CSP 建议被阻断，不声称恶意样本验证。固定版式、复杂排版、图片/脚注和大书籍后续验证。
- 阅读位置用语义 **CFI**，存入 schema v4 的 `epub_reading_states`（另存 fraction/fontScale/theme）；页码只用于 PDF，不作为 EPUB 位置。
- 备份格式：ZIP 内 `.epub` 与 PDF 同等对待；schema 4 合并 `epub_reading_states`。恢复接受 schema 3 旧备份（不存在该表时跳过），保证旧备份仍可恢复。
- M5 UI 只承诺最小闭环：目录、上一页/下一页、字号 80–160%、浅色/羊皮纸/深色主题；M7 按 ADR-0010 增加选文/高亮/文字批注，搜索或手写卡片仍未做。

## 兼容性

- 设备 Huawei WebView 114.0.5.302 缺 `Object.groupBy`/`Map.groupBy`，在 `main.js` 提供 polyfill。
- 真机以自制 EPUB 2（NCX）与 EPUB 3（nav）样本验证导入、正文、目录、翻页、字号/主题、返回重开恢复 CFI。
- 备份真机 ZIP：schema 4，包含 2 个 `.epub` 文件与 2 行 EPUB 状态。

## 真实书兼容修订（0.9.1+12）

- 真实书《回到马克思》的 OPF 由转换工具重建：缺少 `dc:title`，manifest 未列出正文引用的图片。`main.js` 打开书后读取 ZIP/container，把缺失的图片/CSS/字体/音视频资源（按扩展名）补入 `book.resources.manifest`，再初始化首节；只在内存处理，不改文件、CSP 或权限。
- 书名回退：OPF `dc:title` → NCX `docTitle`（清理 `_流式`/`(copy)` 等）→ 清理后的文件名 → `未命名 EPUB`；`LibraryScreen` 会对旧的“未命名 EPUB”自动调用 `updateDocumentTitle` 修复。
- 真机验证：9.2 MB 真实书版权页的马克思像/故居照片显示；旧记录自动改名为“回到马克思”，0.9.1+12 release 复验通过。
- 限制：仅按扩展名补已知资源类型；不修复所有畸形 OPF；脚注、固定版式、超大文件仍未验证。

## 后果

- 不依赖网络/服务器，安全边界更小；代价是字节传输走 JS 字符串分块，大书籍性能尚未验证。
- 无选文/批注；没有 PDF 定版副本。若后续增加这些能力，须单独设计 CFI 锚点和导出，不改变本 ADR 的只读边界。

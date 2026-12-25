# AGENTS.md

本仓库的 agent 交接规则。设计基线是根目录 `README.md`；当前实现状态与证据看 `docs/handoff.md` 和 `docs/compatibility.md`。

## 仓库根

`F:\Projects\PDF Reader\PDF-and-ebook-readers`

父目录 `F:\Projects\PDF Reader` 有一个空 `.git`，不要在那里执行 `git add`/`git commit`/`git push`，也不要把内层仓库作为嵌套仓库加入外层。

## 开始任何任务前

1. 读 `README.md` 的相关章节（设计基线，不是已验证结果）。
2. 读 `docs/handoff.md`（当前完成项、证据、已知问题、下一步）。
3. 涉及坐标/协议/导出/数据迁移时读 `docs/adr/`。
4. 涉及设备/格式兼容时读 `docs/compatibility.md`。
5. 区分“设计”“已实现”“实测通过”；不要把后两者混写。

## 常用命令

```powershell
$env:JAVA_HOME='F:\SDK\jdk21'
$env:ANDROID_HOME='F:\SDK\android-sdk'
$env:PATH="F:\SDK\flutter\bin;F:\SDK\jdk21\bin;F:\SDK\android-sdk\platform-tools;$env:PATH"

flutter pub get
dart run melos analyze
dart run melos test          # Windows 本机需要 VS C++ 工具链；否则用 CI
dart format --output=none --set-exit-if-changed packages apps/reader/lib apps/reader/test tool
pnpm install --frozen-lockfile
pnpm check
dart run tool/generate_fixtures.dart --check
flutter build apk --release --target-platform android-arm64
```

修改 `packages/storage` 的 Drift 表后，在 `packages/storage` 运行 `dart run build_runner build` 并提交生成的 `.g.dart`；本机 Windows 缺 VS C++ 时 storage/app 的 Flutter 测试在 CI 运行。

## 不可违反的约束

- `domain` 不依赖 Flutter/WebView/厂商 SDK；`reader_pdf` 是唯一接触 pdfrx/PDFium 的 Dart 包；UI 不直接调用 FFI。页面几何解析使用纯 Dart；PDFium 写操作（导出）必须通过 `PdfrxEntryFunctions.compute` 在 pdfrx worker isolate 内执行，不得从主/UI isolate 直接调用。`storage` 只负责 SQLite/文件与阅读状态，不决定页面显示或 AI 提示词。
- M2 导入 PDF 使用 PDF 用户坐标几何手写；UserUnit≠1 或原生几何与渲染尺寸不符时必须拒绝手写，不得静默错位。笔迹按 schema v3 持久化；改动笔迹格式/表结构必须补迁移与旧样本测试。备份/恢复是合并语义，改动格式必须保持旧备份可读或写迁移。
- 持久化坐标必须是 PDF 用户坐标；不得保存屏幕像素、设备像素或 PDFium 临时字符索引。缩放/平移只改视图变换，必须先把输入点逆变换回基础视图再转 PDF 用户坐标；不得在缩放时直接按屏幕像素落库。缩放后写笔迹/复位/强杀重开必须验证位置对齐。
- EPUB 位置只用 CFI（`epub_reading_states`），不得以屏幕页码/章节索引作为唯一位置；EPUB 文字高亮/批注只以 CFI range + exactQuote + 上下文为锚点，存 schema v5 `epub_text_annotations`，不得用屏幕坐标或页码代替。WebView 页面 CSP 必须保持 `script-src 'self'`，不要给应用加 INTERNET 权限，不要绕过 foliate-js 的脚本隔离。改 `tool/epub_reader/main.js` 后要重新生成 bundle，并在 Huawei WebView 114 上回归（Object/Map.groupBy polyfill）。备份必须包含 `.epub` 与 EPUB 状态/文字批注，并保持旧 schema 备份可恢复。
- 画笔设置把种类、粗细、颜色分开，复用 `Brush` 合同；新增设置不得偷偷改变 stroke schema；若必须新增字段/枚举，按协议版本变更流程补迁移和旧样本。不要加压力灵敏度、笔画稳定、出墨速度等用户未要求的高级参数。
- `contracts/versions.json` 是协议版本单一事实来源；改 Schema 必须同步正反例、Dart 编解码测试，并说明版本影响。
- 不提交用户书籍、真实论文库、数据库、API Key、`.env`、keystore/签名证书、构建产物。
- 不把“能打开”当成导出/兼容性验证通过；坐标/导出必须跨引擎重开核对。
- 不为了“优化”顺手更换主框架、删除兼容层或重写笔迹格式；架构变化先写 ADR。
- 不自动接受未知的新协议版本；不静默丢弃未知字段。
- 修改数据/导出/坐标时，必须补迁移、旧样本和失败恢复路径。

## Git 约定

- `main` 保持可构建；功能用短分支，提交信息用 conventional commits：`feat:`/`fix:`/`docs:`/`test:`/`refactor:`/`chore:`。
- 首次初始化提交已在 `main`；之后每个任务一个完整提交，不把无关改动混在一起。
- 不提交构建产物；APK 放 GitHub Releases 或本地交付，不入源码分支。
- 推送失败时记录具体错误，不伪造成功。

## 任务结束必须更新

`docs/handoff.md`：完成项、文件/提交、实际执行的检查、未执行原因、已知问题、下一项最小可做任务。必要时更新 `docs/compatibility.md` 和 ADR 状态。

# Contributing

感谢参与。先读根 `README.md`（设计基线）、`docs/handoff.md`（当前状态）和 `docs/adr/`（已记录的决定）。M0 的实现范围很窄，请不要在没有 Issue/ADR 的情况下扩大平台或格式承诺。

## 环境

见 [`docs/development.md`](docs/development.md)。M0 实测工具链为 Flutter 3.50.1 / Dart 3.14.0、JDK 21、Android SDK 36、Node 24.18.0、pnpm 12.25.1。依赖与锁文件必须提交；不要用 `latest` 覆盖已验证组合。

## 工作流

1. 一个分支只做一件完整任务：`feat/pdf-export`、`fix/ink-rotation`、`docs/architecture`；agent 分支用 `codex/<issue>-<short-name>`。
2. 提交信息使用 `feat:`、`fix:`、`docs:`、`test:`、`refactor:`、`chore:`。
3. 小步 PR，默认 squash；重要协议/数据/导出决定先写 ADR。
4. 不要强推 `main`，不要删除发布标签；不要提交构建产物、用户书籍或密钥。
5. 修改依赖时检查许可证、维护状态、目标平台与原生库体积。

## 必须通过的检查

```bash
dart run melos analyze
dart run melos test
dart format --output=none --set-exit-if-changed packages apps/reader/lib apps/reader/test tool
pnpm check
dart run tool/generate_fixtures.dart --check
```

Windows 本机如缺少 VS C++ 工具链，`melos test` 会因 pdfrx native asset 失败；必须在 CI 记录通过的证据，或在 PR 中明确说明未执行原因。

## 数据、坐标与协议

- 持久化坐标使用 PDF 用户坐标；页面旋转/CropBox/UserUnit 必须进入变换，不得用 `y = height - y` 概括所有文档。
- 修改 `contracts/*.schema.json` 必须同步正反例、`examples/manifest.json`、Dart 编解码测试和版本说明。
- 未知的更高协议版本必须拒绝写入并提示升级。
- 数据结构改动必须附迁移、旧版样本和失败恢复路径。

## PR 内容

PR 模板要求写出：问题与目标、最终行为、数据/协议/接口变化、验证命令与证据、已知限制。不要用一个“测试通过”替代分项证据；未验证的设备/格式要明确标注。

## 许可证

项目采用 MIT（见 `LICENSE`）。提交即表示同意以该许可证发布你的贡献。第三方代码/字体/样本按各自许可证单独保留，不能用项目许可证覆盖。

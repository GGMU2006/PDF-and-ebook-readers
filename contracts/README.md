# Contracts

跨端交换协议的单一事实来源。Dart、TypeScript 与未来的导出/导入实现都必须遵守本目录；不得在客户端各自定义同名字段的不同含义。

## 版本

`versions.json` 固定四个独立版本：

| 字段 | 含义 |
| --- | --- |
| `schemaVersion` | 本地数据库 schema 版本 |
| `protocolVersion` | `.readerpack` 交换协议版本 |
| `strokeFormatVersion` | 笔迹采样格式版本 |
| `layoutVersion` | 排版/打印输出版本 |

M0 全部为 `1`。`protocolVersion` 为 `1` 的 Schema 使用 `additionalProperties: false` / `unevaluatedProperties: false` 严格校验：**v1 不接受未知字段**。任何新增字段、语义变化或符号约定变化都必须提升对应版本号，并同时提供读取旧版的路径；读取到更高版本必须拒绝写入并提示升级，不能丢弃未知字段后继续保存。

## 文件

| 文件 | 内容 |
| --- | --- |
| `common.schema.json` | UUID、SHA-256、0-based pageIndex、PDF 用户坐标点/四边形、颜色、相对路径 |
| `anchor.schema.json` | PDF 锚点（documentVersionId + pageIndex + 逐行 quad + 引文上下文）；EPUB 锚点（spineHref + cfiRange + exactQuote + prefix/suffix） |
| `annotation.schema.json` | highlight / note / ink / region 四类批注与 payload |
| `stroke.schema.json` | 单条笔迹：格式版本、所属文档版本、页索引、画笔、采样点 |
| `readerpack-manifest.schema.json` | `.readerpack` 内 `manifest.json` 的结构 |

坐标约定：**所有持久化坐标都是未应用旋转的 PDF 用户坐标**（y 向上）；`pageIndex` 从 0 开始，UI 页码为 `pageIndex + 1`；绝不保存屏幕像素、设备像素或 PDFium 临时字符索引。

`.readerpack` 暂定布局：

```text
manifest.json
annotations.json
strokes/<strokeId>.json
assets/<assetId>/<originalFileName>
```

清单不得包含 API Key、令牌、设备私有绝对路径或用户主目录路径。

## 校验

```bash
pnpm install --frozen-lockfile
pnpm check
```

`tool/contracts/validate.mjs` 会：

1. 编译 `contracts/*.schema.json`，检查 `$id` 唯一且以文件名结尾；
2. 校验 `examples/manifest.json` 中所有正例通过、所有反例失败；
3. 检查示例目录中没有未登记的 JSON 文件。

新增或修改协议时：更新 Schema、补充正反例并登记到 `examples/manifest.json`、运行 `pnpm check`、同步 Dart 模型的编解码测试，并在提交说明中标注版本变化。

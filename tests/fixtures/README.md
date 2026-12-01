# Test fixtures

`pdf/g0-basic.pdf` 由 `tool/generate_fixtures.dart` 生成，不含第三方内容，随项目以 MIT 许可分发。

## g0-basic

- 3 页：A4 竖版、A4 横版、A4 竖版带 `/Rotate 90`。
- 每页含网格、四角/中心标记、页面标签和 `documentVersionId` 文本；用于 PDF 渲染、坐标换算与手写对齐的人工核对。
- 当前 PDF SHA-256：`aa8aafffd2ae385e10b4a4374346d6ff5d88e2cae3d6e6624879621f17ad10e4`（3729 bytes）。
- `g0-basic.manifest.json` 记录每页 MediaBox/CropBox/rotation/UserUnit、期望显示尺寸、文档版本 ID 与 PDF 哈希。

`apps/reader/assets/fixtures/` 下有相同副本供 APK 打包；两份必须字节一致。

## 重新生成与校验

```powershell
dart run tool/generate_fixtures.dart          # 写入 fixtures
dart run tool/generate_fixtures.dart --check  # CI：任何漂移即失败
```

修改生成器后必须同时提交 PDF、manifest 和两份副本，并在提交说明中记录新的哈希。

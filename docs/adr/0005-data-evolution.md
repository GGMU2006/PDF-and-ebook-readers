# ADR-0005：数据与协议演进

- 状态：Proposed（待 G0-6 往返证据）
- 日期：2026-12-01

## 背景

数据库、交换包、笔迹格式和排版/打印输出有各自的兼容约束，不能用应用版本号代替。跨设备交换和备份必须能识别“更新版本的数据”，不能静默丢字段或用时间戳覆盖冲突。

## 决定

1. 四个版本独立演进：
   - `schemaVersion`：本地数据库 schema；
   - `protocolVersion`：`.readerpack` 交换协议；
   - `strokeFormatVersion`：笔迹采样格式；
   - `layoutVersion`：排版/打印输出版本。
2. `contracts/versions.json` 是版本单一事实来源；Dart 常量由测试与 JSON 对齐。
3. v1 Schema 严格：未知字段拒绝。任何新增字段/语义变化必须提升对应版本号，并保留旧版读取路径。
4. `.readerpack` 是带版本的 ZIP：`manifest.json + annotations.json + strokes/ + assets/`；清单记录资产哈希、文档版本、协议版本；不包含密钥、令牌、设备私有路径。
5. 导入检查 Schema、解压路径、大小和所有哈希；重复 `operationId` 不重复生成笔记；同一笔记出现互不包含的修订时保留冲突副本。
6. 未知的新协议拒绝写入并提示升级，不能丢弃未知字段后继续保存。
7. 数据库迁移前自动快照；备份使用 SQLite 一致性机制；恢复先解压到临时目录并验证，失败保留旧目录。

## 备选方案与取舍

| 方案 | 不采用的原因 |
| --- | --- |
| 一个应用版本号覆盖全部兼容性 | 无法表达数据/协议/笔迹/排版的不同演进速度 |
| 允许未知字段并静默保留 | Dart/TS/未来导出器容易丢字段或误解语义 |
| 用最后修改时间合并 | 全局时钟不可靠，会静默覆盖 |
| 直接把 SQLite 放进网盘同步 | 活跃数据库文件不是安全的同步单元 |

## 当前实现（M0/M1）

已建立 `contracts/versions.json`、5 个严格 Schema、正反例、Node 校验器和 Dart 对齐测试。M1 建立 Drift `schemaVersion=1`：`Documents`、`DocumentVersions`、`LibraryAssets`、`ReadingStates`；M2 预览升到 `schemaVersion=2`，新增 `PageGeometries`（每页 media/crop/rotation/userUnit），`onUpgrade` 从 v1 创建该表；0.4.0+6 升到 `schemaVersion=3`，新增 `Strokes`（合同 JSON + page/zIndex），`onUpgrade` 从 v2 创建笔迹表。导入文件以内容哈希命名并写入应用文档目录，阅读位置按 documentVersion 持久化。CI 有手工 v1 SQLite → v3 迁移测试；真机 v2 数据库也已升级到 `user_version=3` 并保留两本书与几何。尚无备份、`.readerpack` 导入导出或同步实现；迁移失败/回滚尚未演练。

## 验证计划

G0-6：同一笔记包在 Flutter 与插件往返导入，模拟重复与冲突；未知字段/新版本处理明确，笔迹不丢失。

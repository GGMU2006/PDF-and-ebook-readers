# Pull Request

## 问题与目标

<!-- 这个 PR 解决什么问题？对应 Issue / ADR？ -->

## 最终行为

<!-- 用户可见的行为变化；未实现的部分必须写明。 -->

## 数据 / 协议 / 接口变化

<!-- schemaVersion / protocolVersion / strokeFormatVersion / layoutVersion 是否变化？
     是否新增或修改公开接口？需要迁移或兼容处理吗？ -->

## 验证

- [ ] `dart format --output=none --set-exit-if-changed` 通过
- [ ] `dart run melos analyze` 无问题
- [ ] `dart run melos test` 通过
- [ ] `pnpm check`（涉及 contracts 时）
- [ ] 相关设备 / 引擎 / 导出实测记录（如适用）

执行的命令与关键结果：

```text

```

## 已知限制

<!-- 明确写出未验证项、失败场景、后续任务。不要用“测试通过”代替分项证据。 -->

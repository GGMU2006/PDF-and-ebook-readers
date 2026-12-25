# ADR-0010: EPUB 选文高亮与文字批注

- 状态：Accepted（2026-12-26）
- 相关：ADR-0002（锚点）、ADR-0005（数据演进）、ADR-0007（备份）、ADR-0009（EPUB 运行时）

## 决策

- EPUB 正文的选区用 **CFI range + exactQuote + prefix + suffix + spineHref** 锚定；
  不存屏幕坐标、设备像素、页码或临时字符索引。CFI 是唯一位置来源，文本上下文
  为后续重定位校验保留。
- 当前以单表 `epub_text_annotations`（schema v5）落地 Anchor + Annotation 的首个
  投影：`id`、`documentVersionId` FK cascade、`spineHref`、`cfiRange`、
  `exactQuote`、`prefix`、`suffix`、`colorArgb`、`note`、`revision`、
  `createdAt`、`updatedAt`。同一版本同一 `cfiRange` 拒绝重复；更新只允许改颜色
  与批注并使 revision 递增；删除记录；文档删除级联。
- 高亮使用 foliate-js `Overlayer.highlight`。`create-overlay` 时按 index 恢复本页
  批注；`draw-annotation` 绘制高亮；`show-annotation` 发 id 回 Flutter 打开编辑。
  `addAnnotation/updateAnnotation/removeAnnotation/clearSelection/goToCfi` 通过
  `window.epubApp` 暴露。CSP 仍为 `script-src 'self'`，不引入网络。
- Flutter 端：选区浮条（高亮 / 批注 / 取消选择）、底部编辑面板（4 色、可选
  2000 字批注、保存/取消/删除）、AppBar 批注列表（计数、引用、批注、跳转 CFI、
  编辑）。打开 reader 前先载入批注，initialAnnotations 随 configure 进入 WebView。
- 备份：接受 schema 3/4/5；schema ≥4 合并 `epub_reading_states`，schema ≥5 合并
  `epub_text_annotations`；旧 v3/v4 备份仍可恢复。
- 已知限制：暂未用 exactQuote/prefix/suffix 对重新解析的 CFI 做核对或“待关联”
  提示；无 tombstone/同步冲突处理；未做跨页长选文的专项验收、搜索/排序/导出
  与撤销；EPUB 手写与定版 PDF 导出不在本 ADR 范围。

# Life in Bloom

## v1.2.0 — Calendar Integration

- Connect the installed Mac planner to the existing helper with read-only access to one file. Refresh, check the timestamp, or disconnect in three languages.
- The optional Mac helper now includes a login toggle and a Finder shortcut.
- Windows users retain offline planning and folder backups without the Mac helper.

## v1.1.0 — Desktop Edition

- Install Life in Bloom from the hosted site on macOS or Windows. The Flower Clock icon opens a standalone window.
- The service worker stores the planner shell for offline launches. New versions are checked online and can be applied after saving edits.
- Install guidance, offline status and update controls are available in English, Simplified Chinese and Japanese. The existing storage key and site URL are unchanged.

### Folder backups and restore

- Optional automatic saves to `data.json` and daily snapshots on desktop Chrome and Edge.
- Restore from a copied folder or JSON file, with validation, confirmation, one-step undo and external change detection.
- English, Simplified Chinese and Japanese instructions. Browser-only storage remains available.

## v1.0.0 — The First Bloom 🌿

First public release. Plan today, move tasks across days, save notes and review your week, month or year. Includes three languages, local JSON export, Trash and an optional read-only Mac calendar companion.

首次正式发布 · 初の一般公開版

## 发布前的设计迭代

以下按设计与开发过程回顾各阶段。版本号为整理时拟定的里程碑，未对应历史 Git 标签或独立发行包。

| 阶段 | 当时的问题 | 主要变化 |
| --- | --- | --- |
| v0.1 日页 | 隔天如何接上昨天的工作？ | 单文件 Web 原型，整合每日待办、进度、记录和周回顾。 |
| v0.2 一朝一夕 | 今天和日历两个页面有大量重复。 | 将月历折叠进今天页，加入明后日预览、苹果日历只读接入、回顾图表、搜索与备份。 |
| v0.3 好好生活 | 如何让工作页面也有生活气息？ | 确立中文品牌，加入晨光书房插画、暖色界面、时段问候、卡片拖动和跨日改期。 |
| v0.4 Life in Bloom / 日々、咲く。 | 如何降低记录门槛，适应三种语言？ | 加入中英日切换，合并记录类型，简化快速录入，优化月历入口和已完成事项展示。 |
| v0.5 时间之花 | 如何让日常操作更顺手，品牌更统一？ | 加入任务排序、快捷删除和回收站，精简待办编辑，完善七时段问候、三语排版和示例翻译，采用时间之花图标。 |

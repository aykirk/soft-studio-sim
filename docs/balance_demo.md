# 数值与 Demo 说明

> **Demo 锁（以 [`game/scripts/game_state.gd`](../game/scripts/game_state.gd) 为准）**  
> 改数值前先跑冒烟；本阶段不扩系统（不新事件类型 / 科技节点 / 员工模板）。完整版再堆甲方与事件。

## 冻结表

| 项 | 冻结值 |
|----|--------|
| `DEMO_CAMPAIGN_WEEKS` | **9** |
| `FULL_CAMPAIGN_WEEKS` | **18** |
| `bailouts_left` 初值 | **4** |
| bailout `loan` | **+60k**，口碑 −1 |
| `WEEK_DURATION_SEC` | **32** |
| `WORK_PACE` | **0.55** |
| 出身现金 | 富二代 **90** / 打工人·吃软饭 **50** / 技术 **30** |
| phase→夜景 | Demo 周 ≥ **6**，完整 ≥ **10** |
| 开局默认现金常量 | `STARTING_CASH` **50**（会被出身覆盖） |

## 休闲养成基线

| 项 | 值 |
|----|-----|
| 开局 | 仅老板一人（全栈，工资 0） |
| 成长弧 | 小单独干 → 回款 → 招人 → 中大单分工 |
| 项目分档 | `stage` 1/2/3；口碑/人数解锁 |
| Demo | **9 周** |
| 完整版 | **18 周** |
| 翻车/变更 | 整体偏软；单人期更软 |

小单示例：`P01` / `P12` / `P07`（stage 1）。中单需口碑≥1 或已招人。

## Content freeze

Demo 包锁定期间：

- **禁止**新增事件 ID、科技节点、员工模板、经营环
- **允许**修 Bug、UX/办公室表现、文档对齐
- 完整版内容在分支/里程碑再开

## 冒烟

```bash
.venv/bin/python tools/balance_smoke.py
/tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_leads.gd
```

## Demo 导出

```bash
bash tools/export_demo.sh
/tmp/Godot.app/Contents/MacOS/Godot --path game -- --demo
```

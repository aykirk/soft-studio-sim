# Studio Cashflow（回款日之前）

像素风「软件定制 / 外包工作室」模拟经营。接项目、排人手、扛需求变更，别让公司在回款前破产。

## 一句话卖点

经营一家像素风软件定制公司：接项目、排人手、扛需求变更，别让公司在回款前破产。

## 仓库结构

| 路径 | 说明 |
|------|------|
| `data/` | 项目卡、事件、员工模板（JSON） |
| `tools/paper_prototype.py` | 12 回合纸面/表格原型（终端可玩） |
| `art/` | 美术规范与资产清单 |
| `game/` | Godot 4 垂直切片工程 |
| `docs/` | 设计笔记、本地化、发售检查清单 |
| `steam/` | 商店页文案、标签、Trailer 脚本 |

## 快速开始（无需 Godot）

```bash
cd /Users/kirk/dev/soft-studio-sim
python3 tools/paper_prototype.py
```

## Godot 垂直切片

1. 安装 [Godot 4.3+](https://godotengine.org/download)（本机若无 Homebrew，直接下官方 zip 即可）
2. 用 Godot 打开 `game/project.godot`
3. 运行主场景 `res://scenes/main.tscn`

### Demo 模式（9 回合）

```bash
Godot --path game -- --demo
# 或导出（需已下载对应版本 export templates）
bash tools/export_demo.sh   # → build/demo/
```

操作提示：派员工后时间自己走；上方倍速；底部为本周加成。完整局约 18 周（休闲节奏）。说明见 `docs/feel_pass.md`。数值见 `docs/balance_demo.md`。

## 美术（Aseprite）

- 规范：`art/ART_BRIEF.md`
- 任务板：`art/ASEPRITE_TASKS.md`
- 调色板：`art/palette/studio_cashflow.gpl`
- P0–P2 像素资产已生成；Steam 物料在 `steam/artwork/`
- 重新生成并同步：`bash tools/sync_art_to_godot.sh`
- Steam 胶囊重生成：`.venv/bin/python tools/paint_steam_capsule.py`
- 真机截图 + Trailer：
  ```bash
  Godot --path game --resolution 1280x720 -- --capture
  .venv/bin/python tools/build_trailer.py
  ```

## 约束（V1）

- 周期 3–6 个月，预算 ≤ ¥1 万
- 单核心循环：接单 → 组队 → 事件 → 交付 → 回款/口碑 → 招人
- 不做四时代编年史；AI 仅作中后期压力事件
- 切片通过前不开 Steam 空商店页

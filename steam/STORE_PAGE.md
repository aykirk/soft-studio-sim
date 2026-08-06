# Steam 商店页草稿（切片通过后再提交）

> 状态：**未上架**。按计划：垂直切片验收通过后再交 $100 开页。

## 基础信息

| 项 | 内容 |
|----|------|
| 暂定名（EN） | Studio Cashflow |
| 暂定名（CN） | 回款日之前 |
| 开发者 | （你的工作室名） |
| 类型 | Indie, Simulation, Management |
| 定价建议 | ¥18–36 / $4.99–$9.99 |
| 首周折扣 | -10%～-20% 可测 |

## 短介绍（CN）

经营一家软件定制工作室。接甲方项目、分配程序员、应付「就一个小按钮」，还要熬到回款日。像素风模拟经营，真实外包喜剧。

## Short description (EN)

Run a custom software studio. Take client projects, assign developers, survive scope creep, and cash the invoice before payroll kills you. A pixel management sim with agency comedy.

## 长介绍要点（CN）

- 接单与拒单都有代价
- 排期、变更、周五上线、催款
- 招人养团队，盯紧现金流
- 中后期 AI 浪潮：提效、幻觉、报价被压
- 灵感来自真实软件定制公司日常（虚构夸张）

不要写「类开罗」作主句。

## 标签

Simulation, Management, Pixel Graphics, Singleplayer, Indie, Comedy, Difficult, Resource Management  
中文区强调：模拟经营、养成、独立游戏

## 视觉物料清单

已生成（`steam/artwork/`，脚本 `tools/paint_steam_capsule.py`）：

| 文件 | 用途 |
|------|------|
| `capsule_460x215.png` | 小胶囊 |
| `capsule_main_616x353.png` | 主胶囊 |
| `header_460x215.png` | 库中头图 |
| `library_hero_3840x1240.png` | 库英雄图 |
| `capsule_night_460x215.png` | 夜景变体备选 |
| `screenshot_01_office.png` | 截图草稿：日景办公室 |
| `screenshot_02_night.png` | 截图草稿：夜景加班 |
| `screenshot_03_ui.png` | 截图草稿：线索/事件 UI |

上架前请用 Godot **F5 真机截图**替换 `screenshot_03`（系统 UI 更真实）。另需补齐 ≥5 张真机截图与 30–60s Trailer。

## 真机截图与 Trailer（已产出）

抓取命令：

```bash
Godot --path game --resolution 1280x720 -- --capture
.venv/bin/python tools/build_trailer.py
```

| 文件 | 说明 |
|------|------|
| `screenshot_03_ui.png` | **已用真机帧替换**（周五上线事件） |
| `screenshot_01`–`06` | boot / night / assign / achievements / midgame |
| `trailer/trailer_15s.gif` | 横版预告 |
| `trailer/trailer_vertical_15s.gif` | 竖版短视频 |
| `trailer/trailer_15s.mp4` | 有 ffmpeg 时生成 |

## Next Fest

切片 + Demo 就绪后报名临近 Steam Next Fest。Demo 截取前 1–2 小时或前 6～8 回合。

## 上架检查清单

- [ ] 切片试玩通过（20 分钟想继续）
- [ ] Steamworks 账号与 $100
- [ ] 商店页文案双语
- [ ] 真机截图与胶囊
- [ ] 构建通过 Steam Deck 基础验证（可选）
- [ ] 年龄分级问卷
- [ ] 愿望单公开后同步短视频《甲方的一百种死法》

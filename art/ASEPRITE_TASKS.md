# Aseprite 美术任务清单

调色板：`art/palette/studio_cashflow.gpl`

## P0（终稿）

UI / 办公室日景 / 三角色 / 三甲方 — 见 `tools/paint_*.py`

## P1（终稿）

bigtech·buddy / pm·design / 4 事件插图 / 3 props — `tools/paint_p1.py`

## P2（终稿）

| 状态 | ID | 文件 | 说明 |
|------|-----|------|------|
| **终稿** | **员工变体** | `ch_dev_alt_orange/purple`, `ch_sales_alt_teal`, `ch_qa_alt_pink` | 招聘池已挂 sprite |
| **终稿** | **夜景办公室** | `sc_office_night.png` | 阶段 2 自动切换；与日景同构图干净大色面 |
| **终稿** | **成就图标×8** | `achievements/ach_*.png` | 对齐发售清单 8 成就 |

脚本：`tools/paint_p2.py`  
预览：`art/export/p2_preview_x4.png`

## 气质（对标 art/refs）

- 夜景：**冷墙 + 暖灯光池 + 窗外暖窗**（借参考城市场景的冷暖，不借可玩地图）
- 室内：边缘家具可读，**中部工位区留空**给运行时 Desks
- UI：半透明深色 + 橙强调 `#E87B2C`（程序 chrome 已先行；P3 换真贴图）

## 后续（抛光）

- [x] Steam 胶囊/截图合成 → `steam/artwork/`
- [x] **P1 办公室氛围重绘** → `tools/paint_sc_office.py`（日夜 + decor_*）
- [x] **P2/P3** → `tools/paint_art_p2p3.py`（desk_tile、back 帧、UI icons、chip/frame）
- [x] **P4** → `tools/paint_sc_city_night.py` + 标题屏 / Steam 胶囊接夜城
- [x] **弹窗包** → `tools/paint_modals.py`（modal 外框、事件、成就）
- [ ] Aseprite 手绘加深（可选）

## 禁止

平滑缩放；开罗商标；随意扩色板

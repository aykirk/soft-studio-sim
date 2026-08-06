# 美术规范 — Studio Cashflow（回款日之前）

供美术对齐的像素资产规范。目标气质：**开罗式可读 UI + 当代软件公司喜剧感**，不要抄开罗商标/具体 UI 布局。

## 技术规格

| 项 | 值 |
|----|-----|
| 基础分辨率 | 320×180 逻辑像素，整数倍放大到 1280×720 / 1920×1080 |
| 像素密度 | 角色约 16×24 ～ 32×48；UI 控件整数像素对齐 |
| 调色板 | 限制 32～48 色；主色深蓝灰办公 `#2B3A4A`，强调橙 `#E87B2C`，成功绿 `#3FA66B`，危险红 `#D94A4A`，纸白 `#F4F0E8` |
| 轮廓 | 1px 深色描边；避免光滑抗锯齿 |
| 导出 | PNG，透明背景；命名 `snake_case` |
| 工具 | Aseprite 优先（或 LibreSprite） |

## 视角与场景

- **主场景**：办公室侧视或 3/4 俯视一条（选一个坚持到底）
- **推荐**：侧视一层办公室 — 左前台/商务区，中开发工位，右会议室玻璃房
- 可升级件：绿植、双屏、咖啡机、沙发、老板鱼缸（开罗式设施感）

## Demo 必需资产清单（P0）

优先级从高到低，切片只做 P0。

### P0 — 垂直切片

| ID | 资产 | 尺寸参考 | 说明 |
|----|------|----------|------|
| UI_frame | 窗口框 / 面板九宫 | 可平铺 | 项目卡、事件弹窗共用 |
| UI_btn | 按钮 3 态 | 72×20 | normal/hover/pressed |
| UI_icons | 现金、口碑、精力 | 12×12 | HUD |
| SC_office | 办公室背景 | 320×180 | 一张主背景即可 |
| CH_sales | 商务小人 | 16×24 | 待机 2 帧 |
| CH_dev | 开发小人 | 16×24 | 打字 2 帧 |
| CH_qa | 测试小人 | 16×24 | 待机 2 帧 |
| CL_startup | 甲方-创业 | 32×32 头像 | 项目卡用 |
| CL_traditional | 甲方-传统 | 32×32 | |
| CL_gov | 甲方-政府味 | 32×32 | |
| CARD_bg | 项目卡底板 | 120×64 | |

### P1 — Demo / 商店页

- 大厂外包、熟人客户头像
- 产品 / 设计岗位小人
- 设施：咖啡机、双屏、鱼缸
- 胶囊图构图所需：Logo 字标、角色群像、办公室横幅
- 事件插图 4 张（变更、周五上线、催款、AI 幻觉）— 可先用表情包风半身

### P2 — 完整版

- 更多员工差异发型/衣服（模板染色即可）
- 办公室夜间/加班灯光变体
- 成就图标

## 项目卡 UI 线框

```
+----------------------------------+
| [头像]  项目名                    |
| 客户类型 · 金额 · 工期            |
| 「一句话 pitch」                  |
| D:?  V:?  Q:?     [接] [拒]       |
+----------------------------------+
```

字体：中文可用「站酷快乐体 / 思源黑体」像素感位图，或引擎 BitmapFont；正文可读优先于花哨。

## 命名约定

```
art/src/          # Aseprite 源文件
art/export/ui/
art/export/chars/
art/export/clients/
art/export/scene/
```

## 法律与风格

- 不使用开罗 / Kairosoft 商标、角色、Logo
- 可「像素菜单经营」气质相近，布局与文案原创
- 勿使用真实客户商标作头像

## 验收标准

- 320×180 下项目卡文字可辨认
- 三种甲方头像 3 米外能区分
- 主色与强调色在商店页缩略图仍可识别

## 当前进度（工程侧）

- [x] 调色板 `palette/studio_cashflow.gpl`
- [x] P0–P2 占位/终稿脚本资产（见 `ASEPRITE_TASKS.md`）
- [x] **P1 氛围重绘（对标参考图气质）**：`tools/paint_sc_office.py`
  - 日/夜 `sc_office*`：顶灯光池、窗外星城、DESK_SAFE 中部地毯留空
  - Decor：`decor_plant` / `decor_poster` / `decor_light_strip`（`OfficeDecor` 常驻）
  - 参考归档：`art/refs/`（概念参考，非最终）
- [x] **P2**：`desk_tile*` 叠放 + `ch_*_back_f*` 背影真帧 + `decor_whiteboard`（`tools/paint_art_p2p3.py`）
- [x] **P3**：metric/tab icon、`chip_toast`、`ui_frame`/`card_bg` 接线（同脚本）
- [x] **P4**：夜城氛围 `sc_city_night.png` — 标题屏背景 + Steam 胶囊（`tools/paint_sc_city_night.py` / `paint_steam_capsule.py`）
- [x] **弹窗美术包**：`ui_modal_panel` + 事件插图/成就重绘（`tools/paint_modals.py`）
- [ ] 可选：Aseprite 手绘加深、ffmpeg MP4、BGM

# 手感验收 — 软实时周时钟

## 操作（开罗式）

1. 左侧竖 tab 打开面板（再点同一 tab **收起**）；办公室是主画面  
2. 点「线索」接单 → 自动切到「项目」；点办公室员工 → 点项目派活（也可拖员工到项目）  
3. **无人开工时时间暂停**；派活后周条才走。选人待派时也会暂停  
4. 上方 **❚❚ / ▶ / ▶▶ / ▶▶▶**；待命时点 ▶ 可空转一周（等回款/刷线索）  
5. 底部是本周**加成**（加班/催款/培训/放羊），不是结束回合  
6. 事件弹出时自动暂停；选完继续  
7. 周条走满 → 发工资、线索老化/新进、进入下一周  
8. **资金告急**：发薪后现金为负时弹出续命（透支/拖欠/裁员等，共 **4** 次）；低现金会自动暂停预警  

开局现金由老板人设决定（约 **30–90k**，默认档 50k）。一周约 **32 秒**（×1）。HUD 显示剩余「续命」次数。

开局有 **三步教练**（顶栏 Hint）：接线索 → 派活 → 看时间走动。

```bash
/tmp/Godot.app/Contents/MacOS/Godot --path game
/tmp/Godot.app/Contents/MacOS/Godot --path game -- --demo
```

## 验收

Demo 整包勾选（冻结 + 核心环 + 商店前置）：[`DEMO_ACCEPTANCE.md`](DEMO_ACCEPTANCE.md)。

- [x] 开业后侧栏默认收起，办公室为主锚  
- [x] 点竖 tab 展开面板；再点同一 tab 收起  
- [x] 接单成功切到项目并展开面板  
- [x] 未派活时周条不动  
- [x] 派活后进度与周条才涨  
- [x] 倍速明显加快周条  
- [x] 事件会暂停时钟  
- [x] Demo **9** 周能结束（完整 **18**）  
- [x] 前 2 周不自动乱切侧栏页  

## 技术

- [`game_state.gd`](../game/scripts/game_state.gd)：`tick` / `week_t` / `_time_should_flow` / `run_while_idle`  
- [`main.gd`](../game/scripts/main.gd)：`_collapse_side_panel` / `_expand_side_panel` / `coach_step`  
- 内部仍用 `turn` 计周；玩家感知是时钟  

自动化：`Godot --path game -- --capture`

数值冻结见 [`balance_demo.md`](balance_demo.md)。

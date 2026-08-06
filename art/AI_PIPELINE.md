# AI + Aseprite 流水线（可选加速）

AI **只出概念参考**，最终像素必须在 Aseprite 完成。

## 目录

- `art/refs/` — AI/手绘概念图（不进 Godot）
- `art/export/` — 游戏用 PNG（唯一引擎输入）
- `art/src/` — `.aseprite` 源文件

## 推荐提示词骨架（办公室）

```
pixel art, 320x180, side-view small software office interior,
reception desk left, developer desks with dual monitors center,
glass meeting room right, limited palette dark blue-gray #2B3A4A
and orange accent #E87B2C, cream UI paper #F4F0E8, 1px outlines,
no anti-aliasing, kairosoft-inspired management game style,
no logos, no readable trademarks
```

## 甲方头像

```
32x32 pixel art bust portrait, [startup founder / traditional
executive / government official], limited palette, 1px outline,
transparent background, game UI avatar
```

## 步骤

1. AI 出图 → 丢进 `art/refs/`
2. Aseprite 新建正确尺寸画布，**描像素**或降采样后手修
3. Load `palette/studio_cashflow.gpl`，合并颜色
4. 导出到 `export/`，覆盖占位图

## 许可提醒

确认所用 AI 服务的商用条款；上架 Steam 前保留「人工像素重绘」记录更稳妥。

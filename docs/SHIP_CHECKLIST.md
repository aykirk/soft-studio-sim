# 发售与打磨清单（Ship Polish）

## 本地化

- 数据层：`data/*.json` 已含 `*_en` 字段
- Godot：主界面语言切换按钮（中/EN）
- 商店页：见 `steam/STORE_PAGE.md`

## 定价

| 区域 | 建议 |
|------|------|
| CN | ¥28 首发，首周 -15% → ¥23.8 |
| US | $6.99，首周 -15% |
| 勿 | 首发 ¥68 而内容像 Demo |

## 内容冻结规则

发售前 3 周：禁止新系统；只修崩溃、卡关、数值崩、文案。

## 成就（精简 8 个）

1. 接第一单  
2. 活过第 4 回合  
3. 第一次回款  
4. 拒绝周五上线  
5. 招满 6 人  
6. 交付大屏项目  
7. 触发 AI 幻觉事件  
8. 18 回合不破产（Demo：活过收官）  

## 发售后 2–4 周小更新

- 新甲方类型 2 个  
- 新事件 3 个  
- **不做**四时代编年史（留 DLC）

## Demo 边界

- Demo **9 周**收官（完整版 **18 周**）；续命 **4** 次  
- 详见 [`balance_demo.md`](balance_demo.md) 冻结表；以 `game_state.gd` 为准  
- 愿望单 CTA 在 Demo 结束页  

## 构建

Godot：Project → Export → Windows / macOS / Linux  
Steamworks：Depot 上传（切片通过后配置）

# 本地化说明

游戏内文案采用 JSON 双字段（`name` / `name_en`）+ UI 语言切换，避免首版强依赖 gettext。

商店页双语见 `steam/STORE_PAGE.md`。

后续若接入正式本地化：

1. 用 Godot Pot 生成收集  
2. 导出 zh_CN / en  
3. 在 Project Settings → Localization 挂载

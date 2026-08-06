# Aseprite 源文件目录

把对应 PNG 用 Aseprite 打开后另存为同名 `.aseprite`：

1. File → Open → `../export/...png`
2. Sprite → Color Mode 保持 RGBA
3. 面板 → Palettes → Load Palette → `../palette/studio_cashflow.gpl`
4. 重绘 / 细化后 Save As 到本目录

建议源文件：
- ui_frame.aseprite
- ui_btn.aseprite（3 帧：normal/hover/pressed）
- icons.aseprite
- card_bg.aseprite
- ch_sales.aseprite / ch_dev.aseprite / ch_qa.aseprite（各 2 帧）
- cl_*.aseprite
- sc_office.aseprite

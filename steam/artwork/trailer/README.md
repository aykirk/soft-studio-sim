# Trailer 产出

- `trailer_15s.gif`：横版预告（商店/即刻可用）
- `trailer_vertical_15s.gif`：竖版（抖音/B站短视频）
- `trailer_15s.mp4`：若本机有 ffmpeg 则生成

真机帧来自 `steam/artwork/capture/`（Godot `--capture`）。
重跑：
```bash
/path/to/Godot --path game --resolution 1280x720 -- --capture
.venv/bin/python tools/build_trailer.py
```

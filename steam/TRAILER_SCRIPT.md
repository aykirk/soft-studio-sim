# Trailer 脚本（30–45 秒）

## 结构

| 秒 | 画面 | 字幕 |
|----|------|------|
| 0–3 | Logo + 办公室像素全景 | Studio Cashflow / 回款日之前 |
| 3–8 | 线索弹窗：暴利单「两周上线」 | 接还是不接？ |
| 8–15 | 拖员工到项目 / 进度条涨 | 人手永远差一个 |
| 15–25 | 事件：「就一个小按钮」「周五上线」 | 甲方从不加班费里消失 |
| 25–35 | 现金变黄、催款、发工资 | 利润在账上，现金在路上 |
| 35–42 | AI 事件一闪 | 然后他们说必须上 AI |
| 42–45 | Wishlist / Coming Soon | 加入愿望单 |

## 已自动产出（真机帧）

```bash
# 1) Godot 真机抓取
Godot --path game --resolution 1280x720 -- --capture

# 2) 替换商店截图 + 合成预告
.venv/bin/python tools/build_trailer.py
```

| 文件 | 说明 |
|------|------|
| [`steam/artwork/trailer/trailer_15s.gif`](../artwork/trailer/trailer_15s.gif) | 横版 ~15s |
| [`steam/artwork/trailer/trailer_vertical_15s.gif`](../artwork/trailer/trailer_vertical_15s.gif) | 竖版短视频 |
| `trailer_15s.mp4` | H.264 1280×720（已生成） |

ffmpeg 通过 `imageio-ffmpeg` 安装到 `.venv`，并软链到 `.tools/ffmpeg`。

当前字幕贴合真机镜头：开局 → 派工 → 周五上线事件 → 中盘 → 夜景 → 成就 → Coming Soon。

## 收音

轻快像素 BGM + 键盘/微信提示音梗（原创或授权素材）。GIF 暂无音轨；导出 MP4 后可在剪映/DaVinci 加 BGM。

## 导出

- Steam：优先 H.264 1080p（装好 ffmpeg 后重跑 `build_trailer.py`）
- 短视频：用 `trailer_vertical_15s.gif` 或转码竖版 MP4

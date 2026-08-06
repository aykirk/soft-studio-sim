#!/usr/bin/env python3
"""Promote Godot capture shots into Steam artwork + build trailer GIF/MP4."""

from __future__ import annotations

import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
CAP = ROOT / "steam" / "artwork" / "capture"
ART = ROOT / "steam" / "artwork"
TRAILER_DIR = ART / "trailer"
FRAMES = CAP / "trailer_frames"

MAP = [
    ("shot_03_event.png", "screenshot_03_ui.png"),
    ("shot_01_boot.png", "screenshot_01_office.png"),
    ("shot_05_night.png", "screenshot_02_night.png"),
    ("shot_02_assigned.png", "screenshot_04_assign.png"),
    ("shot_06_achievements.png", "screenshot_05_achievements.png"),
    ("shot_04_midgame.png", "screenshot_06_midgame.png"),
]


def font(size: int):
    for p in (
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/Library/Fonts/Arial.ttf",
    ):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def subtitle_frame(base: Image.Image, text: str) -> Image.Image:
    img = base.convert("RGBA").copy()
    w, h = img.size
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    bar_h = 72
    d.rectangle([0, h - bar_h, w, h], fill=(20, 28, 36, 200))
    d.text((24, h - bar_h + 18), text, fill=(244, 240, 232, 255), font=font(28))
    out = Image.alpha_composite(img, overlay)
    return out.convert("RGB")


def build_trailer_sequence() -> list[tuple[Path, str, float]]:
    """(image path, subtitle, seconds)"""
    seq = []
    picks = [
        ("shot_01_boot.png", "Studio Cashflow / 回款日之前", 2.5),
        ("shot_02_assigned.png", "接单、排人——人手永远差一个", 3.0),
        ("shot_03_event.png", "甲方：周五能不能先上？", 3.5),
        ("shot_04_midgame.png", "利润在账上，现金在路上", 3.0),
        ("shot_05_night.png", "加班灯亮着，回款还没到", 2.5),
        ("shot_06_achievements.png", "活过每一周，都是成就", 2.5),
        ("shot_08_final.png", "Wishlist · Coming Soon", 3.0),
    ]
    for name, sub, sec in picks:
        p = CAP / name
        if p.exists():
            seq.append((p, sub, sec))
    return seq


def write_gif(seq: list[tuple[Path, str, float]], out: Path) -> None:
    frames = []
    durations = []
    for path, sub, sec in seq:
        fr = subtitle_frame(Image.open(path), sub)
        # downscale for gif size
        fr = fr.resize((854, 480), Image.Resampling.NEAREST)
        frames.append(fr)
        durations.append(int(sec * 1000))
    if not frames:
        print("no frames for gif")
        return
    frames[0].save(
        out,
        save_all=True,
        append_images=frames[1:],
        duration=durations,
        loop=0,
        optimize=True,
    )
    print("wrote", out.relative_to(ROOT))


def write_mp4_if_possible(seq: list[tuple[Path, str, float]], out: Path) -> bool:
    TRAILER_DIR.mkdir(parents=True, exist_ok=True)
    tmp = TRAILER_DIR / "_frames"
    if tmp.exists():
        shutil.rmtree(tmp)
    tmp.mkdir()
    idx = 0
    # 10 fps; duplicate frames by duration
    for path, sub, sec in seq:
        fr = subtitle_frame(Image.open(path), sub).resize((1280, 720), Image.Resampling.NEAREST)
        n = max(1, int(sec * 10))
        for _ in range(n):
            fr.save(tmp / f"f{idx:04d}.png")
            idx += 1
    ffmpeg = shutil.which("ffmpeg")
    candidates = [
        ffmpeg,
        "/opt/homebrew/bin/ffmpeg",
        "/usr/local/bin/ffmpeg",
        str(ROOT / ".tools" / "ffmpeg"),
    ]
    bin_path = next((c for c in candidates if c and Path(c).exists()), None)
    if not bin_path:
        # try download static ffmpeg for mac
        print("ffmpeg not found; skipping mp4 (gif available)")
        return False
    cmd = [
        bin_path,
        "-y",
        "-framerate",
        "10",
        "-i",
        str(tmp / "f%04d.png"),
        "-c:v",
        "libx264",
        "-pix_fmt",
        "yuv420p",
        "-crf",
        "20",
        str(out),
    ]
    subprocess.run(cmd, check=True)
    print("wrote", out.relative_to(ROOT))
    return True


def main() -> None:
    if not CAP.exists():
        raise SystemExit("Run Godot capture first: Godot --path game -- --capture")

    for src_name, dst_name in MAP:
        src = CAP / src_name
        if src.exists():
            shutil.copy2(src, ART / dst_name)
            print("updated", dst_name)

    TRAILER_DIR.mkdir(parents=True, exist_ok=True)
    seq = build_trailer_sequence()
    write_gif(seq, TRAILER_DIR / "trailer_15s.gif")
    write_mp4_if_possible(seq, TRAILER_DIR / "trailer_15s.mp4")

    # also 9:16 vertical crop for shorts
    vert_frames = []
    durs = []
    for path, sub, sec in seq:
        im = subtitle_frame(Image.open(path), sub)
        w, h = im.size
        # center crop to 9:16 of 720 height
        target_h = 720
        target_w = 406
        im = im.resize((1280, 720), Image.Resampling.NEAREST)
        left = (1280 - target_w) // 2
        crop = im.crop((left, 0, left + target_w, target_h))
        vert_frames.append(crop.resize((406, 720), Image.Resampling.NEAREST))
        durs.append(int(sec * 1000))
    if vert_frames:
        outv = TRAILER_DIR / "trailer_vertical_15s.gif"
        vert_frames[0].save(
            outv,
            save_all=True,
            append_images=vert_frames[1:],
            duration=durs,
            loop=0,
            optimize=True,
        )
        print("wrote", outv.relative_to(ROOT))

    (TRAILER_DIR / "README.md").write_text(
        "# Trailer 产出\n\n"
        "- `trailer_15s.gif`：横版预告（商店/即刻可用）\n"
        "- `trailer_vertical_15s.gif`：竖版（抖音/B站短视频）\n"
        "- `trailer_15s.mp4`：若本机有 ffmpeg 则生成\n\n"
        "真机帧来自 `steam/artwork/capture/`（Godot `--capture`）。\n"
        "重跑：\n"
        "```bash\n"
        "/path/to/Godot --path game --resolution 1280x720 -- --capture\n"
        ".venv/bin/python tools/build_trailer.py\n"
        "```\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

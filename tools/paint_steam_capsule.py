#!/usr/bin/env python3
"""Compose Steam store capsules / headers from game pixel art."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export"
STEAM = ROOT / "steam" / "artwork"
OFFICE = (0x2B, 0x3A, 0x4A, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
OUTLINE = (0x14, 0x18, 0x1C, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)


def nearest(img: Image.Image, size: tuple[int, int]) -> Image.Image:
    return img.resize(size, Image.Resampling.NEAREST)


def load(rel: str) -> Image.Image:
    return Image.open(EXPORT / rel).convert("RGBA")


def draw_title(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], text: str, fill=PAPER) -> None:
    # bitmap-ish block title without relying on CJK fonts
    x0, y0, x1, y1 = box
    draw.rectangle([x0, y0, x1, y1], fill=OFFICE, outline=OUTLINE)
    # orange accent bar
    draw.rectangle([x0 + 4, y0 + 4, x1 - 4, y0 + 14], fill=ORANGE)
    # English title as simple pixel font via default if available
    try:
        font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 22)
        font_sm = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 14)
    except OSError:
        font = ImageFont.load_default()
        font_sm = font
    draw.text((x0 + 12, y0 + 22), text, fill=fill, font=font)
    draw.text((x0 + 12, y0 + 50), "Before the Invoice", fill=(0xD8, 0xD0, 0xC0, 255), font=font_sm)


def compose_capsule(w: int, h: int, night: bool = False, city: bool = False) -> Image.Image:
    canvas = Image.new("RGBA", (w, h), OFFICE)
    if city:
        office_path = "scene/sc_city_night.png"
    elif night:
        office_path = "scene/sc_office_night.png"
    else:
        office_path = "scene/sc_office.png"
    bg = nearest(load(office_path), (w, h))
    canvas.alpha_composite(bg)
    # dim
    dim = Image.new("RGBA", (w, h), (20, 28, 36, 90 if not city else 70))
    canvas.alpha_composite(dim)

    # character lineup
    chars = [
        "chars/ch_sales_f0.png",
        "chars/ch_dev_f0.png",
        "chars/ch_qa_f0.png",
        "chars/ch_pm_f0.png",
    ]
    scale = max(3, h // 48)
    x = 16
    y = h - 16 - 24 * scale
    for rel in chars:
        ch = nearest(load(rel), (16 * scale, 24 * scale))
        canvas.alpha_composite(ch, (x, y))
        x += 16 * scale + 8

    # client faces right
    clients = ["clients/cl_startup.png", "clients/cl_traditional.png", "clients/cl_gov.png"]
    cx = w - 16 - 32 * 2
    cy = 16
    for rel in clients:
        face = nearest(load(rel), (48, 48))
        canvas.alpha_composite(face, (cx, cy))
        cx += 52
        if cx > w - 60:
            cx = w - 16 - 32 * 2
            cy += 52

    draw = ImageDraw.Draw(canvas)
    draw_title(draw, (12, 12, min(280, w // 2), 78), "Studio Cashflow")
    # cash icon
    icon = nearest(load("ui/icon_cash.png"), (36, 36))
    canvas.alpha_composite(icon, (w - 52, h - 52))
    return canvas


def compose_screenshot(kind: str) -> Image.Image:
    """Mock store screenshots at 1280x720."""
    w, h = 1280, 720
    canvas = Image.new("RGBA", (w, h), OFFICE)
    if kind == "office":
        canvas.alpha_composite(nearest(load("scene/sc_office.png"), (w, h)))
    elif kind == "night":
        canvas.alpha_composite(nearest(load("scene/sc_office_night.png"), (w, h)))
    elif kind == "city":
        canvas.alpha_composite(nearest(load("scene/sc_city_night.png"), (w, h)))
        dim = Image.new("RGBA", (w, h), (12, 16, 28, 60))
        canvas.alpha_composite(dim)
        draw = ImageDraw.Draw(canvas)
        try:
            font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 32)
            font_sm = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 18)
        except OSError:
            font = ImageFont.load_default()
            font_sm = font
        draw.rectangle([40, 40, 520, 120], fill=OFFICE, outline=OUTLINE)
        draw.rectangle([44, 44, 516, 56], fill=ORANGE)
        draw.text((56, 62), "Studio Cashflow", fill=PAPER, font=font)
        draw.text((56, 96), "Before the Invoice", fill=(0xD8, 0xD0, 0xC0, 255), font=font_sm)
    else:
        canvas.alpha_composite(nearest(load("scene/sc_office.png"), (w, h)))
        dim = Image.new("RGBA", (w, h), (12, 16, 20, 140))
        canvas.alpha_composite(dim)
        card = nearest(load("ui/card_bg.png"), (480, 256))
        canvas.alpha_composite(card, (80, 200))
        ev = nearest(load("events/ev_friday.png"), (384, 288))
        canvas.alpha_composite(ev, (700, 180))
        draw = ImageDraw.Draw(canvas)
        try:
            font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 28)
        except OSError:
            font = ImageFont.load_default()
        draw.rectangle([80, 120, 600, 170], fill=OFFICE, outline=OUTLINE)
        draw.text((100, 130), "Leads / Events / Cashflow", fill=PAPER, font=font)
    return canvas


def main() -> None:
    STEAM.mkdir(parents=True, exist_ok=True)
    assets = {
        "capsule_460x215.png": compose_capsule(460, 215, city=True),
        "capsule_main_616x353.png": compose_capsule(616, 353, city=True),
        "header_460x215.png": compose_capsule(460, 215, city=True),
        "library_hero_3840x1240.png": compose_capsule(960, 310, city=True).resize(
            (3840, 1240), Image.Resampling.NEAREST
        ),
        "capsule_night_460x215.png": compose_capsule(460, 215, night=True),
        "capsule_city_460x215.png": compose_capsule(460, 215, city=True),
        "screenshot_01_office.png": compose_screenshot("office"),
        "screenshot_02_night.png": compose_screenshot("night"),
        "screenshot_03_ui.png": compose_screenshot("ui"),
        "screenshot_04_city.png": compose_screenshot("city"),
    }
    for name, img in assets.items():
        path = STEAM / name
        img.convert("RGB").save(path, "PNG")
        print("wrote", path.relative_to(ROOT))

    (STEAM / "README.md").write_text(
        "# Steam 视觉物料（自动合成）\n\n"
        "由 `tools/paint_steam_capsule.py` 生成，最近邻放大，保持像素风。\n\n"
        "| 文件 | 用途 |\n|------|------|\n"
        "| capsule_460x215.png | 小胶囊（夜城氛围） |\n"
        "| capsule_main_616x353.png | 主胶囊（夜城氛围） |\n"
        "| header_460x215.png | 页头/库中头图 |\n"
        "| library_hero_*.png | 库英雄图（放大） |\n"
        "| capsule_city_*.png / screenshot_04_city | 夜城氛围备用 |\n"
        "| screenshot_*.png | 商店截图草稿（建议再补真机 F5 截图） |\n\n"
        "上架前用真机 UI 截图替换 screenshot_03。夜城图来自 `sc_city_night.png`（P4，不可玩）。\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

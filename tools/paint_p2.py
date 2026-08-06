#!/usr/bin/env python3
"""P2 art: staff recolors, night office, achievement icons."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT_H = ROOT / "art" / "export" / "chars"
EXPORT_S = ROOT / "art" / "export" / "scene"
EXPORT_A = ROOT / "art" / "export" / "achievements"
GODOT_H = ROOT / "game" / "assets" / "chars"
GODOT_S = ROOT / "game" / "assets" / "scene"
GODOT_A = ROOT / "game" / "assets" / "achievements"

# Import day office painter
import sys

sys.path.insert(0, str(ROOT / "tools"))
from paint_sc_office import (  # type: ignore
    GOLD,
    GREEN,
    OFFICE,
    OFFICE_DK,
    ORANGE,
    OUTLINE,
    PAPER,
    RED,
    SCREEN,
    fill,
    paint_night_office as paint_clean_night_office,
    put,
)


TRANS = (0, 0, 0, 0)


def save(folder: Path, godot: Path, name: str, img: Image.Image) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    godot.mkdir(parents=True, exist_ok=True)
    img.save(folder / name)
    img.save(godot / name)
    print("wrote", folder.relative_to(ROOT) / name)


def recolor(img: Image.Image, mapping: dict[tuple, tuple]) -> Image.Image:
    out = img.copy()
    px = out.load()
    w, h = out.size
    for y in range(h):
        for x in range(w):
            c = px[x, y]
            if c[3] == 0:
                continue
            key = (c[0], c[1], c[2], c[3])
            if key in mapping:
                px[x, y] = mapping[key]
    return out


def paint_variants() -> None:
    """Generate recolored staff variants from base f0 sprites."""
    bases = {
        "ch_dev": EXPORT_H / "ch_dev_f0.png",
        "ch_sales": EXPORT_H / "ch_sales_f0.png",
        "ch_qa": EXPORT_H / "ch_qa_f0.png",
    }
    # shirt / hair swaps within palette
    variants = [
        (
            "ch_dev",
            "alt_orange",
            {
                (0x5A, 0x8A, 0x6A, 255): ORANGE,
                (0x3A, 0x6A, 0x4A, 255): (0xC0, 0x60, 0x18, 255),
                (0x3F, 0xA6, 0x6B, 255): GOLD,
            },
        ),
        (
            "ch_dev",
            "alt_purple",
            {
                (0x5A, 0x8A, 0x6A, 255): (0x8A, 0x6A, 0xA0, 255),
                (0x3A, 0x6A, 0x4A, 255): (0x6A, 0x4A, 0x80, 255),
                (0x3F, 0xA6, 0x6B, 255): (0x7E, 0xC8, 0xE8, 255),
            },
        ),
        (
            "ch_sales",
            "alt_teal",
            {
                (0x4A, 0x7A, 0xB0, 255): (0x3A, 0x8A, 0x9A, 255),
                (0x3A, 0x5A, 0x88, 255): (0x2A, 0x6A, 0x7A, 255),
                (0xE8, 0x7B, 0x2C, 255): GREEN,
            },
        ),
        (
            "ch_qa",
            "alt_pink",
            {
                (0x8A, 0x6A, 0xA0, 255): (0xC0, 0x70, 0x90, 255),
                (0x6A, 0x4A, 0x80, 255): (0x90, 0x40, 0x60, 255),
                (0xE0, 0xC0, 0x40, 255): ORANGE,
            },
        ),
    ]
    for base_name, suffix, mapping in variants:
        src = Image.open(bases[base_name]).convert("RGBA")
        out = recolor(src, mapping)
        save(EXPORT_H, GODOT_H, f"{base_name}_{suffix}.png", out)


def paint_night_office() -> None:
    """Clean night stage — shares layout with day (no grid / baked clutter)."""
    img = paint_clean_night_office()
    save(EXPORT_S, GODOT_S, "sc_office_night.png", img)
    img.resize((1280, 720), Image.Resampling.NEAREST).save(EXPORT_S / "sc_office_night_x4.png")
    print("wrote art/export/scene/sc_office_night_x4.png")


def paint_achievement(kind: str) -> Image.Image:
    img = Image.new("RGBA", (24, 24), TRANS)
    fill(img, 0, 0, 23, 23, OUTLINE)
    fill(img, 1, 1, 22, 22, OFFICE)
    fill(img, 2, 2, 21, 21, PAPER)
    # badge circle
    fill(img, 6, 4, 17, 15, OUTLINE)
    fill(img, 7, 5, 16, 14, GOLD)
    fill(img, 9, 7, 14, 12, GOLD)

    icons = {
        "first_deal": ORANGE,
        "survive4": GREEN,
        "first_pay": (0x3F, 0xA6, 0x6B, 255),
        "no_friday": RED,
        "hire6": (0x4A, 0x7A, 0xB0, 255),
        "big_screen": SCREEN,
        "ai_glitch": (0x7E, 0xC8, 0xE8, 255),
        "no_bankrupt": GOLD,
    }
    accent = icons.get(kind, ORANGE)
    fill(img, 10, 8, 13, 11, accent)
    # ribbon
    fill(img, 8, 16, 11, 21, RED)
    fill(img, 12, 16, 15, 21, GREEN)
    put(img, 10, 9, OUTLINE)
    return img


def main() -> None:
    paint_variants()
    paint_night_office()
    for key in (
        "first_deal",
        "survive4",
        "first_pay",
        "no_friday",
        "hire6",
        "big_screen",
        "ai_glitch",
        "no_bankrupt",
    ):
        save(EXPORT_A, GODOT_A, f"ach_{key}.png", paint_achievement(key))

    # preview
    preview = Image.new("RGBA", (640, 420), OFFICE)
    # variants
    x = 8
    for name in (
        "ch_dev_alt_orange",
        "ch_dev_alt_purple",
        "ch_sales_alt_teal",
        "ch_qa_alt_pink",
    ):
        p = EXPORT_H / f"{name}.png"
        if p.exists():
            im = Image.open(p).resize((64, 96), Image.Resampling.NEAREST)
            preview.paste(im, (x, 8), im)
            x += 72
    night = Image.open(EXPORT_S / "sc_office_night.png").resize((320, 180), Image.Resampling.NEAREST)
    preview.paste(night, (8, 120))
    x = 340
    for key in (
        "first_deal",
        "survive4",
        "first_pay",
        "no_friday",
        "hire6",
        "big_screen",
        "ai_glitch",
        "no_bankrupt",
    ):
        im = Image.open(EXPORT_A / f"ach_{key}.png").resize((48, 48), Image.Resampling.NEAREST)
        preview.paste(im, (x, 120 + ((x - 340) // 56) * 56), im)
        # layout 2 cols
    # redo achievements grid cleanly
    preview2 = Image.new("RGBA", (640, 420), OFFICE)
    preview2.paste(preview.crop((0, 0, 320, 120)), (0, 0))
    preview2.paste(night, (8, 120))
    ax, ay = 340, 120
    for i, key in enumerate(
        (
            "first_deal",
            "survive4",
            "first_pay",
            "no_friday",
            "hire6",
            "big_screen",
            "ai_glitch",
            "no_bankrupt",
        )
    ):
        im = Image.open(EXPORT_A / f"ach_{key}.png").resize((48, 48), Image.Resampling.NEAREST)
        preview2.paste(im, (ax + (i % 4) * 56, ay + (i // 4) * 56), im)
    # variants row again
    x = 8
    for name in (
        "ch_dev_alt_orange",
        "ch_dev_alt_purple",
        "ch_sales_alt_teal",
        "ch_qa_alt_pink",
    ):
        im = Image.open(EXPORT_H / f"{name}.png").resize((64, 96), Image.Resampling.NEAREST)
        preview2.paste(im, (x, 8), im)
        x += 72
    out = ROOT / "art" / "export" / "p2_preview_x4.png"
    preview2.save(out)
    print("wrote", out.relative_to(ROOT))

    (ROOT / "art" / "src" / "p2_NOTES.md").write_text(
        "# P2 美术交付\n\n"
        "- 员工变体：ch_dev_alt_orange/purple, ch_sales_alt_teal, ch_qa_alt_pink\n"
        "- 夜景办公室：sc_office_night.png（与日景同构图的干净大色面；无网格/贴纸彩蛋堆叠）\n"
        "- 成就图标 8 枚：ach_*.png（对齐 SHIP_CHECKLIST）\n"
        "- 脚本：tools/paint_p2.py\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

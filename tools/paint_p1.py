#!/usr/bin/env python3
"""P1 art: extra clients, PM/design chars, event busts, facility props."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT_C = ROOT / "art" / "export" / "clients"
EXPORT_H = ROOT / "art" / "export" / "chars"
EXPORT_E = ROOT / "art" / "export" / "events"
EXPORT_P = ROOT / "art" / "export" / "props"
GODOT_C = ROOT / "game" / "assets" / "clients"
GODOT_H = ROOT / "game" / "assets" / "chars"
GODOT_E = ROOT / "game" / "assets" / "events"
GODOT_P = ROOT / "game" / "assets" / "props"

OUTLINE = (0x14, 0x18, 0x1C, 255)
SKIN = (0xE8, 0xC4, 0xA0, 255)
SKIN_SH = (0xD0, 0xA8, 0x88, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
PAPER_DK = (0xD8, 0xD0, 0xC0, 255)
OFFICE = (0x2B, 0x3A, 0x4A, 255)
OFFICE_DK = (0x1E, 0x29, 0x34, 255)
OFFICE_LT = (0x3D, 0x50, 0x64, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
RED = (0xD9, 0x4A, 0x4A, 255)
GOLD = (0xE0, 0xC0, 0x40, 255)
HAIR_DK = (0x3A, 0x2A, 0x22, 255)
HAIR_BR = (0x6B, 0x42, 0x2E, 255)
SCREEN = (0x7E, 0xC8, 0xE8, 255)
TRANS = (0, 0, 0, 0)


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def save(folder: Path, godot: Path, name: str, img: Image.Image) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    godot.mkdir(parents=True, exist_ok=True)
    img.save(folder / name)
    img.save(godot / name)
    print("wrote", folder.relative_to(ROOT) / name)


# ---- clients 32x32 ----

def _client_frame(img: Image.Image) -> None:
    fill(img, 0, 0, 31, 31, OUTLINE)
    fill(img, 1, 1, 30, 30, PAPER)
    fill(img, 2, 2, 29, 3, PAPER_DK)


def _face(img: Image.Image, hair, hair_hi) -> None:
    fill(img, 9, 5, 22, 18, OUTLINE)
    fill(img, 10, 6, 21, 17, SKIN)
    fill(img, 10, 15, 21, 17, SKIN_SH)
    fill(img, 10, 5, 21, 9, hair)
    put(img, 12, 6, hair_hi)
    put(img, 12, 11, OUTLINE)
    put(img, 19, 11, OUTLINE)
    put(img, 12, 12, PAPER)
    put(img, 19, 12, PAPER)
    put(img, 15, 13, SKIN_SH)
    fill(img, 14, 15, 17, 15, OUTLINE)


def paint_bigtech() -> Image.Image:
    img = Image.new("RGBA", (32, 32), TRANS)
    _client_frame(img)
    _face(img, HAIR_DK, (0x5A, 0x3A, 0x30, 255))
    # polo + badge lanyard
    fill(img, 5, 19, 26, 30, OUTLINE)
    fill(img, 6, 20, 25, 29, OFFICE_LT)
    fill(img, 6, 26, 25, 29, OFFICE)
    fill(img, 13, 20, 18, 24, PAPER)
    # lanyard
    fill(img, 15, 18, 16, 26, ORANGE)
    fill(img, 14, 26, 17, 29, OUTLINE)
    fill(img, 15, 27, 16, 28, GOLD)
    # earpiece
    put(img, 8, 11, OFFICE_DK)
    put(img, 7, 12, OFFICE_DK)
    return img


def paint_buddy() -> Image.Image:
    img = Image.new("RGBA", (32, 32), TRANS)
    _client_frame(img)
    _face(img, HAIR_BR, (0x8A, 0x5A, 0x3A, 255))
    # casual tee + smile-ish
    fill(img, 5, 19, 26, 30, OUTLINE)
    fill(img, 6, 20, 25, 29, GREEN)
    fill(img, 6, 26, 25, 29, (0x2E, 0x7A, 0x4E, 255))
    put(img, 14, 15, OUTLINE)
    put(img, 15, 16, OUTLINE)
    put(img, 16, 16, OUTLINE)
    put(img, 17, 15, OUTLINE)
    # friendship pin
    fill(img, 20, 22, 24, 26, OUTLINE)
    fill(img, 21, 23, 23, 25, ORANGE)
    return img


# ---- chars 16x24 ----

def paint_role(role: str, frame: int) -> Image.Image:
    img = Image.new("RGBA", (16, 24), TRANS)
    bob = 1 if frame == 1 else 0
    if role == "pm":
        hair, hair_hi = (0x4A, 0x3A, 0x5A, 255), (0x6A, 0x5A, 0x7A, 255)
        shirt, shirt_dk = (0xE8, 0x7B, 0x2C, 255), (0xC0, 0x60, 0x18, 255)
        pants = OFFICE
        accent = GOLD
    else:  # design
        hair, hair_hi = (0x2A, 0x4A, 0x6A, 255), (0x4A, 0x6A, 0x8A, 255)
        shirt, shirt_dk = PAPER, PAPER_DK
        pants = (0x8A, 0x6A, 0xA0, 255)
        accent = (0x7E, 0xC8, 0xE8, 255)

    fill(img, 4, 1 + bob, 11, 8 + bob, OUTLINE)
    fill(img, 5, 2 + bob, 10, 7 + bob, SKIN)
    fill(img, 5, 1 + bob, 10, 3 + bob, hair)
    put(img, 6, 2 + bob, hair_hi)
    if role == "design":
        fill(img, 3, 2 + bob, 4, 7 + bob, hair)  # undercut side
    put(img, 6, 4 + bob, OUTLINE)
    put(img, 9, 4 + bob, OUTLINE)
    put(img, 6, 5 + bob, PAPER)
    put(img, 9, 5 + bob, PAPER)
    put(img, 8, 6 + bob, OUTLINE)

    fill(img, 3, 9 + bob, 12, 16 + bob, OUTLINE)
    fill(img, 4, 10 + bob, 11, 15 + bob, shirt)
    fill(img, 4, 14 + bob, 11, 15 + bob, shirt_dk)
    if role == "pm":
        # sticky note stack
        fill(img, 9, 11 + bob, 11, 13 + bob, accent)
        put(img, 10, 12 + bob, OUTLINE)
    else:
        # stylus / palette square
        fill(img, 5, 11 + bob, 7, 13 + bob, accent)
        put(img, 9, 11 + bob, RED)
        put(img, 10, 12 + bob, GREEN)
        put(img, 11, 11 + bob, GOLD)

    arm = frame
    fill(img, 1, 10 + bob + arm, 3, 15 + bob + arm, OUTLINE)
    fill(img, 2, 11 + bob + arm, 3, 14 + bob + arm, SKIN)
    fill(img, 12, 10 + bob, 14, 15 + bob, OUTLINE)
    fill(img, 12, 11 + bob, 13, 14 + bob, SKIN)

    fill(img, 4, 17, 7, 22, OUTLINE)
    fill(img, 5, 18, 6, 21, pants)
    ry = 17 + frame
    fill(img, 9, ry, 12, min(22 + frame, 23), OUTLINE)
    fill(img, 10, ry + 1, 11, min(21 + frame, 22), pants)
    fill(img, 4, 22, 7, 23, OFFICE_DK)
    fill(img, 9, min(22 + frame, 23), 12, min(22 + frame, 23), OFFICE_DK)
    return img


def save_char(name: str, role: str) -> None:
    f0 = paint_role(role, 0)
    f1 = paint_role(role, 1)
    sheet = Image.new("RGBA", (32, 24), TRANS)
    sheet.paste(f0, (0, 0), f0)
    sheet.paste(f1, (16, 0), f1)
    for img, suf in ((f0, "f0"), (f1, "f1"), (sheet, "sheet")):
        save(EXPORT_H, GODOT_H, f"{name}_{suf}.png", img)


# ---- event busts 64x48 ----

def paint_event(kind: str) -> Image.Image:
    img = Image.new("RGBA", (64, 48), TRANS)
    fill(img, 0, 0, 63, 47, OUTLINE)
    fill(img, 1, 1, 62, 46, PAPER)
    fill(img, 2, 2, 61, 10, OFFICE)
    # title color bar
    colors = {
        "change": ORANGE,
        "friday": RED,
        "payment": GOLD,
        "ai": (0x7E, 0xC8, 0xE8, 255),
    }
    fill(img, 3, 3, 60, 8, colors.get(kind, ORANGE))

    # shared bust
    fill(img, 22, 14, 41, 28, OUTLINE)
    fill(img, 23, 15, 40, 27, SKIN)
    fill(img, 23, 15, 40, 18, HAIR_DK)
    put(img, 27, 20, OUTLINE)
    put(img, 34, 20, OUTLINE)
    fill(img, 18, 29, 45, 45, OUTLINE)
    fill(img, 19, 30, 44, 44, OFFICE_LT)

    if kind == "change":
        # tiny button icon floating
        fill(img, 48, 18, 58, 28, OUTLINE)
        fill(img, 49, 19, 57, 27, GREEN)
        fill(img, 51, 22, 55, 24, PAPER)
        put(img, 30, 24, OUTLINE)
        put(img, 31, 25, OUTLINE)
        put(img, 32, 24, OUTLINE)  # frown
    elif kind == "friday":
        # calendar Fri
        fill(img, 6, 16, 18, 32, OUTLINE)
        fill(img, 7, 17, 17, 19, RED)
        fill(img, 7, 20, 17, 31, PAPER)
        fill(img, 9, 22, 15, 28, OUTLINE)
        fill(img, 10, 23, 14, 27, RED)
        # sweat drop
        put(img, 40, 18, SCREEN)
        put(img, 41, 19, SCREEN)
    elif kind == "payment":
        # invoice + coins
        fill(img, 6, 16, 18, 34, OUTLINE)
        fill(img, 7, 17, 17, 33, PAPER)
        fill(img, 8, 19, 16, 20, PAPER_DK)
        fill(img, 8, 23, 14, 24, OFFICE_LT)
        fill(img, 48, 28, 58, 38, OUTLINE)
        fill(img, 49, 29, 57, 37, GREEN)
        fill(img, 51, 31, 55, 35, GOLD)
    else:  # ai
        # robot face overlay
        fill(img, 46, 14, 60, 30, OUTLINE)
        fill(img, 47, 15, 59, 29, OFFICE_DK)
        fill(img, 49, 18, 51, 20, SCREEN)
        fill(img, 55, 18, 57, 20, SCREEN)
        fill(img, 50, 24, 56, 26, GREEN)
        # glitch bars on human
        fill(img, 24, 22, 28, 23, SCREEN)
        fill(img, 33, 24, 38, 25, ORANGE)
    return img


# ---- props ----

def paint_coffee() -> Image.Image:
    img = Image.new("RGBA", (24, 32), TRANS)
    fill(img, 4, 4, 19, 28, OUTLINE)
    fill(img, 5, 5, 18, 27, OFFICE_LT)
    fill(img, 6, 6, 17, 10, OFFICE)
    fill(img, 7, 12, 16, 18, ORANGE)
    fill(img, 8, 20, 15, 26, OFFICE_DK)
    fill(img, 10, 22, 13, 24, PAPER)
    return img


def paint_dual_monitor() -> Image.Image:
    img = Image.new("RGBA", (40, 24), TRANS)
    for x in (2, 20):
        fill(img, x, 2, x + 15, 18, OUTLINE)
        fill(img, x + 1, 3, x + 14, 15, SCREEN)
        fill(img, x + 2, 5, x + 13, 6, PAPER)
        fill(img, x + 2, 8, x + 10, 9, OFFICE_DK)
        fill(img, x + 6, 16, x + 9, 20, OUTLINE)
    fill(img, 8, 20, 30, 22, OFFICE_DK)
    return img


def paint_fish_tank() -> Image.Image:
    img = Image.new("RGBA", (32, 24), TRANS)
    fill(img, 2, 4, 29, 22, OUTLINE)
    fill(img, 3, 5, 28, 21, SCREEN)
    fill(img, 3, 16, 28, 21, (0x5A, 0x8A, 0x6A, 255))
    # fish
    fill(img, 10, 10, 16, 13, ORANGE)
    put(img, 15, 11, OUTLINE)
    put(img, 8, 11, ORANGE)
    fill(img, 20, 8, 24, 11, GOLD)
    put(img, 23, 9, OUTLINE)
    # bubbles
    put(img, 18, 7, PAPER)
    put(img, 12, 6, PAPER)
    return img


def main() -> None:
    save(EXPORT_C, GODOT_C, "cl_bigtech.png", paint_bigtech())
    save(EXPORT_C, GODOT_C, "cl_buddy.png", paint_buddy())
    save_char("ch_pm", "pm")
    save_char("ch_design", "design")

    for key, fn in (
        ("ev_change", "change"),
        ("ev_friday", "friday"),
        ("ev_payment", "payment"),
        ("ev_ai", "ai"),
    ):
        save(EXPORT_E, GODOT_E, f"{key}.png", paint_event(fn))

    save(EXPORT_P, GODOT_P, "prop_coffee.png", paint_coffee())
    save(EXPORT_P, GODOT_P, "prop_dual_monitor.png", paint_dual_monitor())
    save(EXPORT_P, GODOT_P, "prop_fish_tank.png", paint_fish_tank())

    # preview
    preview = Image.new("RGBA", (520, 280), OFFICE)
    x = 8
    for name in ("cl_bigtech", "cl_buddy"):
        im = Image.open(EXPORT_C / f"{name}.png").resize((96, 96), Image.Resampling.NEAREST)
        preview.paste(im, (x, 8), im)
        x += 104
    x = 8
    for name in ("ch_pm_f0", "ch_design_f0"):
        im = Image.open(EXPORT_H / f"{name}.png").resize((64, 96), Image.Resampling.NEAREST)
        preview.paste(im, (x + 220, 8), im)
        x += 72
    x = 8
    for name in ("ev_change", "ev_friday", "ev_payment", "ev_ai"):
        im = Image.open(EXPORT_E / f"{name}.png").resize((128, 96), Image.Resampling.NEAREST)
        preview.paste(im, (x, 120), im)
        x += 128
    x = 8
    for name in ("prop_coffee", "prop_dual_monitor", "prop_fish_tank"):
        im = Image.open(EXPORT_P / f"{name}.png").resize((64, 64), Image.Resampling.NEAREST)
        preview.paste(im, (x + 400, 8 if "coffee" in name else (40 if "monitor" in name else 80)), im)
        x += 8
    # simpler props row
    preview2 = Image.new("RGBA", (520, 360), OFFICE)
    preview2.paste(preview.crop((0, 0, 520, 280)), (0, 0))
    px = 8
    for name in ("prop_coffee", "prop_dual_monitor", "prop_fish_tank"):
        im = Image.open(EXPORT_P / f"{name}.png")
        scale = 3
        im = im.resize((im.width * scale, im.height * scale), Image.Resampling.NEAREST)
        preview2.paste(im, (px, 280), im)
        px += im.width + 12
    out = ROOT / "art" / "export" / "p1_preview_x4.png"
    preview2.save(out)
    print("wrote", out.relative_to(ROOT))

    (ROOT / "art" / "src" / "p1_NOTES.md").write_text(
        "# P1 美术交付\n\n"
        "- clients: cl_bigtech, cl_buddy\n"
        "- chars: ch_pm, ch_design（各 2 帧）\n"
        "- events: ev_change / ev_friday / ev_payment / ev_ai\n"
        "- props: coffee / dual_monitor / fish_tank\n"
        "- 脚本: tools/paint_p1.py\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

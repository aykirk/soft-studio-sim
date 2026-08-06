#!/usr/bin/env python3
"""Paint P2 desk tiles + character back frames, and P3 UI icons/chip.

Outputs sync to art/export and game/assets.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT_C = ROOT / "art" / "export" / "chars"
EXPORT_P = ROOT / "art" / "export" / "props"
EXPORT_U = ROOT / "art" / "export" / "ui"
GODOT_C = ROOT / "game" / "assets" / "chars"
GODOT_P = ROOT / "game" / "assets" / "props"
GODOT_U = ROOT / "game" / "assets" / "ui"

OUTLINE = (0x14, 0x18, 0x1C, 255)
SKIN = (0xE8, 0xC4, 0xA0, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
OFFICE = (0x2B, 0x3A, 0x4A, 255)
OFFICE_DK = (0x1E, 0x29, 0x34, 255)
OFFICE_LT = (0x3D, 0x50, 0x64, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
ORANGE_DK = (0xC0, 0x60, 0x18, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
GREEN_DK = (0x2E, 0x7A, 0x4E, 255)
RED = (0xD9, 0x4A, 0x4A, 255)
GOLD = (0xE0, 0xC0, 0x40, 255)
GOLD_DK = (0xB0, 0x90, 0x20, 255)
DESK = (0x8B, 0x6B, 0x4A, 255)
DESK_LT = (0xA4, 0x84, 0x5E, 255)
DESK_DK = (0x6E, 0x52, 0x38, 255)
CHAIR = (0x2A, 0x2E, 0x34, 255)
CHAIR_LT = (0x3A, 0x40, 0x48, 255)
SCREEN = (0x7E, 0xC8, 0xE8, 255)
WHITE = (0xFF, 0xFF, 0xFF, 255)
TRANS = (0, 0, 0, 0)

ROLES = {
    "sales": {
        "hair": (0x6B, 0x42, 0x2E, 255),
        "shirt": (0x4A, 0x7A, 0xB0, 255),
        "pants": (0x2B, 0x3A, 0x4A, 255),
    },
    "dev": {
        "hair": (0x3A, 0x2A, 0x22, 255),
        "shirt": (0x5A, 0x8A, 0x6A, 255),
        "pants": (0x3D, 0x50, 0x64, 255),
    },
    "qa": {
        "hair": (0x8A, 0x5A, 0x3A, 255),
        "shirt": (0x8A, 0x6A, 0xA0, 255),
        "pants": (0x2B, 0x3A, 0x4A, 255),
    },
    "pm": {
        "hair": (0x4A, 0x3A, 0x2E, 255),
        "shirt": (0xC0, 0x70, 0x50, 255),
        "pants": (0x2B, 0x3A, 0x4A, 255),
    },
    "design": {
        "hair": (0xA0, 0x50, 0x70, 255),
        "shirt": (0xE0, 0x90, 0xA8, 255),
        "pants": (0x3D, 0x50, 0x64, 255),
    },
}


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height and (len(c) < 4 or c[3] > 0):
        img.putpixel((x, y), c)


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def save(folder_export: Path, folder_godot: Path, name: str, img: Image.Image) -> None:
    folder_export.mkdir(parents=True, exist_ok=True)
    folder_godot.mkdir(parents=True, exist_ok=True)
    img.save(folder_export / name)
    img.save(folder_godot / name)
    print("wrote", name)


# --- P2 desk tiles -------------------------------------------------------------

def paint_desk_tile(busy: bool = False) -> Image.Image:
    """48×36 iso desk + chair silhouette for under-character stack."""
    img = Image.new("RGBA", (48, 36), TRANS)
    # Shadow
    fill(img, 8, 28, 40, 33, (0x3A, 0x30, 0x28, 180))
    # Desk top diamond-ish slab
    fill(img, 6, 10, 41, 18, OUTLINE)
    fill(img, 7, 11, 40, 17, DESK_LT)
    fill(img, 8, 12, 39, 13, PAPER)
    # Front apron
    fill(img, 6, 18, 41, 24, OUTLINE)
    fill(img, 7, 19, 40, 23, DESK)
    fill(img, 8, 20, 22, 22, DESK_DK)
    # Legs
    fill(img, 8, 24, 10, 30, DESK_DK)
    fill(img, 37, 24, 39, 30, DESK_DK)
    # Chair behind / south of desk
    fill(img, 16, 22, 31, 34, OUTLINE)
    fill(img, 17, 23, 30, 33, CHAIR)
    fill(img, 18, 24, 29, 27, CHAIR_LT)
    fill(img, 19, 20, 28, 22, CHAIR)  # backrest tip
    if busy:
        # Small monitor on far edge
        fill(img, 18, 2, 29, 11, OUTLINE)
        fill(img, 19, 3, 28, 10, OFFICE_DK)
        fill(img, 20, 4, 27, 9, SCREEN)
        fill(img, 22, 11, 25, 13, OUTLINE)
    return img


def paint_whiteboard() -> Image.Image:
    img = Image.new("RGBA", (64, 40), TRANS)
    fill(img, 0, 0, 63, 39, OUTLINE)
    fill(img, 1, 1, 62, 38, PAPER)
    fill(img, 3, 3, 60, 5, OFFICE_LT)
    # Fake diagram lines
    fill(img, 8, 10, 28, 11, ORANGE)
    fill(img, 8, 14, 40, 15, OFFICE)
    fill(img, 8, 18, 22, 19, GREEN)
    fill(img, 32, 12, 50, 28, OUTLINE)
    fill(img, 33, 13, 49, 27, (0xE8, 0xF0, 0xF4, 255))
    put(img, 40, 18, ORANGE)
    put(img, 44, 22, GREEN)
    return img


# --- P2 character backs --------------------------------------------------------

def paint_char_back(pal: dict, frame: int, bald: bool = False) -> Image.Image:
    """16×24 rear view — hair fills face; typing bob on frame 1."""
    img = Image.new("RGBA", (16, 24), TRANS)
    bob = 1 if frame == 1 else 0
    # Head outline + hair mass (no face)
    fill(img, 4, 1 + bob, 11, 8 + bob, OUTLINE)
    if bald:
        fill(img, 5, 2 + bob, 10, 7 + bob, SKIN)
        fill(img, 5, 1 + bob, 10, 2 + bob, pal["hair"])  # fringe ring
    else:
        fill(img, 5, 1 + bob, 10, 7 + bob, pal["hair"])
        fill(img, 6, 2 + bob, 9, 4 + bob, (min(255, pal["hair"][0] + 20), min(255, pal["hair"][1] + 15), min(255, pal["hair"][2] + 10), 255))
    # Ears
    put(img, 3, 4 + bob, SKIN)
    put(img, 12, 4 + bob, SKIN)
    # Torso back
    fill(img, 3, 9 + bob, 12, 16 + bob, OUTLINE)
    fill(img, 4, 10 + bob, 11, 15 + bob, pal["shirt"])
    # Shoulder blades hint
    put(img, 5, 11 + bob, OUTLINE)
    put(img, 10, 11 + bob, OUTLINE)
    # Arms at sides / typing reach
    if frame == 1:
        fill(img, 1, 11, 3, 15, OUTLINE)
        fill(img, 2, 12, 3, 14, SKIN)
        fill(img, 12, 11, 15, 14, OUTLINE)
        fill(img, 12, 12, 14, 13, SKIN)
    else:
        fill(img, 1, 10 + bob, 3, 15 + bob, OUTLINE)
        fill(img, 2, 11 + bob, 3, 14 + bob, SKIN)
        fill(img, 12, 10 + bob, 14, 15 + bob, OUTLINE)
        fill(img, 12, 11 + bob, 13, 14 + bob, SKIN)
    # Legs sitting (shorter)
    fill(img, 4, 16 + bob, 7, 21 + bob, OUTLINE)
    fill(img, 5, 17 + bob, 6, 20 + bob, pal["pants"])
    fill(img, 9, 16 + bob, 12, 21 + bob, OUTLINE)
    fill(img, 10, 17 + bob, 11, 20 + bob, pal["pants"])
    fill(img, 4, 21 + bob, 7, 22 + bob, OFFICE_DK)
    fill(img, 9, 21 + bob, 12, 22 + bob, OFFICE_DK)
    return img


def paint_all_backs() -> None:
    for role, pal in ROLES.items():
        for fr in (0, 1):
            img = paint_char_back(pal, fr, bald=False)
            save(EXPORT_C, GODOT_C, f"ch_{role}_back_f{fr}.png", img)
            bald = paint_char_back(pal, fr, bald=True)
            save(EXPORT_C, GODOT_C, f"ch_{role}_bald_back_f{fr}.png", bald)
    # AI / purple alt uses design/dev hair-ish — map to purple shirt
    ai_pal = {"hair": (0x3A, 0x2A, 0x22, 255), "shirt": (0x7A, 0x55, 0xB0, 255), "pants": (0x3D, 0x50, 0x64, 255)}
    for fr in (0, 1):
        save(EXPORT_C, GODOT_C, f"ch_dev_alt_purple_back_f{fr}.png", paint_char_back(ai_pal, fr))


# --- P3 UI icons ---------------------------------------------------------------

def paint_icon16(kind: str) -> Image.Image:
    img = Image.new("RGBA", (16, 16), TRANS)
    if kind == "week":
        fill(img, 2, 2, 13, 13, OUTLINE)
        fill(img, 3, 3, 12, 12, PAPER)
        fill(img, 3, 3, 12, 5, ORANGE)
        fill(img, 5, 1, 6, 3, OUTLINE)
        fill(img, 9, 1, 10, 3, OUTLINE)
        fill(img, 5, 7, 7, 9, OFFICE)
        fill(img, 9, 7, 11, 9, OFFICE_LT)
    elif kind == "cert":
        fill(img, 3, 1, 12, 14, OUTLINE)
        fill(img, 4, 2, 11, 13, PAPER)
        fill(img, 5, 4, 10, 5, OFFICE)
        fill(img, 5, 7, 10, 8, OFFICE_LT)
        fill(img, 6, 10, 9, 11, GOLD)
    elif kind == "lives":
        # Heart
        fill(img, 3, 4, 6, 6, OUTLINE)
        fill(img, 9, 4, 12, 6, OUTLINE)
        fill(img, 2, 6, 13, 10, OUTLINE)
        fill(img, 4, 5, 5, 6, RED)
        fill(img, 10, 5, 11, 6, RED)
        fill(img, 3, 7, 12, 9, RED)
        fill(img, 5, 10, 10, 12, RED)
        fill(img, 7, 12, 8, 13, RED)
    elif kind == "cash":
        fill(img, 2, 2, 13, 13, OUTLINE)
        fill(img, 3, 3, 12, 12, GREEN)
        fill(img, 5, 5, 10, 10, GREEN_DK)
        fill(img, 7, 6, 8, 9, GOLD)
    elif kind == "rep":
        fill(img, 6, 1, 9, 3, OUTLINE)
        fill(img, 3, 4, 12, 8, OUTLINE)
        fill(img, 4, 5, 11, 7, GOLD)
        fill(img, 7, 2, 8, 3, GOLD)
        fill(img, 4, 9, 6, 13, GOLD_DK)
        fill(img, 9, 9, 11, 13, GOLD_DK)
        fill(img, 6, 8, 9, 11, GOLD)
    elif kind == "leads":
        fill(img, 4, 1, 11, 14, OUTLINE)
        fill(img, 5, 2, 10, 13, PAPER)
        fill(img, 6, 4, 9, 5, OFFICE)
        fill(img, 6, 7, 9, 8, OFFICE)
        fill(img, 6, 10, 9, 11, ORANGE)
    elif kind == "projects":
        fill(img, 1, 3, 7, 12, OUTLINE)
        fill(img, 2, 4, 6, 11, SCREEN)
        fill(img, 8, 3, 14, 12, OUTLINE)
        fill(img, 9, 4, 13, 11, ORANGE)
    elif kind == "people":
        fill(img, 2, 2, 6, 6, OUTLINE)
        fill(img, 3, 3, 5, 5, (0xB0, 0xD0, 0xF0, 255))
        fill(img, 9, 2, 13, 6, OUTLINE)
        fill(img, 10, 3, 12, 5, (0xF0, 0xC0, 0x90, 255))
        fill(img, 1, 7, 7, 13, OUTLINE)
        fill(img, 2, 8, 6, 12, (0xB0, 0xD0, 0xF0, 255))
        fill(img, 8, 7, 14, 13, OUTLINE)
        fill(img, 9, 8, 13, 12, (0xF0, 0xC0, 0x90, 255))
    elif kind == "rnd":
        fill(img, 7, 1, 8, 9, OUTLINE)
        fill(img, 7, 2, 8, 8, SCREEN)
        fill(img, 4, 9, 11, 14, OUTLINE)
        fill(img, 5, 10, 10, 13, GREEN)
    elif kind == "log":
        fill(img, 2, 2, 13, 3, PAPER)
        fill(img, 2, 6, 13, 7, PAPER)
        fill(img, 2, 10, 10, 11, PAPER)
        fill(img, 2, 2, 13, 3, OUTLINE)
        fill(img, 3, 3, 12, 3, OFFICE_LT)
    else:
        fill(img, 4, 4, 11, 11, ORANGE)
    return img


def paint_chip_toast() -> Image.Image:
    """32×24 9-slice friendly chip panel with left accent column."""
    img = Image.new("RGBA", (32, 24), TRANS)
    fill(img, 0, 0, 31, 23, OUTLINE)
    fill(img, 1, 1, 30, 22, OFFICE_DK)
    fill(img, 1, 1, 4, 22, ORANGE)
    fill(img, 5, 2, 29, 3, OFFICE_LT)
    fill(img, 5, 20, 29, 21, OFFICE)
    return img


def paint_btn(state: str) -> Image.Image:
    img = Image.new("RGBA", (72, 20), TRANS)
    if state == "normal":
        face, hi, lo = ORANGE, GOLD, ORANGE_DK
    elif state == "hover":
        face, hi, lo = GOLD, WHITE, GOLD_DK
    else:
        face, hi, lo = ORANGE_DK, ORANGE, OFFICE_DK
    fill(img, 0, 0, 71, 19, OUTLINE)
    fill(img, 1, 1, 70, 18, face)
    if state != "pressed":
        fill(img, 2, 2, 69, 4, hi)
        fill(img, 2, 16, 69, 17, lo)
    else:
        fill(img, 2, 2, 69, 18, lo)
        fill(img, 3, 3, 68, 15, face)
    return img


def paint_frame() -> Image.Image:
    img = Image.new("RGBA", (48, 48), TRANS)
    fill(img, 0, 0, 47, 47, OUTLINE)
    fill(img, 1, 1, 46, 46, OFFICE_DK)
    fill(img, 2, 2, 45, 45, (0x1A, 0x22, 0x2A, 230))
    fill(img, 3, 3, 44, 6, ORANGE_DK)
    fill(img, 4, 4, 43, 5, ORANGE)
    return img


def paint_card_bg() -> Image.Image:
    img = Image.new("RGBA", (120, 64), TRANS)
    fill(img, 0, 0, 119, 63, OUTLINE)
    fill(img, 1, 1, 118, 62, OFFICE_DK)
    fill(img, 2, 2, 117, 61, (0x22, 0x2A, 0x34, 240))
    fill(img, 2, 2, 117, 8, ORANGE_DK)
    fill(img, 3, 3, 116, 6, ORANGE)
    fill(img, 4, 12, 36, 36, OUTLINE)
    fill(img, 5, 13, 35, 35, OFFICE_LT)
    return img


def main() -> None:
    # P2
    save(EXPORT_P, GODOT_P, "desk_tile.png", paint_desk_tile(False))
    save(EXPORT_P, GODOT_P, "desk_tile_busy.png", paint_desk_tile(True))
    save(EXPORT_P, GODOT_P, "decor_whiteboard.png", paint_whiteboard())
    paint_all_backs()

    # P3 icons 16px (+ overwrite cash/rep at 16 for metrics)
    for kind in ("week", "cert", "lives", "cash", "rep", "leads", "projects", "people", "rnd", "log"):
        name = f"icon_{kind}.png" if kind in ("week", "cert", "lives", "cash", "rep") else f"icon_tab_{kind}.png"
        if kind in ("cash", "rep"):
            # Keep 12px classic + also write 16px metric variants
            save(EXPORT_U, GODOT_U, f"icon_{kind}_16.png", paint_icon16(kind))
            save(EXPORT_U, GODOT_U, f"icon_{kind}.png", paint_icon16(kind).resize((12, 12), Image.Resampling.NEAREST))
        elif kind in ("week", "cert", "lives"):
            save(EXPORT_U, GODOT_U, name, paint_icon16(kind))
        else:
            save(EXPORT_U, GODOT_U, name, paint_icon16(kind))

    save(EXPORT_U, GODOT_U, "chip_toast.png", paint_chip_toast())
    save(EXPORT_U, GODOT_U, "ui_frame.png", paint_frame())
    save(EXPORT_U, GODOT_U, "card_bg.png", paint_card_bg())
    for st in ("normal", "hover", "pressed"):
        save(EXPORT_U, GODOT_U, f"ui_btn_{st}.png", paint_btn(st))

    note = ROOT / "art" / "src" / "p2p3_NOTES.md"
    note.write_text(
        "# P2 / P3 资产\n\n"
        "## P2\n"
        "- `desk_tile.png` / `desk_tile_busy.png` — 工位叠放桌椅\n"
        "- `ch_*_back_f0/f1` (+ bald) — 赶工背影真帧\n"
        "- `decor_whiteboard.png` — 进度板底板\n\n"
        "## P3\n"
        "- `icon_{week,cert,lives,cash,rep}` / `icon_tab_*`\n"
        "- `chip_toast.png` / `ui_frame.png` / `card_bg.png` / `ui_btn_*`\n"
        "- 脚本：`tools/paint_art_p2p3.py`\n",
        encoding="utf-8",
    )
    print("P2/P3 art pack done")


if __name__ == "__main__":
    main()

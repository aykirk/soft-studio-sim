#!/usr/bin/env python3
"""Modal popup art pack — panel frame, event busts, achievement icons.

Dedicated modal chrome (not the tiny ui_frame) + richer event/ach art.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT_U = ROOT / "art" / "export" / "ui"
EXPORT_E = ROOT / "art" / "export" / "events"
EXPORT_A = ROOT / "art" / "export" / "achievements"
GODOT_U = ROOT / "game" / "assets" / "ui"
GODOT_E = ROOT / "game" / "assets" / "events"
GODOT_A = ROOT / "game" / "assets" / "achievements"

OUTLINE = (0x14, 0x18, 0x1C, 255)
OFFICE = (0x2B, 0x3A, 0x4A, 255)
OFFICE_DK = (0x1A, 0x22, 0x2C, 255)
OFFICE_MID = (0x24, 0x2C, 0x38, 255)
OFFICE_LT = (0x3D, 0x50, 0x64, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
ORANGE_DK = (0xC0, 0x60, 0x18, 255)
GOLD = (0xE0, 0xC0, 0x40, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
GREEN_DK = (0x2E, 0x7A, 0x4E, 255)
RED = (0xD9, 0x4A, 0x4A, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
PAPER_DK = (0xD8, 0xD0, 0xC0, 255)
SKIN = (0xE8, 0xC4, 0xA0, 255)
HAIR = (0x3A, 0x2A, 0x22, 255)
SCREEN = (0x7E, 0xC8, 0xE8, 255)
WHITE = (0xFF, 0xFF, 0xFF, 255)
TRANS = (0, 0, 0, 0)


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height and (len(c) < 4 or c[3] > 0):
        img.putpixel((x, y), c)


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def save(export: Path, godot: Path, name: str, img: Image.Image) -> None:
    export.mkdir(parents=True, exist_ok=True)
    godot.mkdir(parents=True, exist_ok=True)
    img.save(export / name)
    img.save(godot / name)
    print("wrote", name)


# --- Modal panel 64×64 (9-slice friendly, warm header) -------------------------

def paint_modal_panel() -> Image.Image:
    img = Image.new("RGBA", (64, 64), TRANS)
    fill(img, 0, 0, 63, 63, OUTLINE)
    fill(img, 1, 1, 62, 62, OFFICE_DK)
    fill(img, 2, 2, 61, 61, OFFICE_MID)
    # Warm header band (slice above content)
    fill(img, 2, 2, 61, 12, ORANGE_DK)
    fill(img, 3, 3, 60, 10, ORANGE)
    fill(img, 4, 4, 59, 5, GOLD)
    # Inner bevel
    fill(img, 3, 14, 60, 14, OFFICE_LT)
    fill(img, 3, 60, 60, 60, OFFICE_DK)
    fill(img, 3, 14, 3, 60, OFFICE_LT)
    fill(img, 60, 14, 60, 60, OFFICE_DK)
    # Corner pips for 9-slice readability
    for x, y in ((2, 2), (61, 2), (2, 61), (61, 61)):
        put(img, x, y, GOLD)
    return img


def paint_modal_header_bar() -> Image.Image:
    """Thin 48×12 accent strip for titles."""
    img = Image.new("RGBA", (48, 12), TRANS)
    fill(img, 0, 0, 47, 11, OUTLINE)
    fill(img, 1, 1, 46, 10, ORANGE)
    fill(img, 2, 2, 45, 3, GOLD)
    fill(img, 2, 8, 45, 9, ORANGE_DK)
    return img


def paint_ach_cell() -> Image.Image:
    """32×32 framed cell behind achievement icons."""
    img = Image.new("RGBA", (32, 32), TRANS)
    fill(img, 0, 0, 31, 31, OUTLINE)
    fill(img, 1, 1, 30, 30, OFFICE_DK)
    fill(img, 2, 2, 29, 29, OFFICE_MID)
    fill(img, 3, 3, 28, 4, ORANGE_DK)
    return img


# --- Event busts 80×56 (scaled display still fine) -----------------------------

def _bust_base(bg) -> Image.Image:
    img = Image.new("RGBA", (80, 56), TRANS)
    fill(img, 0, 0, 79, 55, OUTLINE)
    fill(img, 1, 1, 78, 54, bg)
    fill(img, 2, 2, 77, 3, ORANGE_DK)
    return img


def _face(img: Image.Image, cx: int, cy: int, hair=HAIR) -> None:
    fill(img, cx - 8, cy - 8, cx + 8, cy + 8, OUTLINE)
    fill(img, cx - 7, cy - 7, cx + 7, cy + 7, SKIN)
    fill(img, cx - 7, cy - 8, cx + 7, cy - 4, hair)
    put(img, cx - 3, cy - 1, OUTLINE)
    put(img, cx + 3, cy - 1, OUTLINE)
    fill(img, cx - 2, cy + 3, cx + 2, cy + 4, (0xC0, 0x80, 0x70, 255))


def paint_ev_change() -> Image.Image:
    img = _bust_base(OFFICE)
    _face(img, 28, 28)
    # Spec doc / sticky notes flying
    fill(img, 48, 12, 70, 36, OUTLINE)
    fill(img, 49, 13, 69, 35, PAPER)
    fill(img, 52, 16, 66, 18, RED)
    fill(img, 52, 22, 64, 23, OFFICE_LT)
    fill(img, 52, 28, 62, 29, OFFICE_LT)
    fill(img, 58, 8, 74, 22, OUTLINE)
    fill(img, 59, 9, 73, 21, GOLD)
    put(img, 66, 14, OUTLINE)
    return img


def paint_ev_friday() -> Image.Image:
    img = _bust_base((0x2A, 0x1E, 0x28, 255))
    _face(img, 26, 30, hair=(0x6B, 0x42, 0x2E, 255))
    # Calendar Friday stamp
    fill(img, 46, 10, 72, 42, OUTLINE)
    fill(img, 47, 11, 71, 41, PAPER)
    fill(img, 47, 11, 71, 18, RED)
    fill(img, 50, 14, 68, 16, PAPER)
    fill(img, 52, 24, 66, 28, RED)
    fill(img, 54, 32, 64, 36, OFFICE)
    # Clock hands
    fill(img, 18, 10, 30, 22, OUTLINE)
    fill(img, 19, 11, 29, 21, OFFICE_LT)
    fill(img, 23, 12, 24, 17, GOLD)
    fill(img, 24, 16, 28, 17, GOLD)
    return img


def paint_ev_payment() -> Image.Image:
    img = _bust_base((0x1E, 0x2A, 0x24, 255))
    _face(img, 24, 28)
    # Coin stack + cash
    fill(img, 48, 30, 70, 46, OUTLINE)
    fill(img, 49, 31, 69, 45, GREEN_DK)
    fill(img, 50, 32, 68, 36, GREEN)
    fill(img, 52, 18, 66, 32, OUTLINE)
    fill(img, 53, 19, 65, 31, GOLD)
    fill(img, 56, 22, 62, 28, GOLD)
    put(img, 59, 25, OUTLINE)
    fill(img, 44, 14, 54, 24, OUTLINE)
    fill(img, 45, 15, 53, 23, GREEN)
    return img


def paint_ev_ai() -> Image.Image:
    img = _bust_base((0x1A, 0x22, 0x32, 255))
    # Robot / AI head
    fill(img, 18, 14, 42, 40, OUTLINE)
    fill(img, 19, 15, 41, 39, OFFICE_LT)
    fill(img, 22, 20, 28, 26, SCREEN)
    fill(img, 32, 20, 38, 26, SCREEN)
    fill(img, 24, 30, 36, 34, OUTLINE)
    fill(img, 28, 10, 32, 14, SCREEN)
    # Glitch bars
    fill(img, 50, 12, 72, 16, SCREEN)
    fill(img, 48, 22, 74, 24, RED)
    fill(img, 52, 30, 70, 34, GREEN)
    fill(img, 50, 40, 72, 42, GOLD)
    return img


# --- Achievements 24×24 --------------------------------------------------------

def paint_ach(kind: str) -> Image.Image:
    img = Image.new("RGBA", (24, 24), TRANS)
    fill(img, 0, 0, 23, 23, OUTLINE)
    fill(img, 1, 1, 22, 22, OFFICE_DK)
    if kind == "first_deal":
        fill(img, 4, 4, 19, 19, OUTLINE)
        fill(img, 5, 5, 18, 18, PAPER)
        fill(img, 7, 8, 16, 10, ORANGE)
        fill(img, 7, 13, 14, 14, OFFICE_LT)
    elif kind == "survive4":
        fill(img, 6, 3, 17, 18, OUTLINE)
        fill(img, 7, 4, 16, 17, GREEN)
        fill(img, 10, 8, 13, 14, PAPER)
        fill(img, 9, 7, 14, 8, GOLD)
    elif kind == "first_pay":
        fill(img, 5, 5, 18, 18, OUTLINE)
        fill(img, 6, 6, 17, 17, GREEN)
        fill(img, 10, 9, 13, 14, GOLD)
    elif kind == "no_friday":
        fill(img, 4, 4, 19, 19, OUTLINE)
        fill(img, 5, 5, 18, 18, PAPER)
        fill(img, 5, 5, 18, 9, RED)
        # X mark
        fill(img, 8, 12, 9, 16, RED)
        fill(img, 14, 12, 15, 16, RED)
        fill(img, 10, 14, 13, 15, RED)
    elif kind == "hire6":
        for cx, cy in ((7, 8), (16, 8), (7, 16), (16, 16), (11, 12), (12, 12)):
            fill(img, cx - 2, cy - 2, cx + 1, cy + 1, OUTLINE)
            fill(img, cx - 1, cy - 1, cx, cy, SKIN)
    elif kind == "big_screen":
        fill(img, 3, 5, 20, 16, OUTLINE)
        fill(img, 4, 6, 19, 15, SCREEN)
        fill(img, 10, 16, 13, 19, OUTLINE)
        fill(img, 7, 19, 16, 20, OUTLINE)
    elif kind == "ai_glitch":
        fill(img, 5, 4, 18, 18, OUTLINE)
        fill(img, 6, 5, 17, 17, OFFICE_LT)
        fill(img, 8, 8, 11, 11, SCREEN)
        fill(img, 13, 8, 16, 11, SCREEN)
        fill(img, 7, 14, 16, 15, RED)
    elif kind == "no_bankrupt":
        fill(img, 5, 4, 18, 19, OUTLINE)
        fill(img, 6, 5, 17, 18, GOLD)
        fill(img, 9, 8, 14, 15, GREEN)
        fill(img, 10, 10, 13, 13, PAPER)
    else:
        fill(img, 6, 6, 17, 17, ORANGE)
    return img


def main() -> None:
    save(EXPORT_U, GODOT_U, "ui_modal_panel.png", paint_modal_panel())
    save(EXPORT_U, GODOT_U, "ui_modal_header.png", paint_modal_header_bar())
    save(EXPORT_U, GODOT_U, "ui_ach_cell.png", paint_ach_cell())

    save(EXPORT_E, GODOT_E, "ev_change.png", paint_ev_change())
    save(EXPORT_E, GODOT_E, "ev_friday.png", paint_ev_friday())
    save(EXPORT_E, GODOT_E, "ev_payment.png", paint_ev_payment())
    save(EXPORT_E, GODOT_E, "ev_ai.png", paint_ev_ai())

    for key in (
        "first_deal", "survive4", "first_pay", "no_friday",
        "hire6", "big_screen", "ai_glitch", "no_bankrupt",
    ):
        save(EXPORT_A, GODOT_A, f"ach_{key}.png", paint_ach(key))

    note = ROOT / "art" / "src" / "modals_NOTES.md"
    note.write_text(
        "# 弹窗美术包\n\n"
        "- `ui_modal_panel.png` 64×64 — 事件/成就/续命/培训/结算外框\n"
        "- `ui_modal_header.png` / `ui_ach_cell.png` — 标题条与成就格\n"
        "- `ev_*.png` 80×56 — 变更/周五/回款/AI\n"
        "- `ach_*.png` 24×24 — 8 成就\n"
        "- 脚本：`tools/paint_modals.py`\n",
        encoding="utf-8",
    )
    print("modal art pack done")


if __name__ == "__main__":
    main()

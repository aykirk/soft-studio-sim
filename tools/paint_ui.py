#!/usr/bin/env python3
"""Paint P0 UI finals: frame, buttons, icons, card_bg."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export" / "ui"
GODOT = ROOT / "game" / "assets" / "ui"
SRC_NOTE = ROOT / "art" / "src" / "ui_NOTES.md"

OUTLINE = (0x2A, 0x1C, 0x12, 255)  # warm dark brown rim (ref bevel)
OFFICE = (0x2B, 0x3A, 0x4A, 255)
OFFICE_DK = (0x1E, 0x29, 0x34, 255)
OFFICE_LT = (0x3D, 0x50, 0x64, 255)
ORANGE = (0xF0, 0x8A, 0x28, 255)
ORANGE_DK = (0xA8, 0x52, 0x12, 255)
ORANGE_HI = (0xFF, 0xD0, 0x58, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
GREEN_DK = (0x2E, 0x7A, 0x4E, 255)
RED = (0xD9, 0x4A, 0x4A, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
PAPER_DK = (0xD8, 0xD0, 0xC0, 255)
GOLD = (0xF0, 0xC8, 0x40, 255)
GOLD_DK = (0xA0, 0x78, 0x18, 255)
GHOST = (0x3A, 0x36, 0x48, 255)
GHOST_DK = (0x28, 0x24, 0x34, 255)
GHOST_LT = (0x52, 0x4C, 0x62, 255)
WHITE = (0xFF, 0xFF, 0xFF, 255)
TRANS = (0, 0, 0, 0)


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def save(name: str, img: Image.Image) -> None:
    EXPORT.mkdir(parents=True, exist_ok=True)
    GODOT.mkdir(parents=True, exist_ok=True)
    img.save(EXPORT / name)
    img.save(GODOT / name)
    print("wrote", f"art/export/ui/{name}")


def paint_frame() -> Image.Image:
    """Dark translucent side-panel chrome — keep readable with white HUD text."""
    img = Image.new("RGBA", (48, 48), TRANS)
    fill(img, 0, 0, 47, 47, OUTLINE)
    fill(img, 1, 1, 46, 46, OFFICE_DK)
    fill(img, 2, 2, 45, 45, (0x1A, 0x22, 0x2A, 230))
    fill(img, 3, 3, 44, 6, ORANGE_DK)
    fill(img, 4, 4, 43, 5, ORANGE)
    return img


def _round_corners(img: Image.Image, r: int = 3) -> None:
    """Knock out sharp corners for chunky pixel roundness."""
    w, h = img.width, img.height
    for cx, cy, dx, dy in (
        (0, 0, 1, 1),
        (w - 1, 0, -1, 1),
        (0, h - 1, 1, -1),
        (w - 1, h - 1, -1, -1),
    ):
        for i in range(r):
            for j in range(r - i):
                put(img, cx + dx * i, cy + dy * j, TRANS)


def paint_btn(state: str, kind: str = "primary") -> Image.Image:
    """Raised 3D bevel: dark rim, top highlight, thick bottom shadow (design ref)."""
    img = Image.new("RGBA", (72, 24), TRANS)
    if kind == "ghost":
        if state == "normal":
            face, hi, lo = GHOST, GHOST_DK, GHOST_LT  # recessed: dark top, light bottom
        elif state == "hover":
            face, hi, lo = GHOST_LT, GHOST, (0x68, 0x60, 0x78, 255)
        else:
            face, hi, lo = GHOST_DK, GHOST_DK, GHOST
        raised = state != "pressed"
        inverted = True
    else:
        inverted = False
        if state == "normal":
            face, hi, lo = ORANGE, ORANGE_HI, ORANGE_DK
        elif state == "hover":
            face, hi, lo = GOLD, WHITE, GOLD_DK
        else:
            face, hi, lo = ORANGE_DK, ORANGE, (0x6A, 0x32, 0x0A, 255)
        raised = state != "pressed"

    # Outer rim
    fill(img, 0, 0, 71, 23, OUTLINE)
    fill(img, 1, 1, 70, 22, face)
    if raised:
        # Top highlight band (2px)
        fill(img, 2, 2, 69, 3, hi if not inverted else lo)
        # Thick bottom extrusion (3px)
        fill(img, 2, 19, 69, 21, lo if not inverted else hi)
        # Side bevels
        for y in range(2, 22):
            put(img, 2, y, hi if not inverted else GHOST_DK)
            put(img, 69, y, lo if not inverted else GHOST_LT)
        # Soft face mid-tone strip under highlight
        lift = (min(255, face[0] + 18), min(255, face[1] + 14), min(255, face[2] + 8), face[3])
        fill(img, 3, 4, 68, 5, lift)
    else:
        # Pressed: inset face, no bottom extrusion
        fill(img, 2, 2, 69, 21, lo)
        fill(img, 3, 4, 68, 18, face)
        fill(img, 3, 4, 68, 5, lo)
    _round_corners(img, 3)
    return img


def paint_icon_cash() -> Image.Image:
    img = Image.new("RGBA", (12, 12), TRANS)
    fill(img, 2, 1, 9, 10, OUTLINE)
    fill(img, 3, 2, 8, 9, GREEN)
    fill(img, 4, 3, 7, 8, GREEN_DK)
    fill(img, 5, 4, 6, 7, GOLD)
    put(img, 5, 5, OUTLINE)
    put(img, 6, 5, OUTLINE)
    put(img, 5, 6, OUTLINE)
    return img


def paint_icon_rep() -> Image.Image:
    img = Image.new("RGBA", (12, 12), TRANS)
    fill(img, 5, 1, 6, 2, OUTLINE)
    fill(img, 4, 3, 7, 3, OUTLINE)
    fill(img, 2, 4, 9, 7, OUTLINE)
    fill(img, 3, 5, 8, 6, GOLD)
    fill(img, 4, 4, 7, 4, GOLD)
    fill(img, 5, 2, 6, 3, GOLD)
    fill(img, 3, 8, 4, 10, OUTLINE)
    fill(img, 7, 8, 8, 10, OUTLINE)
    fill(img, 3, 8, 4, 9, GOLD_DK)
    fill(img, 7, 8, 8, 9, GOLD_DK)
    fill(img, 5, 7, 6, 9, GOLD)
    return img


def paint_icon_energy() -> Image.Image:
    img = Image.new("RGBA", (12, 12), TRANS)
    fill(img, 5, 1, 8, 2, OUTLINE)
    fill(img, 4, 3, 6, 4, OUTLINE)
    fill(img, 3, 5, 8, 6, OUTLINE)
    fill(img, 5, 7, 7, 8, OUTLINE)
    fill(img, 4, 9, 6, 10, OUTLINE)
    fill(img, 6, 2, 7, 2, ORANGE)
    fill(img, 5, 3, 6, 4, ORANGE)
    fill(img, 4, 5, 7, 5, GOLD)
    fill(img, 5, 6, 6, 6, ORANGE)
    fill(img, 5, 7, 6, 8, ORANGE)
    fill(img, 4, 9, 5, 9, ORANGE_DK)
    return img


def paint_card_bg() -> Image.Image:
    """Dark list-card plate for leads/projects (white body text)."""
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
    save("ui_frame.png", paint_frame())
    save("ui_btn_normal.png", paint_btn("normal"))
    save("ui_btn_hover.png", paint_btn("hover"))
    save("ui_btn_pressed.png", paint_btn("pressed"))
    save("ui_btn_ghost_normal.png", paint_btn("normal", "ghost"))
    save("ui_btn_ghost_hover.png", paint_btn("hover", "ghost"))
    save("ui_btn_ghost_pressed.png", paint_btn("pressed", "ghost"))
    save("icon_cash.png", paint_icon_cash())
    save("icon_rep.png", paint_icon_rep())
    save("icon_energy.png", paint_icon_energy())
    save("card_bg.png", paint_card_bg())

    preview = Image.new("RGBA", (420, 520), OFFICE)
    preview.paste(paint_frame().resize((96, 96), Image.Resampling.NEAREST), (12, 12))
    preview.paste(paint_btn("normal").resize((216, 72), Image.Resampling.NEAREST), (130, 12))
    preview.paste(paint_btn("hover").resize((216, 72), Image.Resampling.NEAREST), (130, 92))
    preview.paste(paint_btn("pressed").resize((216, 72), Image.Resampling.NEAREST), (130, 172))
    preview.paste(paint_btn("normal", "ghost").resize((216, 72), Image.Resampling.NEAREST), (130, 252))
    preview.paste(paint_icon_cash().resize((48, 48), Image.Resampling.NEAREST), (360, 12))
    preview.paste(paint_icon_rep().resize((48, 48), Image.Resampling.NEAREST), (360, 70))
    preview.paste(paint_icon_energy().resize((48, 48), Image.Resampling.NEAREST), (360, 128))
    preview.paste(paint_card_bg().resize((360, 192), Image.Resampling.NEAREST), (30, 340))
    path = EXPORT / "ui_preview_x4.png"
    preview.save(path)
    print("wrote", path.relative_to(ROOT))

    SRC_NOTE.write_text(
        "# UI 终稿\n\n"
        "- `ui_frame.png` 48×48，九宫参考角 12px\n"
        "- `ui_btn_{normal,hover,pressed}.png` 72×24 主按钮 bevel\n"
        "- `ui_btn_ghost_{normal,hover,pressed}.png` 72×24 关闭/次级凹面\n"
        "- `icon_{cash,rep,energy}.png` 12×12\n"
        "- `card_bg.png` 120×64 项目卡底板\n"
        "- 脚本：`tools/paint_ui.py`\n"
        "- 预览：`art/export/ui/ui_preview_x4.png`\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

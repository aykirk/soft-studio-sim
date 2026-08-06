#!/usr/bin/env python3
"""Paint P0 UI finals: frame, buttons, icons, card_bg."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export" / "ui"
GODOT = ROOT / "game" / "assets" / "ui"
SRC_NOTE = ROOT / "art" / "src" / "ui_NOTES.md"

OUTLINE = (0x14, 0x18, 0x1C, 255)
OFFICE = (0x2B, 0x3A, 0x4A, 255)
OFFICE_DK = (0x1E, 0x29, 0x34, 255)
OFFICE_LT = (0x3D, 0x50, 0x64, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
ORANGE_DK = (0xC0, 0x60, 0x18, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
GREEN_DK = (0x2E, 0x7A, 0x4E, 255)
RED = (0xD9, 0x4A, 0x4A, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
PAPER_DK = (0xD8, 0xD0, 0xC0, 255)
GOLD = (0xE0, 0xC0, 0x40, 255)
GOLD_DK = (0xB0, 0x90, 0x20, 255)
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
    img = Image.new("RGBA", (48, 48), TRANS)
    fill(img, 0, 0, 47, 47, OUTLINE)
    fill(img, 1, 1, 46, 46, OFFICE)
    fill(img, 2, 2, 45, 45, PAPER)
    fill(img, 3, 3, 44, 3, PAPER_DK)
    fill(img, 3, 44, 44, 44, PAPER_DK)
    fill(img, 3, 3, 3, 44, PAPER_DK)
    fill(img, 44, 3, 44, 44, PAPER_DK)
    fill(img, 4, 4, 43, 8, OFFICE)
    fill(img, 5, 5, 42, 7, ORANGE)
    for x, y in ((0, 0), (36, 0), (0, 36), (36, 36)):
        put(img, x + 11, y + 11, OFFICE_LT)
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
    for y in range(2, 18):
        put(img, 2, y, hi if state != "pressed" else lo)
        put(img, 69, y, lo)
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
    img = Image.new("RGBA", (120, 64), TRANS)
    fill(img, 0, 0, 119, 63, OUTLINE)
    fill(img, 1, 1, 118, 62, PAPER)
    fill(img, 2, 2, 117, 16, OFFICE)
    fill(img, 3, 3, 116, 4, OFFICE_LT)
    fill(img, 4, 4, 35, 14, OUTLINE)
    fill(img, 5, 5, 34, 13, OFFICE_LT)
    fill(img, 40, 5, 110, 8, PAPER_DK)
    fill(img, 40, 10, 95, 12, OFFICE_LT)
    fill(img, 4, 20, 115, 28, PAPER_DK)
    fill(img, 6, 22, 50, 26, OFFICE_LT)
    fill(img, 54, 22, 90, 26, GREEN_DK)
    fill(img, 94, 22, 112, 26, ORANGE_DK)
    fill(img, 4, 32, 115, 46, PAPER_DK)
    fill(img, 6, 34, 110, 36, PAPER)
    fill(img, 6, 38, 100, 40, PAPER)
    fill(img, 6, 42, 80, 44, PAPER)
    fill(img, 4, 50, 22, 60, OUTLINE)
    fill(img, 5, 51, 21, 59, OFFICE_LT)
    fill(img, 24, 50, 42, 60, OUTLINE)
    fill(img, 25, 51, 41, 59, GREEN)
    fill(img, 44, 50, 62, 60, OUTLINE)
    fill(img, 45, 51, 61, 59, ORANGE)
    fill(img, 70, 50, 92, 60, OUTLINE)
    fill(img, 71, 51, 91, 59, GREEN)
    fill(img, 72, 52, 90, 53, (0x6E, 0xC8, 0x90, 255))
    fill(img, 96, 50, 115, 60, OUTLINE)
    fill(img, 97, 51, 114, 59, RED)
    fill(img, 98, 52, 113, 53, (0xF0, 0x80, 0x80, 255))
    return img


def main() -> None:
    save("ui_frame.png", paint_frame())
    save("ui_btn_normal.png", paint_btn("normal"))
    save("ui_btn_hover.png", paint_btn("hover"))
    save("ui_btn_pressed.png", paint_btn("pressed"))
    save("icon_cash.png", paint_icon_cash())
    save("icon_rep.png", paint_icon_rep())
    save("icon_energy.png", paint_icon_energy())
    save("card_bg.png", paint_card_bg())

    preview = Image.new("RGBA", (420, 460), OFFICE)
    preview.paste(paint_frame().resize((96, 96), Image.Resampling.NEAREST), (12, 12))
    preview.paste(paint_btn("normal").resize((216, 60), Image.Resampling.NEAREST), (130, 12))
    preview.paste(paint_btn("hover").resize((216, 60), Image.Resampling.NEAREST), (130, 80))
    preview.paste(paint_btn("pressed").resize((216, 60), Image.Resampling.NEAREST), (130, 148))
    preview.paste(paint_icon_cash().resize((48, 48), Image.Resampling.NEAREST), (360, 12))
    preview.paste(paint_icon_rep().resize((48, 48), Image.Resampling.NEAREST), (360, 70))
    preview.paste(paint_icon_energy().resize((48, 48), Image.Resampling.NEAREST), (360, 128))
    preview.paste(paint_card_bg().resize((360, 192), Image.Resampling.NEAREST), (30, 240))
    path = EXPORT / "ui_preview_x4.png"
    preview.save(path)
    print("wrote", path.relative_to(ROOT))

    SRC_NOTE.write_text(
        "# UI 终稿\n\n"
        "- `ui_frame.png` 48×48，九宫参考角 12px\n"
        "- `ui_btn_{normal,hover,pressed}.png` 72×20\n"
        "- `icon_{cash,rep,energy}.png` 12×12\n"
        "- `card_bg.png` 120×64 项目卡底板\n"
        "- 脚本：`tools/paint_ui.py`\n"
        "- 预览：`art/export/ui/ui_preview_x4.png`\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

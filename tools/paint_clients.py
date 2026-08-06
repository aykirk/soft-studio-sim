#!/usr/bin/env python3
"""Paint CL_startup / CL_traditional / CL_gov final 32x32 avatars."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export" / "clients"
GODOT = ROOT / "game" / "assets" / "clients"
SRC_NOTE = ROOT / "art" / "src" / "clients_NOTES.md"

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
HAIR_GY = (0x8A, 0x8A, 0x90, 255)
TRANS = (0, 0, 0, 0)


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def frame(img: Image.Image) -> None:
    fill(img, 0, 0, 31, 31, OUTLINE)
    fill(img, 1, 1, 30, 30, PAPER)
    # inner shade
    fill(img, 2, 2, 29, 3, PAPER_DK)


def face(img: Image.Image, hair, hair_hi, bangs: str = "side") -> None:
    # head
    fill(img, 9, 5, 22, 18, OUTLINE)
    fill(img, 10, 6, 21, 17, SKIN)
    fill(img, 10, 15, 21, 17, SKIN_SH)
    # hair
    fill(img, 10, 5, 21, 9, hair)
    put(img, 11, 6, hair_hi)
    put(img, 18, 6, hair_hi)
    if bangs == "messy":
        put(img, 12, 8, hair)
        put(img, 14, 7, hair_hi)
        put(img, 16, 8, hair)
        put(img, 9, 8, hair)
        put(img, 22, 8, hair)
    elif bangs == "neat":
        fill(img, 10, 5, 21, 7, hair)
        put(img, 15, 6, hair_hi)
    else:  # side part / elder
        fill(img, 10, 5, 14, 8, hair)
        fill(img, 15, 5, 21, 7, hair_hi)
    # ears
    put(img, 9, 11, SKIN)
    put(img, 22, 11, SKIN)
    # eyes
    put(img, 12, 11, OUTLINE)
    put(img, 19, 11, OUTLINE)
    put(img, 12, 12, PAPER)
    put(img, 19, 12, PAPER)
    # brows
    put(img, 11, 10, hair)
    put(img, 12, 10, hair)
    put(img, 18, 10, hair)
    put(img, 19, 10, hair)
    # nose / mouth
    put(img, 15, 13, SKIN_SH)
    put(img, 16, 13, SKIN_SH)
    put(img, 14, 15, OUTLINE)
    put(img, 15, 15, OUTLINE)
    put(img, 16, 15, OUTLINE)


def paint_startup() -> Image.Image:
    """Young founder — hoodie + messy hair + headset vibe."""
    img = Image.new("RGBA", (32, 32), TRANS)
    frame(img)
    face(img, HAIR_DK, (0x5A, 0x3A, 0x30, 255), "messy")
    # hoodie shoulders
    fill(img, 5, 19, 26, 30, OUTLINE)
    fill(img, 6, 20, 25, 29, ORANGE)
    fill(img, 6, 26, 25, 29, (0xC0, 0x60, 0x20, 255))
    # hoodie strings
    put(img, 13, 20, PAPER)
    put(img, 14, 21, PAPER)
    put(img, 14, 22, PAPER_DK)
    put(img, 18, 20, PAPER)
    put(img, 17, 21, PAPER)
    put(img, 17, 22, PAPER_DK)
    # pocket
    fill(img, 11, 24, 20, 28, (0xC0, 0x60, 0x20, 255))
    # tiny headset
    fill(img, 8, 10, 9, 14, OFFICE_LT)
    put(img, 7, 12, OFFICE_DK)
    put(img, 8, 15, OFFICE_DK)
    return img


def paint_traditional() -> Image.Image:
    """Suit executive — neat hair + tie."""
    img = Image.new("RGBA", (32, 32), TRANS)
    frame(img)
    face(img, HAIR_BR, (0x8A, 0x5A, 0x3A, 255), "neat")
    # suit
    fill(img, 5, 19, 26, 30, OUTLINE)
    fill(img, 6, 20, 25, 29, OFFICE)
    fill(img, 6, 26, 25, 29, OFFICE_DK)
    # shirt V
    fill(img, 13, 20, 18, 26, PAPER)
    # tie
    fill(img, 15, 20, 16, 28, RED)
    put(img, 15, 20, OUTLINE)
    # lapels
    put(img, 12, 20, OFFICE_LT)
    put(img, 19, 20, OFFICE_LT)
    vline = 11
    for y in range(20, 28):
        put(img, vline, y, OFFICE_LT)
        put(img, 20, y, OFFICE_LT)
    # glasses
    fill(img, 11, 11, 14, 13, OUTLINE)
    fill(img, 12, 12, 13, 12, PAPER)
    fill(img, 17, 11, 20, 13, OUTLINE)
    fill(img, 18, 12, 19, 12, PAPER)
    put(img, 15, 12, OUTLINE)
    put(img, 16, 12, OUTLINE)
    return img


def paint_gov() -> Image.Image:
    """Gov-flavored — grey hair + badge + stern brow."""
    img = Image.new("RGBA", (32, 32), TRANS)
    frame(img)
    face(img, HAIR_GY, PAPER_DK, "side")
    # thicker brows (stern)
    fill(img, 11, 9, 14, 10, OFFICE_DK)
    fill(img, 17, 9, 20, 10, OFFICE_DK)
    # formal jacket burgundy-ish using red/office mix
    fill(img, 5, 19, 26, 30, OUTLINE)
    fill(img, 6, 20, 25, 29, RED)
    fill(img, 6, 26, 25, 29, (0xA0, 0x30, 0x30, 255))
    # white collar
    fill(img, 13, 20, 18, 23, PAPER)
    # gold badge
    fill(img, 20, 22, 25, 27, OUTLINE)
    fill(img, 21, 23, 24, 26, GOLD)
    put(img, 22, 24, OUTLINE)
    put(img, 23, 24, OUTLINE)
    # subtle medal ribbon
    put(img, 21, 22, RED)
    put(img, 24, 22, GREEN)
    return img


def main() -> None:
    EXPORT.mkdir(parents=True, exist_ok=True)
    GODOT.mkdir(parents=True, exist_ok=True)
    items = [
        ("cl_startup", paint_startup()),
        ("cl_traditional", paint_traditional()),
        ("cl_gov", paint_gov()),
    ]
    for name, img in items:
        img.save(EXPORT / f"{name}.png")
        img.save(GODOT / f"{name}.png")
        print("wrote", f"art/export/clients/{name}.png")

    # preview x4 strip
    preview = Image.new("RGBA", (32 * 3 * 4 + 16, 32 * 4), OFFICE)
    x = 8
    for _, img in items:
        big = img.resize((128, 128), Image.Resampling.NEAREST)
        preview.paste(big, (x, 0), big)
        x += 128 + 4
    preview.save(EXPORT / "clients_preview_x4.png")
    print("wrote art/export/clients/clients_preview_x4.png")

    SRC_NOTE.write_text(
        "# 甲方头像终稿\n\n"
        "| 文件 | 识别点 |\n|------|--------|\n"
        "| cl_startup | 橙帽衫、凌乱发、耳机 |\n"
        "| cl_traditional | 西装领带、眼镜、利落发 |\n"
        "| cl_gov | 灰发、红制服、金徽章 |\n\n"
        "- 尺寸 32×32\n"
        "- 脚本：`tools/paint_clients.py`\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

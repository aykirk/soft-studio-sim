#!/usr/bin/env python3
"""Paint CH_sales / CH_dev / CH_qa final sprites (16x24, 2 frames each)."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export" / "chars"
GODOT = ROOT / "game" / "assets" / "chars"
SRC_NOTE = ROOT / "art" / "src" / "chars_NOTES.md"

OUTLINE = (0x14, 0x18, 0x1C, 255)
SKIN = (0xE8, 0xC4, 0xA0, 255)
SKIN_SH = (0xD0, 0xA8, 0x88, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
OFFICE_DK = (0x1E, 0x29, 0x34, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
GOLD = (0xE0, 0xC0, 0x40, 255)
TRANS = (0, 0, 0, 0)

# Role colors
SALES = {
    "hair": (0x6B, 0x42, 0x2E, 255),
    "hair_hi": (0x8A, 0x5A, 0x3A, 255),
    "shirt": (0x4A, 0x7A, 0xB0, 255),
    "shirt_dk": (0x3A, 0x5A, 0x88, 255),
    "accent": ORANGE,  # tie / badge
    "pants": (0x2B, 0x3A, 0x4A, 255),
}
DEV = {
    "hair": (0x3A, 0x2A, 0x22, 255),
    "hair_hi": (0x5A, 0x3A, 0x30, 255),
    "shirt": (0x5A, 0x8A, 0x6A, 255),
    "shirt_dk": (0x3A, 0x6A, 0x4A, 255),
    "accent": GREEN,  # hoodie cord / logo
    "pants": (0x3D, 0x50, 0x64, 255),
}
QA = {
    "hair": (0x8A, 0x5A, 0x3A, 255),
    "hair_hi": (0xA8, 0x78, 0x50, 255),
    "shirt": (0x8A, 0x6A, 0xA0, 255),
    "shirt_dk": (0x6A, 0x4A, 0x80, 255),
    "accent": GOLD,  # checklist pin
    "pants": (0x2B, 0x3A, 0x4A, 255),
}


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height and c[3] > 0:
        img.putpixel((x, y), c)


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def paint_char(palette: dict, frame: int, role: str) -> Image.Image:
    """16x24 character. frame 0 idle, frame 1 step/type."""
    img = Image.new("RGBA", (16, 24), TRANS)
    bob = 1 if frame == 1 and role != "dev" else 0
    arm = 1 if frame == 1 else 0

    # --- head ---
    # outline
    fill(img, 4, 1 + bob, 11, 8 + bob, OUTLINE)
    fill(img, 5, 2 + bob, 10, 7 + bob, SKIN)
    # hair cap
    fill(img, 5, 1 + bob, 10, 3 + bob, palette["hair"])
    put(img, 5, 2 + bob, palette["hair_hi"])
    put(img, 9, 2 + bob, palette["hair_hi"])
    # sideburns / bangs
    put(img, 4, 3 + bob, palette["hair"])
    put(img, 11, 3 + bob, palette["hair"])
    if role == "qa":
        # ponytail
        fill(img, 11, 2 + bob, 13, 6 + bob, palette["hair"])
        put(img, 12, 3 + bob, palette["hair_hi"])
    if role == "sales":
        # neat part
        put(img, 7, 1 + bob, palette["hair_hi"])
    # eyes
    put(img, 6, 4 + bob, OUTLINE)
    put(img, 9, 4 + bob, OUTLINE)
    put(img, 6, 5 + bob, PAPER)
    put(img, 9, 5 + bob, PAPER)
    # nose / mouth
    put(img, 8, 5 + bob, SKIN_SH)
    put(img, 7, 6 + bob, SKIN_SH)
    put(img, 8, 6 + bob, OUTLINE)

    # --- torso ---
    fill(img, 3, 9 + bob, 12, 16 + bob, OUTLINE)
    fill(img, 4, 10 + bob, 11, 15 + bob, palette["shirt"])
    # shading
    fill(img, 4, 14 + bob, 11, 15 + bob, palette["shirt_dk"])
    vline_shade = 4 if frame == 0 else 5
    fill(img, vline_shade, 10 + bob, vline_shade, 13 + bob, palette["shirt_dk"])

    # role accent
    if role == "sales":
        # tie
        fill(img, 7, 10 + bob, 8, 15 + bob, palette["accent"])
        put(img, 7, 10 + bob, OUTLINE)
    elif role == "dev":
        # hoodie pocket + logo square
        fill(img, 5, 13 + bob, 10, 15 + bob, palette["shirt_dk"])
        fill(img, 7, 11 + bob, 8, 12 + bob, palette["accent"])
    else:  # qa
        # badge
        fill(img, 9, 11 + bob, 11, 13 + bob, palette["accent"])
        put(img, 10, 12 + bob, OUTLINE)

    # --- arms ---
    # left arm
    ly0 = 10 + bob + arm
    fill(img, 1, ly0, 3, ly0 + 5, OUTLINE)
    fill(img, 2, ly0 + 1, 3, ly0 + 4, SKIN)
    # right arm — dev typing reaches forward on frame 1
    if role == "dev" and frame == 1:
        fill(img, 12, 11, 15, 14, OUTLINE)
        fill(img, 12, 12, 14, 13, SKIN)
        put(img, 14, 11, OUTLINE)
    else:
        ry0 = 10 + bob + (0 if arm else 1)
        fill(img, 12, ry0, 14, ry0 + 5, OUTLINE)
        fill(img, 12, ry0 + 1, 13, ry0 + 4, SKIN)

    # --- legs ---
    # left leg
    fill(img, 4, 17, 7, 22, OUTLINE)
    fill(img, 5, 18, 6, 21, palette["pants"])
    # right leg (step)
    rx0 = 9
    ry0 = 17 + (1 if frame == 1 else 0)
    ry1 = 22 + (1 if frame == 1 else 0)
    if ry1 > 23:
        ry1 = 23
    fill(img, rx0, ry0, rx0 + 3, ry1, OUTLINE)
    fill(img, rx0 + 1, ry0 + 1, rx0 + 2, min(ry1 - 1, 22), palette["pants"])
    # shoes
    fill(img, 4, 22, 7, 23, OFFICE_DK)
    fill(img, rx0, min(ry1, 23), rx0 + 3, min(ry1, 23), OFFICE_DK)
    if frame == 0:
        fill(img, 9, 22, 12, 23, OFFICE_DK)

    return img


def sheet_of(f0: Image.Image, f1: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (32, 24), TRANS)
    sheet.paste(f0, (0, 0), f0)
    sheet.paste(f1, (16, 0), f1)
    return sheet


def save_all(name: str, pal: dict, role: str) -> None:
    EXPORT.mkdir(parents=True, exist_ok=True)
    GODOT.mkdir(parents=True, exist_ok=True)
    f0 = paint_char(pal, 0, role)
    f1 = paint_char(pal, 1, role)
    sheet = sheet_of(f0, f1)
    for img, suffix in ((f0, "f0"), (f1, "f1"), (sheet, "sheet")):
        path = EXPORT / f"{name}_{suffix}.png"
        img.save(path)
        img.save(GODOT / f"{name}_{suffix}.png")
        print("wrote", path.relative_to(ROOT))


def main() -> None:
    save_all("ch_sales", SALES, "sales")
    save_all("ch_dev", DEV, "dev")
    save_all("ch_qa", QA, "qa")
    # preview strip 3 roles x 2 frames, scaled x4
    preview = Image.new("RGBA", (16 * 6 * 4, 24 * 4), (0x2B, 0x3A, 0x4A, 255))
    x = 0
    for name, pal, role in (
        ("ch_sales", SALES, "sales"),
        ("ch_dev", DEV, "dev"),
        ("ch_qa", QA, "qa"),
    ):
        for fr in (0, 1):
            fr_img = paint_char(pal, fr, role).resize((64, 96), Image.Resampling.NEAREST)
            preview.paste(fr_img, (x, 0), fr_img)
            x += 64
    prev_path = EXPORT / "chars_preview_x4.png"
    preview.save(prev_path)
    print("wrote", prev_path.relative_to(ROOT))

    SRC_NOTE.write_text(
        "# 角色终稿 CH_sales / CH_dev / CH_qa\n\n"
        "- 尺寸：16×24，各 2 帧（f0 待机 / f1 迈步或打字）\n"
        "- 区分：蓝衫领带=商务，绿帽衫=开发，紫衫徽章+马尾=测试\n"
        "- 脚本：`tools/paint_chars.py`\n"
        "- 预览：`art/export/chars/chars_preview_x4.png`\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

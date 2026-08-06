#!/usr/bin/env python3
"""Paint P4 night city mood plate — title / Steam only (not a playable map).

320×180 isometric-ish block: cool night streets + warm window glow,
central company office as visual anchor. Syncs to art/export + game/assets.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export" / "scene"
GODOT = ROOT / "game" / "assets" / "scene"
SRC_NOTE = ROOT / "art" / "src" / "sc_city_night_NOTES.md"

OUTLINE = (0x14, 0x18, 0x1C, 255)
SKY_TOP = (0x0C, 0x12, 0x22, 255)
SKY_LO = (0x14, 0x1A, 0x2C, 255)
ROAD = (0x2A, 0x30, 0x3A, 255)
ROAD_DK = (0x1E, 0x22, 0x2A, 255)
SIDEWALK = (0x3A, 0x40, 0x4A, 255)
BUILD_A = (0x4A, 0x52, 0x62, 255)
BUILD_B = (0x3A, 0x42, 0x50, 255)
BUILD_C = (0x58, 0x5E, 0x6A, 255)
OFFICE_W = (0xD8, 0xE0, 0xE8, 255)
OFFICE_B = (0x5A, 0x7A, 0xA0, 255)
GOLD = (0xE0, 0xC0, 0x40, 255)
WARM = (0xFF, 0xC8, 0x6A, 255)
WARM_SOFT = (0xE8, 0xA8, 0x58, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
SCREEN = (0x7E, 0xC8, 0xE8, 255)
CAR_R = (0xD9, 0x4A, 0x4A, 255)
CAR_O = (0xE8, 0x7B, 0x2C, 255)
CAR_B = (0x4A, 0x7A, 0xB0, 255)
TREE = (0x2A, 0x5A, 0x38, 255)
TREE_LT = (0x3A, 0x8A, 0x4A, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def blend(c0, c1, t: float):
    t = max(0.0, min(1.0, t))
    return tuple(int(c0[i] * (1 - t) + c1[i] * t) for i in range(min(4, len(c0), len(c1))))


def put_blend(img: Image.Image, x: int, y: int, c, a: float) -> None:
    if not (0 <= x < img.width and 0 <= y < img.height):
        return
    base = img.getpixel((x, y))
    if len(base) < 4:
        base = (*base[:3], 255)
    put(img, x, y, blend(base, c if len(c) == 4 else (*c[:3], 255), a))


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def soft_ellipse(img: Image.Image, cx: int, cy: int, rx: int, ry: int, c, peak: float = 0.4) -> None:
    for y in range(cy - ry, cy + ry + 1):
        for x in range(cx - rx, cx + rx + 1):
            nx = (x - cx) / float(max(rx, 1))
            ny = (y - cy) / float(max(ry, 1))
            d = nx * nx + ny * ny
            if d > 1.0:
                continue
            put_blend(img, x, y, c, peak * (1.0 - d) * (1.0 - d))


def building(
    img: Image.Image,
    x0: int,
    y_ground: int,
    w: int,
    h: int,
    col,
    lit: bool = True,
    warm_ratio: float = 0.45,
) -> None:
    y0 = y_ground - h
    fill(img, x0, y0, x0 + w - 1, y_ground, OUTLINE)
    fill(img, x0 + 1, y0 + 1, x0 + w - 2, y_ground - 1, col)
    # Roof lip
    fill(img, x0, y0, x0 + w - 1, y0 + 2, OUTLINE)
    fill(img, x0 + 1, y0 + 1, x0 + w - 2, y0 + 1, blend(col, PAPER, 0.15))
    if not lit:
        return
    for wy in range(y0 + 5, y_ground - 3, 5):
        for wx in range(x0 + 3, x0 + w - 3, 4):
            if (wx * 3 + wy * 7) % 11 < int(11 * warm_ratio):
                put(img, wx, wy, GOLD if (wx + wy) % 3 else WARM)
            else:
                put(img, wx, wy, (0x1A, 0x20, 0x28, 255))


def lamp(img: Image.Image, x: int, y: int) -> None:
    fill(img, x, y - 14, x + 1, y, OUTLINE)
    fill(img, x - 2, y - 16, x + 3, y - 13, OUTLINE)
    fill(img, x - 1, y - 15, x + 2, y - 14, GOLD)
    soft_ellipse(img, x, y - 8, 10, 8, WARM, 0.35)
    soft_ellipse(img, x, y + 2, 12, 5, WARM_SOFT, 0.2)


def car(img: Image.Image, x: int, y: int, col) -> None:
    fill(img, x, y - 4, x + 10, y, OUTLINE)
    fill(img, x + 1, y - 3, x + 9, y - 1, col)
    put(img, x + 2, y - 3, SCREEN)
    put(img, x + 7, y - 3, SCREEN)
    put(img, x + 1, y, OUTLINE)
    put(img, x + 8, y, OUTLINE)


def tree(img: Image.Image, x: int, y: int) -> None:
    fill(img, x + 1, y - 6, x + 2, y, OUTLINE)
    fill(img, x - 1, y - 10, x + 4, y - 5, OUTLINE)
    fill(img, x, y - 9, x + 3, y - 6, TREE)
    put(img, x + 1, y - 8, TREE_LT)


def paint_city() -> Image.Image:
    img = Image.new("RGBA", (320, 180), (0, 0, 0, 255))
    # Sky gradient
    for y in range(0, 70):
        t = y / 70.0
        c = blend(SKY_TOP, SKY_LO, t)
        fill(img, 0, y, 319, y, c)
    # Far skyline silhouettes
    for bx, bw, bh in ((8, 28, 42), (40, 22, 55), (70, 30, 38), (250, 24, 48), (280, 30, 60)):
        building(img, bx, 68, bw, bh, BUILD_B, lit=True, warm_ratio=0.35)

    # Mid ground plate
    fill(img, 0, 70, 319, 179, ROAD_DK)
    # Road diamond / cross feel
    fill(img, 0, 100, 319, 150, ROAD)
    # Crosswalk hints
    for x in range(140, 180, 4):
        fill(img, x, 118, x + 1, 132, PAPER)
    for y in range(108, 140, 4):
        fill(img, 148, y, 172, y + 1, (0xC8, 0xC0, 0xB0, 180))
    # Sidewalk bands
    fill(img, 0, 88, 319, 99, SIDEWALK)
    fill(img, 0, 150, 319, 162, SIDEWALK)

    # Left commercial block
    building(img, 12, 100, 50, 48, BUILD_A, warm_ratio=0.5)
    building(img, 70, 98, 36, 40, BUILD_C, warm_ratio=0.4)
    # Sign board (supplier / client flavor — abstract, no trademarks)
    fill(img, 74, 62, 100, 72, OUTLINE)
    fill(img, 75, 63, 99, 71, ORANGE)
    soft_ellipse(img, 88, 68, 14, 8, WARM, 0.25)

    # Right block + subway mouth
    building(img, 230, 102, 42, 52, BUILD_A, warm_ratio=0.4)
    building(img, 278, 100, 36, 44, BUILD_B, warm_ratio=0.55)
    fill(img, 250, 108, 272, 128, OUTLINE)
    fill(img, 251, 109, 271, 127, (0x18, 0x1E, 0x28, 255))
    fill(img, 254, 112, 268, 118, SCREEN)
    soft_ellipse(img, 261, 115, 12, 8, SCREEN, 0.35)

    # === Central company office (anchor) ===
    ox, oy, ow, oh = 118, 108, 72, 58
    building(img, ox, oy, ow, oh, OFFICE_W, lit=False)
    # Blue band / brand
    fill(img, ox + 1, oy - oh + 4, ox + ow - 2, oy - oh + 12, OFFICE_B)
    fill(img, ox + 4, oy - oh + 6, ox + ow - 5, oy - oh + 10, SCREEN)
    # Warm interior windows
    for wx in range(ox + 6, ox + ow - 6, 8):
        for wy in (oy - oh + 18, oy - oh + 28, oy - oh + 38):
            fill(img, wx, wy, wx + 4, wy + 5, OUTLINE)
            fill(img, wx + 1, wy + 1, wx + 3, wy + 4, WARM if (wx + wy) % 2 else GOLD)
    soft_ellipse(img, ox + ow // 2, oy - oh // 2, 36, 28, WARM, 0.22)
    # Door
    fill(img, ox + 30, oy - 14, ox + 42, oy, OUTLINE)
    fill(img, ox + 31, oy - 13, ox + 41, oy - 1, OFFICE_B)
    put(img, ox + 40, oy - 8, GOLD)

    # Street life
    for lx, ly in ((48, 106), (108, 104), (200, 106), (292, 108)):
        lamp(img, lx, ly)
    for tx, ty in ((30, 104), (210, 104), (300, 106)):
        tree(img, tx, ty)
    car(img, 50, 126, CAR_R)
    car(img, 90, 138, CAR_O)
    car(img, 200, 124, CAR_B)
    car(img, 240, 140, CAR_O)

    # Tiny pedestrians (2px blobs)
    for px, py, c in (
        (130, 112, PAPER),
        (145, 114, WARM),
        (160, 111, GREEN),
        (175, 113, PAPER),
        (100, 150, PAPER),
        (220, 152, WARM),
    ):
        put(img, px, py, c)
        put(img, px, py - 1, c)

    # Vignette
    for y in range(180):
        for x in range(320):
            dx = abs(x - 160) / 160.0
            dy = abs(y - 90) / 90.0
            edge = max(dx, dy)
            if edge > 0.72:
                put_blend(img, x, y, SKY_TOP, (edge - 0.72) * 1.2)

    return img


def main() -> None:
    img = paint_city()
    EXPORT.mkdir(parents=True, exist_ok=True)
    GODOT.mkdir(parents=True, exist_ok=True)
    img.save(EXPORT / "sc_city_night.png")
    img.save(GODOT / "sc_city_night.png")
    img.resize((1280, 720), Image.Resampling.NEAREST).save(EXPORT / "sc_city_night_x4.png")
    SRC_NOTE.write_text(
        "# sc_city_night P4\n\n"
        "- 尺寸：320×180，标题屏 / Steam 氛围用，**不可玩**\n"
        "- 气质：冷夜街 + 暖窗光；中央公司楼为锚点\n"
        "- 脚本：`tools/paint_sc_city_night.py`\n"
        "- 导出：`art/export/scene/sc_city_night.png` (+ x4)\n",
        encoding="utf-8",
    )
    print("wrote sc_city_night.png")


if __name__ == "__main__":
    main()

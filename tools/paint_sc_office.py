#!/usr/bin/env python3
"""Paint SC_office P1 — atmosphere day/night office (320×180).

P1 goals (art upgrade vs reference moodboards):
- Stronger wall/floor/ceiling depth + window city read
- Mid-floor DESK_SAFE band kept clear for runtime Desks sprites
  (DESK_SAFE_X 0.08–0.92, DESK_SAFE_Y 0.40–0.86 → ~x26–294, y72–154)
- Ambient furniture only on edges (window counter, meeting glass, back shelf)
- Night: cool walls + warm lamp pools + denser city window lights
- Props/plants/posters stay on OfficeDecor overlays, not baked NPCs
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art" / "export" / "scene" / "sc_office.png"
OUT_X4 = ROOT / "art" / "export" / "scene" / "sc_office_x4.png"
GODOT = ROOT / "game" / "assets" / "scene" / "sc_office.png"
SRC_NOTE = ROOT / "art" / "src" / "sc_office_NOTES.md"

# Locked palette from ART_BRIEF / studio_cashflow.gpl
OFFICE = (0x2B, 0x3A, 0x4A, 255)
OFFICE_DK = (0x1E, 0x29, 0x34, 255)
OFFICE_LT = (0x3D, 0x50, 0x64, 255)
ORANGE = (0xE8, 0x7B, 0x2C, 255)
GREEN = (0x3F, 0xA6, 0x6B, 255)
DESK = (0x8B, 0x6B, 0x4A, 255)
DESK_LT = (0xA4, 0x84, 0x5E, 255)
DESK_DK = (0x6E, 0x52, 0x38, 255)
FLOOR = (0x5A, 0x4A, 0x3A, 255)
FLOOR_DK = (0x4A, 0x3C, 0x30, 255)
FLOOR_LT = (0x68, 0x56, 0x44, 255)
FLOOR_AISLE = (0x62, 0x52, 0x42, 255)
FLOOR_ZONE = (0x60, 0x50, 0x40, 255)
WALL = (0xC4, 0xBE, 0xB0, 255)
WALL_MID = (0xB0, 0xAA, 0x9C, 255)
WALL_DK = (0x96, 0x90, 0x84, 255)
WALL_BASE = (0x88, 0x82, 0x76, 255)
OUTLINE = (0x14, 0x18, 0x1C, 255)
SKY = (0x7A, 0xA8, 0xC8, 255)
SKY_LT = (0xA0, 0xC4, 0xDC, 255)
SKY_LO = (0x5E, 0x88, 0xA8, 255)
BUILDING = (0x5A, 0x68, 0x78, 255)
BUILDING_DK = (0x48, 0x54, 0x62, 255)
GLASS = (0x9A, 0xB8, 0xC4, 255)
GLASS_IN = (0xAE, 0xC6, 0xD0, 255)
PAPER = (0xF4, 0xF0, 0xE8, 255)
GOLD = (0xE0, 0xC0, 0x40, 255)
WARM = (0xFF, 0xC8, 0x6A, 255)
WARM_SOFT = (0xE8, 0xA8, 0x58, 255)
WHITE = (0xFF, 0xFF, 0xFF, 255)
CHAIR = (0x2A, 0x2E, 0x34, 255)
CHAIR_LT = (0x3A, 0x40, 0x48, 255)
CHAIR_DK = (0x1A, 0x1C, 0x20, 255)
SCREEN = (0x7E, 0xC8, 0xE8, 255)
SCREEN_DK = (0x3A, 0x7A, 0x98, 255)
RED = (0xD9, 0x4A, 0x4A, 255)
PAPER_DK = (0xD8, 0xD0, 0xC0, 255)
PLANT = (0x3A, 0x8A, 0x4A, 255)
PLANT_LT = (0x5A, 0xB0, 0x5A, 255)
CARPET = (0x4A, 0x52, 0x5E, 255)
CARPET_LT = (0x56, 0x5E, 0x6A, 255)
CARPET_DK = (0x3A, 0x42, 0x4C, 255)

# Runtime safe band markers (must stay free of solid desks)
SAFE_X0, SAFE_X1 = 26, 294
SAFE_Y0, SAFE_Y1 = 72, 154


def put(img: Image.Image, x: int, y: int, c) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def blend(c0, c1, t: float):
    t = max(0.0, min(1.0, t))
    return tuple(int(c0[i] * (1 - t) + c1[i] * t) for i in range(4))


def put_blend(img: Image.Image, x: int, y: int, c, a: float) -> None:
    if not (0 <= x < img.width and 0 <= y < img.height):
        return
    base = img.getpixel((x, y))
    if len(base) < 4:
        base = (*base[:3], 255)
    put(img, x, y, blend(base, c, a))


def fill(img: Image.Image, x0: int, y0: int, x1: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, c)


def hline(img: Image.Image, x0: int, x1: int, y: int, c) -> None:
    for x in range(x0, x1 + 1):
        put(img, x, y, c)


def vline(img: Image.Image, x: int, y0: int, y1: int, c) -> None:
    for y in range(y0, y1 + 1):
        put(img, x, y, c)


def rect_o(img: Image.Image, x0: int, y0: int, x1: int, y1: int, fill_c, out_c=OUTLINE) -> None:
    fill(img, x0, y0, x1, y1, out_c)
    if x1 - x0 > 1 and y1 - y0 > 1:
        fill(img, x0 + 1, y0 + 1, x1 - 1, y1 - 1, fill_c)


def fill_poly(img: Image.Image, pts: list[tuple[int, int]], c) -> None:
    if len(pts) < 3:
        return
    ys = [p[1] for p in pts]
    y0, y1 = max(0, min(ys)), min(img.height - 1, max(ys))
    n = len(pts)
    for y in range(y0, y1 + 1):
        xs: list[float] = []
        for i in range(n):
            x_a, y_a = pts[i]
            x_b, y_b = pts[(i + 1) % n]
            if y_a == y_b:
                continue
            if min(y_a, y_b) <= y < max(y_a, y_b) or y == max(y_a, y_b) == y1:
                t = (y - y_a) / float(y_b - y_a)
                xs.append(x_a + t * (x_b - x_a))
        if len(xs) < 2:
            continue
        xs.sort()
        for i in range(0, len(xs) - 1, 2):
            xa, xb = int(round(xs[i])), int(round(xs[i + 1]))
            if xa > xb:
                xa, xb = xb, xa
            for x in range(xa, xb + 1):
                put(img, x, y, c)


def stroke_poly(img: Image.Image, pts: list[tuple[int, int]], c) -> None:
    n = len(pts)
    for i in range(n):
        x0, y0 = pts[i]
        x1, y1 = pts[(i + 1) % n]
        steps = max(abs(x1 - x0), abs(y1 - y0), 1)
        for s in range(steps + 1):
            t = s / float(steps)
            put(img, int(round(x0 + (x1 - x0) * t)), int(round(y0 + (y1 - y0) * t)), c)


def soft_ellipse(img: Image.Image, cx: int, cy: int, rx: int, ry: int, c, peak: float = 0.45) -> None:
    for y in range(cy - ry, cy + ry + 1):
        for x in range(cx - rx, cx + rx + 1):
            nx = (x - cx) / float(max(rx, 1))
            ny = (y - cy) / float(max(ry, 1))
            d = nx * nx + ny * ny
            if d > 1.0:
                continue
            put_blend(img, x, y, c, peak * (1.0 - d) * (1.0 - d))


def iso_chair(img: Image.Image, cx: int, cy: int, scale: float = 1.0) -> None:
    hw = max(5, int(round(8 * scale)))
    hd = max(2, int(round(3 * scale)))
    back_h = max(8, int(round(10 * scale)))
    for dx in range(-hw - 1, hw + 2):
        put(img, cx + dx, cy + hd + 2, FLOOR_DK)
    seat = [(cx - hw, cy), (cx, cy - hd), (cx + hw, cy), (cx, cy + hd)]
    fill_poly(img, seat, CHAIR_LT)
    stroke_poly(img, seat, OUTLINE)
    bx0, bx1 = cx - hw + 1, cx + hw - 1
    by1 = cy + hd
    by0 = by1 - back_h
    fill(img, bx0, by0, bx1, by1, OUTLINE)
    fill(img, bx0 + 1, by0 + 1, bx1 - 1, by1 - 1, CHAIR)
    fill(img, bx0 + 2, by0 + 2, bx1 - 2, by0 + 4, CHAIR_LT)
    vline(img, cx - hw + 2, cy + 1, cy + 6, OUTLINE)
    vline(img, cx + hw - 2, cy + 1, cy + 6, OUTLINE)


def iso_desk(
    img: Image.Image,
    cx: int,
    cy: int,
    half_w: int = 18,
    half_d: int = 9,
    h: int = 7,
    with_monitor: bool = False,
    with_chair: bool = True,
    with_keyboard: bool = False,
    lit_screen: bool = False,
) -> None:
    shadow = [
        (cx - half_w + 2, cy + 2),
        (cx, cy + half_d + 2),
        (cx + half_w - 2, cy + 2),
        (cx, cy + half_d + h + 2),
    ]
    fill_poly(img, shadow, FLOOR_DK)
    top = [(cx - half_w, cy), (cx, cy - half_d), (cx + half_w, cy), (cx, cy + half_d)]
    front = [(cx - half_w, cy), (cx, cy + half_d), (cx, cy + half_d + h), (cx - half_w, cy + h)]
    right = [(cx + half_w, cy), (cx, cy + half_d), (cx, cy + half_d + h), (cx + half_w, cy + h)]
    fill_poly(img, front, DESK_DK)
    fill_poly(img, right, DESK)
    fill_poly(img, top, DESK_LT)
    stroke_poly(img, top, OUTLINE)
    stroke_poly(img, front, OUTLINE)
    stroke_poly(img, right, OUTLINE)
    for lx, ly in ((cx - half_w + 2, cy + 1), (cx + half_w - 3, cy + 1)):
        vline(img, lx, ly, ly + h + 2, DESK_DK)
    if with_keyboard:
        kw, kd = max(5, half_w // 2), max(2, half_d // 3)
        kb = [(cx - kw, cy + 1), (cx, cy + 1 - kd), (cx + kw, cy + 1), (cx, cy + 1 + kd)]
        fill_poly(img, kb, OFFICE_DK)
        stroke_poly(img, kb, OUTLINE)
    if with_monitor:
        mx, my = cx, cy - half_d - 1
        fill(img, mx - 6, my - 12, mx + 6, my - 1, OUTLINE)
        fill(img, mx - 5, my - 11, mx + 5, my - 2, OFFICE_DK)
        screen_c = SCREEN if lit_screen else OFFICE_LT
        fill(img, mx - 4, my - 10, mx + 4, my - 3, screen_c)
        fill(img, mx - 1, my - 1, mx + 1, my + 1, OUTLINE)
        fill(img, mx - 3, my + 1, mx + 3, my + 2, DESK_DK)
        if lit_screen:
            soft_ellipse(img, mx, my - 4, 10, 6, SCREEN, 0.25)
    if with_chair:
        iso_chair(img, cx, cy + half_d + 10, scale=half_w / 18.0)


def paint_wall_floor(img: Image.Image, night: bool = False) -> None:
    if night:
        ceil = (0x10, 0x16, 0x22, 255)
        wall_l, wall_m, wall_r = (0x4E, 0x4C, 0x58, 255), (0x5A, 0x58, 0x64, 255), (0x46, 0x44, 0x50, 255)
        base = (0x3A, 0x38, 0x44, 255)
        floor_c, floor_dk, floor_lt = (0x2E, 0x26, 0x22, 255), (0x22, 0x1C, 0x18, 255), (0x38, 0x30, 0x28, 255)
        aisle = (0x36, 0x2E, 0x26, 255)
        carpet, carpet_lt, carpet_dk = (0x2A, 0x32, 0x3C, 255), (0x34, 0x3C, 0x48, 255), (0x20, 0x26, 0x30, 255)
    else:
        ceil = OFFICE
        wall_l, wall_m, wall_r = WALL, WALL_MID, WALL_DK
        base = WALL_BASE
        floor_c, floor_dk, floor_lt = FLOOR, FLOOR_DK, FLOOR_LT
        aisle = FLOOR_AISLE
        carpet, carpet_lt, carpet_dk = CARPET, CARPET_LT, CARPET_DK

    fill(img, 0, 0, 319, 16, ceil)
    # Ceiling beam / depth
    hline(img, 0, 319, 16, OFFICE_DK if not night else (0x08, 0x0C, 0x12, 255))
    fill(img, 0, 17, 319, 88, wall_m)
    fill(img, 0, 17, 28, 88, wall_l)
    fill(img, 250, 17, 319, 88, wall_r)
    # Soft vertical shade bands (room depth, not brick stickers)
    for x in (95, 175, 235):
        vline(img, x, 20, 82, wall_r if not night else (0x40, 0x3E, 0x4A, 255))
    for x in range(0, 320):
        yb = 84 + (1 if (x // 36) % 2 == 0 else 0)
        for y in range(yb, 90):
            put(img, x, y, base)
        put(img, x, 89, OFFICE_DK if not night else (0x0C, 0x0C, 0x12, 255))

    # Floor
    fill(img, 0, 90, 319, 179, floor_c)
    # Perspective plank hints converging slightly toward vanishing mid-right
    for y in range(98, 170, 12):
        hline(img, 2, 317, y, floor_dk)
        for x in range(10, 310, 40):
            put(img, x + ((y // 12) % 2) * 10, y + 1, floor_lt)
    fill(img, 0, 168, 319, 179, floor_dk)

    # Work carpet in DESK_SAFE (mid band) — readable zone without furniture
    for y in range(SAFE_Y0 + 4, min(SAFE_Y1 - 2, 150)):
        for x in range(SAFE_X0 + 4, SAFE_X1 - 4):
            # Soft edge falloff
            ex = min(x - (SAFE_X0 + 4), (SAFE_X1 - 5) - x, 8) / 8.0
            ey = min(y - (SAFE_Y0 + 4), (SAFE_Y1 - 3) - y, 8) / 8.0
            edge = min(ex, ey)
            if edge <= 0:
                continue
            c = carpet_lt if (x + y) % 17 == 0 else carpet
            put_blend(img, x, y, c, 0.55 * edge)
    # Faint corner ticks marking safe zone (for artists / debug, subtle in-game)
    for x, y in (
        (SAFE_X0 + 6, SAFE_Y0 + 6),
        (SAFE_X1 - 6, SAFE_Y0 + 6),
        (SAFE_X0 + 6, SAFE_Y1 - 8),
        (SAFE_X1 - 6, SAFE_Y1 - 8),
    ):
        put(img, x, y, carpet_dk)
        put(img, x + 1, y, carpet_dk)

    # Aisle to glass door (right)
    for i, y in enumerate(range(112, 156)):
        x0 = 250 - i * 2
        x1 = 308 - i
        for x in range(max(0, x0), min(319, x1) + 1):
            put(img, x, y, aisle if (x + y) % 5 else floor_lt)

    # Ceiling light fixtures
    for cx in (88, 168, 230):
        if night:
            fill(img, cx - 14, 4, cx + 14, 10, GOLD)
            hline(img, cx - 14, cx + 14, 3, OUTLINE)
            hline(img, cx - 14, cx + 14, 11, (0x40, 0x34, 0x20, 255))
            soft_ellipse(img, cx, 48, 42, 28, WARM, 0.38)
            soft_ellipse(img, cx, 100, 36, 22, WARM_SOFT, 0.22)
        else:
            fill(img, cx - 14, 4, cx + 14, 10, PAPER)
            hline(img, cx - 14, cx + 14, 3, OFFICE_LT)
            hline(img, cx - 14, cx + 14, 11, OFFICE_DK)
            soft_ellipse(img, cx, 42, 30, 18, PAPER, 0.12)


def paint_window(img: Image.Image, night: bool = False) -> None:
    x0, y0, x1, y1 = 12, 22, 98, 76
    if night:
        sky_top = (0x14, 0x1C, 0x32, 255)
        sky_mid = (0x10, 0x16, 0x28, 255)
        sky_lo = (0x0C, 0x12, 0x1E, 255)
        bld, bld2 = (0x28, 0x30, 0x40, 255), (0x1E, 0x24, 0x32, 255)
    else:
        sky_top, sky_mid, sky_lo = SKY_LT, SKY, SKY_LO
        bld, bld2 = BUILDING, BUILDING_DK

    rect_o(img, x0, y0, x1, y1, sky_mid)
    fill(img, x0 + 1, y0 + 1, x1 - 1, y0 + 14, sky_top)
    fill(img, x0 + 1, y0 + 15, x1 - 1, y0 + 34, sky_mid)
    fill(img, x0 + 1, y0 + 35, x1 - 1, y1 - 1, sky_lo)

    for bx, bw, bh, col in (
        (18, 16, 24, bld),
        (38, 20, 32, bld2),
        (62, 14, 20, bld),
        (78, 14, 28, bld2),
    ):
        top = y1 - 1 - bh
        fill(img, bx, top, bx + bw - 1, y1 - 1, col)
        # Window grid on buildings
        for wy in range(top + 3, y1 - 2, 5):
            for wx in range(bx + 2, bx + bw - 2, 4):
                if night:
                    put(img, wx, wy, GOLD if (wx + wy) % 7 else WARM)
                else:
                    put(img, wx, wy, SKY_LT if (wx + wy) % 5 else PAPER)

    if night:
        # Extra warm city glow + billboard
        soft_ellipse(img, 70, 48, 28, 16, WARM, 0.2)
        fill(img, 80, 28, 92, 40, OFFICE_LT)
        fill(img, 82, 30, 90, 38, SCREEN)
        put_blend(img, 86, 34, WHITE, 0.5)

    vline(img, 55, y0, y1, OUTLINE)
    hline(img, x0, x1, 50, OUTLINE)
    # Iso sill
    fill(img, x0 - 2, y1, x1 + 4, y1 + 3, DESK_LT)
    fill(img, x0 - 2, y1 + 4, x1 + 2, y1 + 7, DESK_DK)
    hline(img, x0 - 2, x1 + 4, y1, OUTLINE)


def paint_brand_mark(img: Image.Image) -> None:
    fill(img, 138, 26, 186, 36, OFFICE_DK)
    fill(img, 140, 27, 168, 35, ORANGE)
    fill(img, 172, 27, 184, 35, GREEN)
    # Thin underline accent
    hline(img, 140, 184, 37, ORANGE)


def paint_wall_shelf(img: Image.Image, night: bool = False) -> None:
    """Back-wall shelf ABOVE desk safe band — ambient only, no mid-floor desks."""
    # Shelf sits on wall (y ~60–70), above SAFE_Y0=72
    fill(img, 112, 58, 236, 62, DESK_DK)
    fill(img, 112, 56, 236, 57, DESK_LT)
    hline(img, 112, 236, 55, OUTLINE)
    hline(img, 112, 236, 62, OUTLINE)
    # Binders / boxes
    for x, c in ((118, ORANGE), (132, GREEN), (146, OFFICE_LT), (160, RED), (174, OFFICE), (188, SCREEN_DK)):
        fill(img, x, 46, x + 8, 55, OUTLINE)
        fill(img, x + 1, 47, x + 7, 54, c)
    if night:
        soft_ellipse(img, 174, 52, 40, 10, WARM_SOFT, 0.15)


def paint_edge_furniture(img: Image.Image, night: bool = False) -> None:
    """Furniture only on edges — keeps DESK_SAFE mid carpet clear."""
    # Window-side counter (coffee prop target ~5%,46%) — left edge
    iso_desk(
        img, 38, 118, half_w=15, half_d=7, h=8,
        with_monitor=False, with_chair=False, with_keyboard=False,
    )
    # Meeting / reception slab near glass door — right edge of aisle
    iso_desk(
        img, 268, 128, half_w=14, half_d=7, h=7,
        with_monitor=False, with_chair=True, with_keyboard=False,
    )
    # Single ambient monitor desk tucked under shelf-right, still near wall (cy~78 top of safe)
    # Keep cy low so slab mostly overlaps wall/baseboard, not mid carpet
    iso_desk(
        img, 210, 78, half_w=16, half_d=7, h=6,
        with_monitor=True, with_chair=False, with_keyboard=False, lit_screen=night,
    )


def paint_glass_door(img: Image.Image, night: bool = False) -> None:
    x0, y0, x1, y1 = 274, 28, 316, 112
    fill(img, x0, y0, x1, y1, OFFICE_DK)
    glass = GLASS_IN if not night else (0x4A, 0x5A, 0x68, 255)
    fill(img, x0 + 2, y0 + 2, x1 - 2, y1 - 2, glass)
    fill(img, x0 + 4, y0 + 4, x1 - 4, y0 + 14, GLASS if not night else (0x5A, 0x70, 0x80, 255))
    # Meeting table hint inside glass
    fill(img, x0 + 8, 70, x1 - 8, 78, DESK_DK if not night else DESK)
    if night:
        soft_ellipse(img, (x0 + x1) // 2, 60, 18, 14, WARM, 0.3)
        fill(img, x0 + 10, 48, x0 + 18, 54, SCREEN)
    vline(img, x0, y0, y1, OUTLINE)
    vline(img, x1, y0, y1, OUTLINE)
    hline(img, x0, x1, y0, OUTLINE)
    hline(img, x0, x1, y1, OUTLINE)
    fill(img, x0 + 3, 72, x0 + 5, 86, OFFICE_LT)
    put(img, x0 + 6, 78, GOLD)
    fill(img, x0 - 10, y1 - 2, x1, y1 + 8, FLOOR_DK)
    fill(img, x0 - 8, y1, x1 - 2, y1 + 4, FLOOR_AISLE)
    hline(img, x0 - 10, x1, y1 + 8, OUTLINE)


def paint_baked_plants_hint(img: Image.Image) -> None:
    """Tiny wall-corner leaf hint; full plants are OfficeDecor sprites."""
    # Left of window sill
    put(img, 8, 80, PLANT)
    put(img, 9, 79, PLANT_LT)
    put(img, 10, 80, PLANT)
    # Near door jamb
    put(img, 270, 108, PLANT)
    put(img, 271, 107, PLANT_LT)


def paint_day_office() -> Image.Image:
    img = Image.new("RGBA", (320, 180), (0, 0, 0, 255))
    paint_wall_floor(img, night=False)
    paint_window(img, night=False)
    paint_brand_mark(img)
    paint_wall_shelf(img, night=False)
    paint_glass_door(img, night=False)
    paint_edge_furniture(img, night=False)
    paint_baked_plants_hint(img)
    return img


def paint_night_office() -> Image.Image:
    img = Image.new("RGBA", (320, 180), (0, 0, 0, 255))
    paint_wall_floor(img, night=True)
    paint_window(img, night=True)
    paint_brand_mark(img)
    paint_wall_shelf(img, night=True)
    paint_glass_door(img, night=True)
    paint_edge_furniture(img, night=True)
    paint_baked_plants_hint(img)
    # Extra screen-spill on mid carpet (suggests workstations without drawing desks)
    soft_ellipse(img, 120, 110, 24, 14, SCREEN, 0.12)
    soft_ellipse(img, 180, 118, 22, 12, SCREEN, 0.1)
    return img


# --- Decor atlas (P1 overlays) -------------------------------------------------

def paint_decor_plant() -> Image.Image:
    img = Image.new("RGBA", (24, 32), (0, 0, 0, 0))
    # Pot
    fill(img, 6, 22, 17, 30, OUTLINE)
    fill(img, 7, 23, 16, 29, DESK_DK)
    fill(img, 8, 24, 15, 26, DESK)
    # Leaves
    for pts, c in (
        ([(12, 4), (6, 14), (12, 12), (18, 14)], PLANT),
        ([(12, 6), (8, 16), (12, 14), (16, 16)], PLANT_LT),
        ([(12, 8), (10, 18), (14, 18)], GREEN),
    ):
        fill_poly(img, pts, c)
        stroke_poly(img, pts, OUTLINE)
    return img


def paint_decor_poster() -> Image.Image:
    img = Image.new("RGBA", (28, 20), (0, 0, 0, 0))
    fill(img, 1, 1, 26, 18, OUTLINE)
    fill(img, 2, 2, 25, 17, PAPER)
    fill(img, 4, 4, 23, 8, ORANGE)
    fill(img, 4, 10, 14, 15, OFFICE_LT)
    fill(img, 16, 10, 23, 15, GREEN)
    return img


def paint_decor_light_strip() -> Image.Image:
    img = Image.new("RGBA", (48, 8), (0, 0, 0, 0))
    fill(img, 0, 2, 47, 5, OUTLINE)
    fill(img, 1, 3, 46, 4, GOLD)
    for x in range(4, 44, 8):
        put(img, x, 3, WARM)
        put(img, x + 1, 4, PAPER)
    return img


def save_decor(name: str, img: Image.Image) -> None:
    export = ROOT / "art" / "export" / "props" / name
    godot = ROOT / "game" / "assets" / "props" / name
    export.parent.mkdir(parents=True, exist_ok=True)
    godot.parent.mkdir(parents=True, exist_ok=True)
    img.save(export)
    img.save(godot)
    img.resize((img.width * 4, img.height * 4), Image.Resampling.NEAREST).save(
        export.with_name(export.stem + "_x4.png")
    )


# Back-compat aliases
def paint_wall_floor_legacy(img: Image.Image) -> None:
    paint_wall_floor(img, night=False)


def paint_props(_img: Image.Image) -> None:
    pass


def paint_reception(_img: Image.Image) -> None:
    pass


def paint_desk(_img: Image.Image, *_a, **_k) -> None:
    pass


def paint_meeting(_img: Image.Image) -> None:
    pass


def paint_brand(img: Image.Image) -> None:
    paint_brand_mark(img)


def paint_clock(_img: Image.Image) -> None:
    pass


def paint_empty_desks(img: Image.Image) -> None:
    paint_edge_furniture(img, night=False)


def paint_iso_desks(img: Image.Image) -> None:
    paint_edge_furniture(img, night=False)


def paint_side_counter(_img: Image.Image) -> None:
    pass


def main() -> None:
    img = paint_day_office()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT)
    img.resize((1280, 720), Image.Resampling.NEAREST).save(OUT_X4)
    GODOT.parent.mkdir(parents=True, exist_ok=True)
    img.save(GODOT)

    night = paint_night_office()
    night_out = ROOT / "art" / "export" / "scene" / "sc_office_night.png"
    night_x4 = ROOT / "art" / "export" / "scene" / "sc_office_night_x4.png"
    night_godot = ROOT / "game" / "assets" / "scene" / "sc_office_night.png"
    night.save(night_out)
    night.resize((1280, 720), Image.Resampling.NEAREST).save(night_x4)
    night.save(night_godot)

    save_decor("decor_plant.png", paint_decor_plant())
    save_decor("decor_poster.png", paint_decor_poster())
    save_decor("decor_light_strip.png", paint_decor_light_strip())

    SRC_NOTE.parent.mkdir(parents=True, exist_ok=True)
    SRC_NOTE.write_text(
        "# sc_office P1 说明\n\n"
        "- 尺寸：320×180，最近邻放大\n"
        "- **P1 氛围**：墙地对比、窗外星城、顶灯光池（夜景冷暖）\n"
        "- **DESK_SAFE 留空**：约 x26–294 / y72–154 为地毯工位区，不画死桌椅\n"
        "- 边缘家具：窗边柜台、玻璃门会议区、墙下单桌；墙架在安全区上方\n"
        "- Decor  overlay：`decor_plant` / `decor_poster` / `decor_light_strip`\n"
        "- 调色板：`art/palette/studio_cashflow.gpl`\n"
        "- 源脚本：`tools/paint_sc_office.py`\n"
        "- 导出：`art/export/scene/sc_office*.png` + props decor_*\n",
        encoding="utf-8",
    )
    print("SC_office P1 day+night+decor written:", OUT)


if __name__ == "__main__":
    main()

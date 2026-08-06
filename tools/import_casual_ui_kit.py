#!/usr/bin/env python3
"""Import casual UI kit style into game/assets/ui (buttons + icons).

Source reference: art/refs/ref_casual_ui_kit.png
- Primary/ghost buttons: painted to match kit bevel (blank face for game labels)
- Resource icons: cropped from kit where possible; tabs/week/cert painted to match
- Does NOT replace dark ui_frame / card_bg / ui_modal_panel (keeps HUD readable)
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export" / "ui"
GODOT = ROOT / "game" / "assets" / "ui"
KIT = ROOT / "art" / "refs" / "ref_casual_ui_kit.png"

OUTLINE = (58, 32, 18, 255)


def save(name: str, img: Image.Image) -> None:
    EXPORT.mkdir(parents=True, exist_ok=True)
    GODOT.mkdir(parents=True, exist_ok=True)
    img.save(EXPORT / name)
    img.save(GODOT / name)
    print("wrote", name, img.size)


def paint_kit_btn(kind: str = "primary", tw: int = 72, th: int = 24) -> Image.Image:
    scale = 4
    W, H = tw * scale, th * scale
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if kind == "primary":
        rim, face, hi, mid, lo = (
            OUTLINE,
            (245, 175, 40, 255),
            (255, 230, 120, 255),
            (255, 200, 60, 255),
            (180, 100, 20, 255),
        )
    else:
        rim, face, hi, mid, lo = (
            OUTLINE,
            (150, 145, 140, 255),
            (185, 180, 175, 255),
            (160, 155, 150, 255),
            (110, 105, 100, 255),
        )
    r = H // 2
    d.rounded_rectangle((0, 0, W - 1, H - 1), radius=r, fill=rim)
    inset = max(2, scale)
    d.rounded_rectangle((inset, inset, W - 1 - inset, H - 1 - inset), radius=max(1, r - inset), fill=face)
    d.rounded_rectangle(
        (inset + scale, inset + scale, W - 1 - inset - scale, H // 2),
        radius=max(1, r // 2),
        fill=hi,
    )
    d.rounded_rectangle(
        (inset + scale, H // 3, W - 1 - inset - scale, H // 2 + scale),
        radius=2,
        fill=mid,
    )
    d.rounded_rectangle(
        (inset + scale, H * 2 // 3, W - 1 - inset - scale, H - 1 - inset - scale // 2),
        radius=max(1, r // 3),
        fill=lo,
    )
    return img.resize((tw, th), Image.Resampling.LANCZOS)


def btn_states(base: Image.Image) -> tuple[Image.Image, Image.Image, Image.Image]:
    n = base
    hov = ImageEnhance.Brightness(n).enhance(1.12)
    pr = ImageEnhance.Brightness(n).enhance(0.8)
    canvas = Image.new("RGBA", n.size, (0, 0, 0, 0))
    canvas.paste(pr, (0, 1), pr)
    return n, hov, canvas


def icon_crop(kit: Image.Image, box: tuple[int, int, int, int], size: int) -> Image.Image:
    c = kit.crop(box).convert("RGBA")
    p = c.load()
    w, h = c.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = p[x, y]
            if r > 210 and 90 < g < 180 and b < 100:
                p[x, y] = (0, 0, 0, 0)
    bb = c.getbbox()
    if bb:
        c = c.crop(bb)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    c = c.resize((size, size), Image.Resampling.LANCZOS)
    out.paste(c, (0, 0), c)
    return out


def paint_icon(kind: str, size: int = 16) -> Image.Image:
    import math

    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size - 1
    o = OUTLINE
    if kind == "cash":
        d.ellipse((0, 0, s, s), fill=o)
        d.ellipse((1, 1, s - 1, s - 1), fill=(240, 180, 40, 255))
        d.ellipse((3, 3, s - 3, s - 3), fill=(255, 220, 80, 255))
        d.ellipse((4, 4, s - 4, s - 4), outline=(180, 110, 20, 255))
        cx = size // 2
        d.line((cx, 5, cx, s - 5), fill=o, width=1)
    elif kind == "lives":
        d.ellipse((1, 2, size // 2 + 1, size // 2 + 3), fill=(230, 70, 70, 255), outline=o)
        d.ellipse((size // 2 - 2, 2, s - 1, size // 2 + 3), fill=(230, 70, 70, 255), outline=o)
        d.polygon(
            [(2, size // 2), (size // 2, s - 1), (s - 2, size // 2), (size // 2, size // 2 + 1)],
            fill=(230, 70, 70, 255),
            outline=o,
        )
        d.point((4, 5), fill=(255, 200, 200, 255))
    elif kind == "rep":
        cx = cy = size / 2
        pts = []
        for i in range(10):
            ang = -math.pi / 2 + i * math.pi / 5
            rr = (size * 0.45) if i % 2 == 0 else (size * 0.2)
            pts.append((cx + rr * math.cos(ang), cy + rr * math.sin(ang)))
        d.polygon(pts, fill=(255, 200, 50, 255), outline=o)
    elif kind == "energy":
        d.polygon(
            [(9, 1), (4, 7), (8, 7), (6, 15), (13, 6), (9, 6)],
            fill=(255, 210, 40, 255),
            outline=o,
        )
    elif kind == "week":
        d.rounded_rectangle((1, 2, s - 1, s - 1), 3, fill=(245, 230, 200, 255), outline=o, width=1)
        d.rectangle((1, 2, s - 1, size // 3 + 1), fill=(220, 90, 70, 255), outline=o)
        for i in range(2):
            for j in range(2):
                d.rectangle((3 + i * 5, size // 3 + 3 + j * 4, 5 + i * 5, size // 3 + 5 + j * 4), fill=o)
    elif kind == "cert":
        d.ellipse((1, 1, s - 1, s - 1), fill=(70, 160, 220, 255), outline=o)
        d.ellipse((4, 4, s - 4, s - 4), fill=(120, 190, 240, 255))
    elif kind == "tab_leads":
        d.rounded_rectangle((2, 1, s - 2, s - 1), 2, fill=(245, 230, 200, 255), outline=o)
        for yy in (5, 8, 11):
            d.line((4, yy, s - 4, yy), fill=(140, 100, 70, 255))
    elif kind == "tab_projects":
        d.rounded_rectangle((2, 4, s - 2, s - 1), 2, fill=(150, 100, 55, 255), outline=o)
        d.arc((3, 1, s - 3, 10), 200, 340, fill=o, width=2)
    elif kind == "tab_people":
        d.ellipse((4, 1, s - 4, size // 2), fill=(240, 200, 160, 255), outline=o)
        d.pieslice((2, size // 2 - 1, s - 2, s), 0, 180, fill=(90, 150, 210, 255), outline=o)
    elif kind == "tab_rnd":
        d.ellipse((2, 2, s - 2, s - 2), fill=(190, 190, 200, 255), outline=o)
        d.ellipse((size // 2 - 2, size // 2 - 2, size // 2 + 2, size // 2 + 2), fill=(50, 40, 30, 255))
    elif kind == "tab_log":
        d.rounded_rectangle((2, 4, s - 2, s - 2), 2, fill=(250, 245, 235, 255), outline=o)
        d.polygon([(2, 5), (size // 2, 1), (s - 2, 5)], fill=(220, 80, 70, 255), outline=o)
    return img


def main() -> None:
    n, h, p = btn_states(paint_kit_btn("primary"))
    save("ui_btn_normal.png", n)
    save("ui_btn_hover.png", h)
    save("ui_btn_pressed.png", p)
    gn, gh, gp = btn_states(paint_kit_btn("ghost"))
    save("ui_btn_ghost_normal.png", gn)
    save("ui_btn_ghost_hover.png", gh)
    save("ui_btn_ghost_pressed.png", gp)

    # Icons painted in kit style (crops from sheet are too lossy at 16px).
    save("icon_cash_16.png", paint_icon("cash", 16))
    save("icon_cash.png", paint_icon("cash", 12))
    save("icon_lives.png", paint_icon("lives", 16))
    save("icon_rep_16.png", paint_icon("rep", 16))
    save("icon_rep.png", paint_icon("rep", 12))
    save("icon_energy.png", paint_icon("energy", 16))
    for kind, fn in [
        ("week", "icon_week.png"),
        ("cert", "icon_cert.png"),
        ("tab_leads", "icon_tab_leads.png"),
        ("tab_projects", "icon_tab_projects.png"),
        ("tab_people", "icon_tab_people.png"),
        ("tab_rnd", "icon_tab_rnd.png"),
        ("tab_log", "icon_tab_log.png"),
    ]:
        save(fn, paint_icon(kind, 16))

    toast = Image.new("RGBA", (96, 20), (0, 0, 0, 0))
    d = ImageDraw.Draw(toast)
    d.rounded_rectangle((0, 0, 95, 19), radius=8, fill=(70, 42, 28, 230), outline=(40, 22, 12, 255), width=2)
    d.rounded_rectangle((2, 2, 93, 7), radius=4, fill=(95, 60, 40, 180))
    save("chip_toast.png", toast)

    cell = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(cell)
    d.rounded_rectangle((0, 0, 47, 47), 8, fill=(235, 210, 160, 255), outline=(180, 120, 40, 255), width=3)
    d.rounded_rectangle((3, 3, 44, 10), 4, fill=(250, 230, 180, 255))
    save("ui_ach_cell.png", cell)
    print("done — ui_frame/card_bg/modal untouched")


if __name__ == "__main__":
    main()

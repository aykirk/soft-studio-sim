#!/usr/bin/env python3
"""Generate P0 pixel placeholders matching art/ART_BRIEF.md palette.

Run:  .venv/bin/python tools/gen_pixel_art.py
Output: art/export/**/*.png  (nearest-neighbor friendly, limited palette)
Artist workflow: open these in Aseprite → File → Replace / redraw on top → save .aseprite to art/src/
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "art" / "export"
PALETTE_DIR = ROOT / "art" / "palette"

# Official brief colors + supporting tones (keep ≤ 32)
C = {
    "office": (0x2B, 0x3A, 0x4A, 255),
    "office_dk": (0x1E, 0x29, 0x34, 255),
    "office_lt": (0x3D, 0x50, 0x64, 255),
    "orange": (0xE8, 0x7B, 0x2C, 255),
    "green": (0x3F, 0xA6, 0x6B, 255),
    "red": (0xD9, 0x4A, 0x4A, 255),
    "paper": (0xF4, 0xF0, 0xE8, 255),
    "paper_dk": (0xD8, 0xD0, 0xC0, 255),
    "outline": (0x14, 0x18, 0x1C, 255),
    "skin": (0xE8, 0xC4, 0xA0, 255),
    "hair_dk": (0x3A, 0x2A, 0x22, 255),
    "hair_br": (0x6B, 0x42, 0x2E, 255),
    "shirt_b": (0x4A, 0x7A, 0xB0, 255),
    "shirt_g": (0x5A, 0x8A, 0x6A, 255),
    "shirt_p": (0x8A, 0x6A, 0xA0, 255),
    "desk": (0x8B, 0x6B, 0x4A, 255),
    "screen": (0x7E, 0xC8, 0xE8, 255),
    "floor": (0x5A, 0x4A, 0x3A, 255),
    "wall": (0xC8, 0xC0, 0xB0, 255),
    "glass": (0xA8, 0xD0, 0xE0, 180),
    "plant": (0x3A, 0x8A, 0x4A, 255),
    "trans": (0, 0, 0, 0),
    "gold": (0xE0, 0xC0, 0x40, 255),
    "white": (0xFF, 0xFF, 0xFF, 255),
}


def new_img(w: int, h: int) -> Image.Image:
    return Image.new("RGBA", (w, h), C["trans"])


def px(draw: ImageDraw.ImageDraw, xy, color) -> None:
    draw.point(xy, fill=color)


def rect(draw: ImageDraw.ImageDraw, box, color, outline=None) -> None:
    draw.rectangle(box, fill=color, outline=outline)


def save(img: Image.Image, rel: str) -> None:
    path = EXPORT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "PNG")
    print("wrote", path.relative_to(ROOT))


def gen_palette_gpl() -> None:
    colors = [
        ("office", C["office"]),
        ("office_dk", C["office_dk"]),
        ("office_lt", C["office_lt"]),
        ("orange", C["orange"]),
        ("green", C["green"]),
        ("red", C["red"]),
        ("paper", C["paper"]),
        ("paper_dk", C["paper_dk"]),
        ("outline", C["outline"]),
        ("skin", C["skin"]),
        ("hair_dk", C["hair_dk"]),
        ("hair_br", C["hair_br"]),
        ("shirt_b", C["shirt_b"]),
        ("shirt_g", C["shirt_g"]),
        ("shirt_p", C["shirt_p"]),
        ("desk", C["desk"]),
        ("screen", C["screen"]),
        ("floor", C["floor"]),
        ("wall", C["wall"]),
        ("plant", C["plant"]),
        ("gold", C["gold"]),
    ]
    lines = ["GIMP Palette", "Name: StudioCashflow", "Columns: 8", "#"]
    for name, col in colors:
        lines.append(f"{col[0]:3d} {col[1]:3d} {col[2]:3d}\t{name}")
    PALETTE_DIR.mkdir(parents=True, exist_ok=True)
    (PALETTE_DIR / "studio_cashflow.gpl").write_text("\n".join(lines) + "\n", encoding="utf-8")
    # also a swatch strip PNG
    strip = new_img(len(colors) * 8, 8)
    d = ImageDraw.Draw(strip)
    for i, (_, col) in enumerate(colors):
        rect(d, [i * 8, 0, i * 8 + 7, 7], col)
    strip.save(PALETTE_DIR / "studio_cashflow_swatch.png")
    print("wrote palette")


def gen_ui_frame() -> None:
    # 48x48 nine-slice friendly panel
    img = new_img(48, 48)
    d = ImageDraw.Draw(img)
    rect(d, [0, 0, 47, 47], C["outline"])
    rect(d, [1, 1, 46, 46], C["paper"])
    rect(d, [2, 2, 45, 45], C["paper_dk"])
    rect(d, [3, 3, 44, 44], C["paper"])
    # corner markers for 9-slice (12px margins)
    for x, y in [(0, 0), (35, 0), (0, 35), (35, 35)]:
        rect(d, [x, y, x + 11, y + 11], C["outline"])
        rect(d, [x + 1, y + 1, x + 10, y + 10], C["orange"] if x == 0 and y == 0 else C["paper"])
    save(img, "ui/ui_frame.png")


def gen_buttons() -> None:
    for state, fill, border in [
        ("normal", C["orange"], C["outline"]),
        ("hover", C["gold"], C["outline"]),
        ("pressed", C["office_dk"], C["orange"]),
    ]:
        img = new_img(72, 20)
        d = ImageDraw.Draw(img)
        rect(d, [0, 0, 71, 19], border)
        rect(d, [1, 1, 70, 18], fill)
        # highlight line
        if state != "pressed":
            rect(d, [2, 2, 69, 3], C["paper"])
        save(img, f"ui/ui_btn_{state}.png")


def gen_icons() -> None:
    # cash
    img = new_img(12, 12)
    d = ImageDraw.Draw(img)
    rect(d, [1, 2, 10, 9], C["outline"])
    rect(d, [2, 3, 9, 8], C["green"])
    rect(d, [4, 4, 7, 7], C["paper"])
    save(img, "ui/icon_cash.png")
    # reputation
    img = new_img(12, 12)
    d = ImageDraw.Draw(img)
    rect(d, [5, 1, 6, 2], C["outline"])
    rect(d, [3, 3, 8, 8], C["outline"])
    rect(d, [4, 4, 7, 7], C["gold"])
    save(img, "ui/icon_rep.png")
    # energy
    img = new_img(12, 12)
    d = ImageDraw.Draw(img)
    # bolt-ish
    pts = [(6, 1), (3, 6), (5, 6), (4, 10), (9, 4), (7, 4), (8, 1)]
    d.polygon(pts, fill=C["orange"], outline=C["outline"])
    save(img, "ui/icon_energy.png")


def gen_card_bg() -> None:
    img = new_img(120, 64)
    d = ImageDraw.Draw(img)
    rect(d, [0, 0, 119, 63], C["outline"])
    rect(d, [1, 1, 118, 62], C["paper"])
    rect(d, [2, 2, 117, 14], C["office"])
    rect(d, [4, 4, 34, 12], C["office_lt"])  # avatar slot
    rect(d, [38, 5, 110, 11], C["paper_dk"])  # title bar
    rect(d, [4, 18, 115, 28], C["paper_dk"])
    rect(d, [4, 32, 115, 48], C["paper_dk"])
    rect(d, [4, 52, 40, 60], C["green"])
    rect(d, [44, 52, 80, 60], C["red"])
    save(img, "ui/card_bg.png")


def _draw_char(img: Image.Image, shirt, hair, frame: int = 0) -> None:
    d = ImageDraw.Draw(img)
    # body 16x24
    # head
    rect(d, [4, 2, 11, 8], C["outline"])
    rect(d, [5, 3, 10, 7], C["skin"])
    rect(d, [5, 2, 10, 3], hair)
    # eyes
    px(d, (6, 5), C["outline"])
    px(d, (9, 5), C["outline"])
    # torso
    rect(d, [3, 9, 12, 16], C["outline"])
    rect(d, [4, 10, 11, 15], shirt)
    # arms
    arm_y = 11 + (1 if frame else 0)
    rect(d, [1, arm_y, 3, arm_y + 5], C["outline"])
    rect(d, [2, arm_y + 1, 3, arm_y + 4], C["skin"])
    rect(d, [12, arm_y, 14, arm_y + 5], C["outline"])
    rect(d, [12, arm_y + 1, 13, arm_y + 4], C["skin"])
    # legs
    leg = 1 if frame else 0
    rect(d, [4, 17, 6, 22], C["outline"])
    rect(d, [5, 18, 6, 21], C["office_dk"])
    rect(d, [9, 17 + leg, 11, 22 + leg], C["outline"])
    rect(d, [9, 18 + leg, 10, 21 + leg], C["office_dk"])


def gen_chars() -> None:
    specs = [
        ("ch_sales", C["shirt_b"], C["hair_br"]),
        ("ch_dev", C["shirt_g"], C["hair_dk"]),
        ("ch_qa", C["shirt_p"], C["hair_br"]),
    ]
    for name, shirt, hair in specs:
        sheet = new_img(32, 24)  # 2 frames side by side
        for f in range(2):
            frame = new_img(16, 24)
            _draw_char(frame, shirt, hair, f)
            sheet.paste(frame, (f * 16, 0), frame)
            save(frame, f"chars/{name}_f{f}.png")
        save(sheet, f"chars/{name}_sheet.png")


def gen_clients() -> None:
    # 32x32 portrait busts
    variants = [
        ("cl_startup", C["orange"], C["hair_dk"], "hoodie vibe"),
        ("cl_traditional", C["office"], C["hair_br"], "suit"),
        ("cl_gov", C["red"], C["hair_dk"], "formal"),
    ]
    for name, accent, hair, _ in variants:
        img = new_img(32, 32)
        d = ImageDraw.Draw(img)
        rect(d, [0, 0, 31, 31], C["outline"])
        rect(d, [1, 1, 30, 30], C["paper"])
        # head
        rect(d, [10, 4, 21, 16], C["outline"])
        rect(d, [11, 5, 20, 15], C["skin"])
        rect(d, [11, 4, 20, 7], hair)
        px(d, (13, 10), C["outline"])
        px(d, (18, 10), C["outline"])
        # shoulders
        rect(d, [6, 18, 25, 30], C["outline"])
        rect(d, [7, 19, 24, 29], accent)
        # badge
        rect(d, [14, 22, 17, 25], C["gold"])
        save(img, f"clients/{name}.png")


def gen_office() -> None:
    img = new_img(320, 180)
    d = ImageDraw.Draw(img)
    # wall / floor
    rect(d, [0, 0, 319, 110], C["wall"])
    rect(d, [0, 111, 319, 179], C["floor"])
    # ceiling strip
    rect(d, [0, 0, 319, 12], C["office"])
    # window band
    rect(d, [20, 20, 100, 70], C["outline"])
    rect(d, [21, 21, 99, 69], C["screen"])
    rect(d, [60, 21, 61, 69], C["outline"])
    rect(d, [21, 45, 99, 46], C["outline"])
    # left reception desk
    rect(d, [8, 90, 70, 120], C["outline"])
    rect(d, [9, 91, 69, 119], C["desk"])
    rect(d, [20, 80, 40, 90], C["orange"])  # sign
    # middle desks row
    for i, x in enumerate([100, 150, 200]):
        rect(d, [x, 95, x + 40, 125], C["outline"])
        rect(d, [x + 1, 96, x + 39, 124], C["desk"])
        # dual monitors
        rect(d, [x + 6, 78, x + 18, 94], C["outline"])
        rect(d, [x + 7, 79, x + 17, 93], C["screen"])
        rect(d, [x + 22, 78, x + 34, 94], C["outline"])
        rect(d, [x + 23, 79, x + 33, 93], C["screen"])
        # chair hint
        rect(d, [x + 12, 126, x + 28, 140], C["office_dk"])
    # right meeting glass room
    rect(d, [250, 40, 312, 130], C["outline"])
    rect(d, [251, 41, 311, 129], (0xA8, 0xD0, 0xE0, 120))
    rect(d, [260, 100, 300, 118], C["desk"])
    # plant
    rect(d, [280, 150, 290, 170], C["desk"])
    rect(d, [275, 135, 295, 155], C["plant"])
    # coffee machine
    rect(d, [75, 150, 95, 172], C["outline"])
    rect(d, [76, 151, 94, 171], C["office_lt"])
    rect(d, [80, 155, 90, 160], C["orange"])
    # floor shadow line
    rect(d, [0, 110, 319, 111], C["office_dk"])
    # brand plaque
    rect(d, [120, 16, 200, 28], C["outline"])
    rect(d, [121, 17, 199, 27], C["office"])
    rect(d, [130, 19, 190, 25], C["orange"])
    save(img, "scene/sc_office.png")
    # 4x preview for artist reference
    preview = img.resize((1280, 720), Image.Resampling.NEAREST)
    preview.save(EXPORT / "scene" / "sc_office_x4.png")
    print("wrote scene/sc_office_x4.png")


def gen_aseprite_readme() -> None:
    text = """# Aseprite 源文件目录

把对应 PNG 用 Aseprite 打开后另存为同名 `.aseprite`：

1. File → Open → `../export/...png`
2. Sprite → Color Mode 保持 RGBA
3. 面板 → Palettes → Load Palette → `../palette/studio_cashflow.gpl`
4. 重绘 / 细化后 Save As 到本目录

建议源文件：
- ui_frame.aseprite
- ui_btn.aseprite（3 帧：normal/hover/pressed）
- icons.aseprite
- card_bg.aseprite
- ch_sales.aseprite / ch_dev.aseprite / ch_qa.aseprite（各 2 帧）
- cl_*.aseprite
- sc_office.aseprite
"""
    (ROOT / "art" / "src" / "README.md").write_text(text, encoding="utf-8")


def main() -> None:
    gen_palette_gpl()
    gen_ui_frame()
    gen_buttons()
    gen_icons()
    gen_card_bg()
    gen_chars()
    gen_clients()
    gen_office()
    gen_aseprite_readme()
    print("P0 pixel placeholders done.")


if __name__ == "__main__":
    main()

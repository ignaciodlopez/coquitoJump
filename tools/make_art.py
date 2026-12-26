"""Genera todo el arte del juego en assets/ (arte original).

Uso:  python tools/make_art.py
"""
import os
import random

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
SPRITES = os.path.join(ROOT, "sprites")
FONTS = os.path.join(ROOT, "fonts")

CLEAR = (0, 0, 0, 0)
BLACK = (14, 12, 22, 255)
RIM = (170, 156, 232, 255)
YELLOW = (255, 214, 46, 255)
PINK = (232, 122, 150, 255)


def save(img, name):
    img.save(os.path.join(SPRITES, name))


# ---------------------------------------------------------------- gatito

FRAME_W, FRAME_H = 32, 32
WING_TIPS = [(-7, -12), (-10, -4), (-8, 5), (-10, -4)]  # arriba, medio, abajo, medio

SKINS = [
    {"eyes": YELLOW},
    {"eyes": (90, 245, 130, 255)},
    {"eyes": YELLOW, "scarf": (222, 58, 72, 255)},
    {"eyes": (110, 205, 255, 255), "hat": True},
    {"eyes": (255, 150, 60, 255), "crown": True, "scarf": (120, 80, 200, 255)},
]


def rim(img, color=RIM):
    """Contorno claro de 1 px para que la silueta destaque."""
    alpha = img.getchannel("A")
    grown = alpha.filter(ImageFilter.MaxFilter(3))
    out = Image.new("RGBA", img.size, CLEAR)
    out.paste(Image.new("RGBA", img.size, color), (0, 0), grown)
    out.alpha_composite(img)
    return out


def cat_frame(skin, frame, crashed=False):
    cx, cy = 16, 18
    wx, wy = WING_TIPS[frame]

    back = Image.new("RGBA", (FRAME_W, FRAME_H), CLEAR)
    d = ImageDraw.Draw(back)
    # cola
    sway = [0, 1, 2, 1][frame]
    d.line([(cx - 7, cy + 4), (cx - 12, cy + 2 + sway), (cx - 13, cy - 4 + sway)], fill=BLACK, width=3)
    back = rim(back)

    body = Image.new("RGBA", (FRAME_W, FRAME_H), CLEAR)
    d = ImageDraw.Draw(body)
    d.ellipse([cx - 10, cy - 8, cx + 10, cy + 9], fill=BLACK)
    d.polygon([(cx - 8, cy - 4), (cx - 7, cy - 13), (cx - 1, cy - 7)], fill=BLACK)
    d.polygon([(cx + 2, cy - 7), (cx + 8, cy - 13), (cx + 9, cy - 4)], fill=BLACK)
    body = rim(body)
    d = ImageDraw.Draw(body)
    d.point([(cx - 6, cy - 9), (cx - 6, cy - 8), (cx + 7, cy - 9), (cx + 7, cy - 8)], fill=PINK)

    eyes = skin["eyes"]
    for ex in (cx - 1, cx + 6):
        if crashed:
            d.line([(ex - 1, cy - 4), (ex + 2, cy - 1)], fill=eyes)
            d.line([(ex - 1, cy - 1), (ex + 2, cy - 4)], fill=eyes)
        else:
            d.rectangle([ex - 1, cy - 4, ex + 1, cy - 1], fill=eyes)
            d.line([(ex + 1, cy - 3), (ex + 1, cy - 2)], fill=BLACK)
    d.point([(cx + 3, cy + 1), (cx + 4, cy + 1)], fill=PINK)
    d.line([(cx + 9, cy + 1), (cx + 12, cy)], fill=RIM)
    d.line([(cx + 9, cy + 3), (cx + 12, cy + 4)], fill=RIM)

    if "scarf" in skin:
        c = skin["scarf"]
        d.rectangle([cx - 7, cy + 3, cx + 8, cy + 5], fill=c)
        d.polygon([(cx - 6, cy + 4), (cx - 13, cy + 5 + sway), (cx - 12, cy + 9 + sway), (cx - 5, cy + 6)], fill=c)
    if skin.get("hat"):
        hat = (70, 56, 120, 255)
        d.rectangle([cx - 2, cy - 16, cx + 6, cy - 9], fill=hat)
        d.rectangle([cx - 5, cy - 9, cx + 9, cy - 8], fill=hat)
        d.rectangle([cx - 2, cy - 11, cx + 6, cy - 10], fill=YELLOW)
    if skin.get("crown"):
        gold = (255, 196, 40, 255)
        d.rectangle([cx - 3, cy - 10, cx + 6, cy - 8], fill=gold)
        for px in (cx - 3, cx + 1, cx + 5):
            d.polygon([(px, cy - 10), (px + 1, cy - 14), (px + 2, cy - 10)], fill=gold)

    wing = Image.new("RGBA", (FRAME_W, FRAME_H), CLEAR)
    d = ImageDraw.Draw(wing)
    root = (cx - 4, cy - 1)
    tip = (root[0] + wx, root[1] + wy)
    d.polygon([root, tip, (root[0] + wx + 3, root[1] + wy + 5), (root[0] - 1, root[1] + 5)],
              fill=(104, 88, 168, 255))
    d.line([root, tip], fill=(208, 198, 255, 255))

    out = Image.new("RGBA", (FRAME_W, FRAME_H), CLEAR)
    out.alpha_composite(back)
    out.alpha_composite(body)
    out.alpha_composite(wing)
    return out


def make_cats():
    for i, skin in enumerate(SKINS):
        sheet = Image.new("RGBA", (FRAME_W * 5, FRAME_H), CLEAR)
        for f in range(4):
            sheet.paste(cat_frame(skin, f), (f * FRAME_W, 0))
        sheet.paste(cat_frame(skin, 2, crashed=True), (4 * FRAME_W, 0))
        save(sheet, "cat_%d.png" % i)


# ---------------------------------------------------------------- obstáculos

def make_chimney():
    body = Image.new("RGBA", (40, 16), CLEAR)
    d = ImageDraw.Draw(body)
    d.rectangle([1, 0, 38, 15], fill=(84, 40, 52, 255))
    for row in range(2):
        y = row * 8
        shift = 0 if row == 0 else 6
        for x in range(-12 + shift, 40, 12):
            x0, x1 = max(x + 1, 2), min(x + 11, 37)
            if x0 > x1:
                continue
            d.rectangle([x0, y + 1, x1, y + 7], fill=(172, 82, 74, 255))
            d.line([(x0, y + 1), (x1, y + 1)], fill=(204, 112, 92, 255))
    d.line([(1, 0), (1, 15)], fill=BLACK)
    d.line([(38, 0), (38, 15)], fill=BLACK)
    save(body, "chimney_body.png")

    cap = Image.new("RGBA", (40, 12), CLEAR)
    d = ImageDraw.Draw(cap)
    d.rectangle([0, 0, 39, 11], fill=BLACK)
    d.rectangle([1, 1, 38, 10], fill=(128, 118, 150, 255))
    d.rectangle([1, 1, 38, 3], fill=(184, 176, 206, 255))
    d.rectangle([1, 9, 38, 10], fill=(92, 82, 114, 255))
    save(cap, "chimney_cap.png")


def make_antenna():
    body = Image.new("RGBA", (40, 16), CLEAR)
    d = ImageDraw.Draw(body)
    d.rectangle([1, 0, 38, 15], fill=(38, 44, 74, 255))
    metal, light = (112, 134, 166, 255), (172, 196, 222, 255)
    d.line([(5, 0), (34, 15)], fill=metal, width=2)
    d.line([(34, 0), (5, 15)], fill=metal, width=2)
    d.line([(1, 0), (38, 0)], fill=metal, width=2)
    for x in (2, 33):
        d.rectangle([x, 0, x + 4, 15], fill=metal)
        d.line([(x + 1, 0), (x + 1, 15)], fill=light)
    d.line([(1, 0), (1, 15)], fill=BLACK)
    d.line([(38, 0), (38, 15)], fill=BLACK)
    save(body, "antenna_body.png")

    cap = Image.new("RGBA", (40, 12), CLEAR)
    d = ImageDraw.Draw(cap)
    d.rectangle([0, 0, 39, 11], fill=BLACK)
    d.rectangle([1, 1, 38, 10], fill=(112, 134, 166, 255))
    d.rectangle([1, 1, 38, 2], fill=(172, 196, 222, 255))
    d.rectangle([16, 3, 23, 8], fill=BLACK)
    d.rectangle([17, 4, 22, 7], fill=(255, 84, 84, 255))
    d.point([(18, 5)], fill=(255, 210, 210, 255))
    save(cap, "antenna_cap.png")


# ---------------------------------------------------------------- fondo

def make_sky():
    img = Image.new("RGBA", (288, 448))
    d = ImageDraw.Draw(img)
    stops = [(0, (20, 18, 54)), (170, (48, 38, 98)), (320, (112, 70, 140)), (448, (196, 108, 142))]
    bands = []
    for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
        for y in range(y0, y1):
            t = (y - y0) / (y1 - y0)
            bands.append(tuple(int(a + (b - a) * t) for a, b in zip(c0, c1)))
    for y, c in enumerate(bands):
        d.line([(0, y), (287, y)], fill=c + (255,))
    rng = random.Random(7)
    for _ in range(90):
        x, y = rng.randrange(288), rng.randrange(260)
        c = rng.choice([(255, 255, 255), (190, 190, 240), (255, 232, 170)])
        d.point((x, y), fill=c + (255,))
        if rng.random() < 0.08:
            d.point([(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], fill=c + (255,))
    d.ellipse([202, 82, 250, 130], fill=(92, 80, 140, 255))
    d.ellipse([206, 86, 246, 126], fill=(255, 241, 196, 255))
    for x, y, r in [(216, 98, 5), (232, 112, 7), (230, 94, 3), (214, 114, 3)]:
        d.ellipse([x - r, y - r, x + r, y + r], fill=(232, 212, 168, 255))
    save(img, "sky.png")


def make_city(name, height, color, window, seed, min_h, max_h, lit):
    img = Image.new("RGBA", (288, height), CLEAR)
    d = ImageDraw.Draw(img)
    rng = random.Random(seed)
    x = 0
    while x < 288:
        w = rng.choice([24, 30, 36, 42])
        if x + w > 288 or 288 - (x + w) < 24:
            w = 288 - x
        h = rng.randint(min_h, max_h)
        top = height - h
        d.rectangle([x, top, x + w - 2, height], fill=color)
        d.rectangle([x + w - 1, top + 10, x + w - 1, height], fill=color)
        if rng.random() < 0.35:
            d.rectangle([x + 4, top - 7, x + 9, top], fill=color)
        elif rng.random() < 0.4:
            d.line([(x + w // 2, top - 12), (x + w // 2, top)], fill=color)
            d.line([(x + w // 2 - 3, top - 8), (x + w // 2 + 3, top - 8)], fill=color)
        for wy in range(top + 6, height - 6, 11):
            for wx in range(x + 4, x + w - 7, 9):
                if rng.random() < lit:
                    d.rectangle([wx, wy, wx + 3, wy + 4], fill=window)
        x += w
    save(img, name)


def make_ground():
    img = Image.new("RGBA", (32, 64), (44, 30, 56, 255))
    d = ImageDraw.Draw(img)
    for y in range(20, 64, 10):
        shift = 0 if (y // 10) % 2 == 0 else 8
        for x in range(-16 + shift, 32, 16):
            d.rectangle([x + 1, y + 1, x + 15, y + 9], fill=(62, 42, 72, 255))
    d.rectangle([0, 0, 31, 3], fill=(196, 176, 222, 255))
    d.rectangle([0, 4, 31, 6], fill=BLACK)
    for x in range(0, 32, 8):
        d.ellipse([x, 5, x + 7, 17], fill=(150, 70, 90, 255))
        d.line([(x + 2, 9), (x + 2, 13)], fill=(192, 100, 112, 255))
    d.rectangle([0, 18, 31, 20], fill=BLACK)
    save(img, "ground.png")


# ---------------------------------------------------------------- UI

def make_icons():
    star = Image.new("RGBA", (7, 7), CLEAR)
    d = ImageDraw.Draw(star)
    d.line([(3, 0), (3, 6)], fill=(255, 236, 140, 255))
    d.line([(0, 3), (6, 3)], fill=(255, 236, 140, 255))
    d.rectangle([2, 2, 4, 4], fill=(255, 255, 230, 255))
    save(star, "star.png")

    medals = [(205, 127, 50), (200, 208, 224), (255, 202, 40)]
    sheet = Image.new("RGBA", (24 * 3, 28), CLEAR)
    d = ImageDraw.Draw(sheet)
    for i, c in enumerate(medals):
        x = i * 24
        d.polygon([(x + 5, 0), (x + 10, 0), (x + 14, 10), (x + 9, 10)], fill=(222, 58, 72, 255))
        d.polygon([(x + 18, 0), (x + 13, 0), (x + 9, 10), (x + 14, 10)], fill=(90, 110, 220, 255))
        d.ellipse([x + 2, 7, x + 21, 26], fill=BLACK)
        d.ellipse([x + 3, 8, x + 20, 25], fill=c + (255,))
        d.ellipse([x + 6, 11, x + 17, 22], outline=(255, 255, 255, 170))
        d.polygon([(x + 8, 15), (x + 9, 13), (x + 10, 15), (x + 13, 15), (x + 14, 13), (x + 15, 15),
                   (x + 14, 20), (x + 9, 20)], fill=BLACK)
    save(sheet, "medals.png")

    icon = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(icon)
    d.rounded_rectangle([0, 0, 31, 31], radius=6, fill=(48, 38, 98, 255))
    d.ellipse([20, 3, 28, 11], fill=(255, 241, 196, 255))
    cat = cat_frame(SKINS[0], 1)
    icon.alpha_composite(cat, (0, -1))
    icon.resize((256, 256), Image.NEAREST).save(os.path.join(ROOT, "icon.png"))


# ---------------------------------------------------------------- fuente

GLYPHS = {
    "A": ".###. #...# #...# ##### #...# #...# #...#",
    "B": "####. #...# #...# ####. #...# #...# ####.",
    "C": ".###. #...# #.... #.... #.... #...# .###.",
    "D": "####. #...# #...# #...# #...# #...# ####.",
    "E": "##### #.... #.... ####. #.... #.... #####",
    "F": "##### #.... #.... ####. #.... #.... #....",
    "G": ".###. #...# #.... #.### #...# #...# .###.",
    "H": "#...# #...# #...# ##### #...# #...# #...#",
    "I": ".###. ..#.. ..#.. ..#.. ..#.. ..#.. .###.",
    "J": "..### ...#. ...#. ...#. ...#. #..#. .##..",
    "K": "#...# #..#. #.#.. ##... #.#.. #..#. #...#",
    "L": "#.... #.... #.... #.... #.... #.... #####",
    "M": "#...# ##.## #.#.# #.#.# #...# #...# #...#",
    "N": "#...# ##..# #.#.# #..## #...# #...# #...#",
    "O": ".###. #...# #...# #...# #...# #...# .###.",
    "P": "####. #...# #...# ####. #.... #.... #....",
    "Q": ".###. #...# #...# #...# #.#.# #..#. .##.#",
    "R": "####. #...# #...# ####. #.#.. #..#. #...#",
    "S": ".#### #.... #.... .###. ....# ....# ####.",
    "T": "##### ..#.. ..#.. ..#.. ..#.. ..#.. ..#..",
    "U": "#...# #...# #...# #...# #...# #...# .###.",
    "V": "#...# #...# #...# #...# #...# .#.#. ..#..",
    "W": "#...# #...# #...# #.#.# #.#.# #.#.# .#.#.",
    "X": "#...# #...# .#.#. ..#.. .#.#. #...# #...#",
    "Y": "#...# #...# .#.#. ..#.. ..#.. ..#.. ..#..",
    "Z": "##### ....# ...#. ..#.. .#... #.... #####",
    "0": ".###. #...# #..## #.#.# ##..# #...# .###.",
    "1": "..#.. .##.. ..#.. ..#.. ..#.. ..#.. .###.",
    "2": ".###. #...# ....# ...#. ..#.. .#... #####",
    "3": "####. ....# ....# .###. ....# ....# ####.",
    "4": "...#. ..##. .#.#. #..#. ##### ...#. ...#.",
    "5": "##### #.... ####. ....# ....# #...# .###.",
    "6": ".###. #.... #.... ####. #...# #...# .###.",
    "7": "##### ....# ...#. ..#.. .#... .#... .#...",
    "8": ".###. #...# #...# .###. #...# #...# .###.",
    "9": ".###. #...# #...# .#### ....# ....# .###.",
    ".": "..... ..... ..... ..... ..... .##.. .##..",
    ",": "..... ..... ..... ..... .##.. ..#.. .#...",
    ":": "..... .##.. .##.. ..... .##.. .##.. .....",
    "!": "..#.. ..#.. ..#.. ..#.. ..#.. ..... ..#..",
    "¡": "..#.. ..... ..#.. ..#.. ..#.. ..#.. ..#..",
    "?": ".###. #...# ....# ...#. ..#.. ..... ..#..",
    "¿": "..#.. ..... ..#.. .#... #.... #...# .###.",
    "-": "..... ..... ..... ##### ..... ..... .....",
    "+": "..... ..#.. ..#.. ##### ..#.. ..#.. .....",
    "/": "....# ....# ...#. ..#.. .#... #.... #....",
    "(": "...#. ..#.. .#... .#... .#... ..#.. ...#.",
    ")": ".#... ..#.. ...#. ...#. ...#. ..#.. .#...",
    "<": "...#. ..#.. .#... #.... .#... ..#.. ...#.",
    ">": ".#... ..#.. ...#. ....# ...#. ..#.. .#...",
    " ": "..... ..... ..... ..... ..... ..... .....",
}
ACCENTS = {"Á": ("A", "acute"), "É": ("E", "acute"), "Í": ("I", "acute"), "Ó": ("O", "acute"),
           "Ú": ("U", "acute"), "Ñ": ("N", "tilde")}
MARKS = {"acute": ["...#.", "..#.."], "tilde": [".#.#.", "#.#.."]}


def make_font():
    # Celda: 5x9 de glifo (2 filas para tildes) + 1 px de borde por lado
    cw, ch = 7, 11
    chars = list(GLYPHS) + list(ACCENTS)
    cols = 16
    rows = (len(chars) + cols - 1) // cols
    # 2 px de separación para que no se cuele la letra vecina al escalar
    atlas = Image.new("RGBA", (cols * (cw + 2), rows * (ch + 2)), CLEAR)
    cells = {}
    for i, char in enumerate(chars):
        if char in ACCENTS:
            base, mark = ACCENTS[char]
            lines = MARKS[mark] + GLYPHS[base].split()
        else:
            lines = [".....", "....."] + GLYPHS[char].split()
        glyph = Image.new("RGBA", (cw, ch), CLEAR)
        for y, line in enumerate(lines):
            for x, p in enumerate(line):
                if p == "#":
                    glyph.putpixel((x + 1, y + 1), (255, 255, 255, 255))
        glyph = rim(glyph, BLACK)
        pos = ((i % cols) * (cw + 2) + 1, (i // cols) * (ch + 2) + 1)
        atlas.paste(glyph, pos)
        cells[char] = pos
    atlas.save(os.path.join(FONTS, "pixel.png"))

    codes = {}
    for char, pos in cells.items():
        codes[ord(char)] = pos
        codes[ord(char.lower())] = pos  # las minúsculas usan el mismo dibujo
    out = [
        'info face="CoquitoPixel" size=11 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0',
        "common lineHeight=12 base=10 scaleW=%d scaleH=%d pages=1 packed=0" % atlas.size,
        'page id=0 file="pixel.png"',
        "chars count=%d" % len(codes),
    ]
    for code, (x, y) in sorted(codes.items()):
        out.append("char id=%d x=%d y=%d width=%d height=%d xoffset=0 yoffset=0 xadvance=6 page=0 chnl=15"
                   % (code, x, y, cw, ch))
    with open(os.path.join(FONTS, "pixel.fnt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")


if __name__ == "__main__":
    os.makedirs(SPRITES, exist_ok=True)
    os.makedirs(FONTS, exist_ok=True)
    make_cats()
    make_chimney()
    make_antenna()
    make_sky()
    make_city("city_far.png", 190, (86, 62, 128, 255), (214, 170, 160, 255), 3, 70, 165, 0.16)
    make_city("city_near.png", 130, (42, 32, 76, 255), (255, 208, 112, 255), 11, 40, 108, 0.2)
    make_ground()
    make_icons()
    make_font()
    print("Arte generado en", os.path.normpath(ROOT))

#!/usr/bin/env python3
"""Premium tile pass v05 (Lucas: 'map tiles are so basic').

From the painted v04 biome tiles (a/b/c per biome) derive 8 variants (a-h)
per biome: flip/rotate, tonal grade, painted-in detail (speckle, cracks,
pebbles, glow flecks), seamless edge blending. Also transparent detail
overlay decals scattered over ground at runtime for props density.
Deterministic; rerunnable (overwrites v05 outputs only).
"""
import math, os, random
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "sprites")
BIOMES = ["ash_ground", "copper_salt_ground", "drowned_stone", "drowned_water",
          "ember_rock", "forest_ground", "frost_rock", "ice", "iron_stone",
          "marsh_mud", "marsh_water", "sand", "scorched_ground", "void_floor",
          "waste_ash"]
GLOW = {"ember_rock": (255, 140, 50), "scorched_ground": (255, 120, 40),
        "forest_ground": (140, 255, 190), "marsh_mud": (150, 255, 200),
        "void_floor": (180, 120, 255), "waste_ash": (200, 200, 210),
        "ice": (200, 240, 255), "frost_rock": (190, 230, 255)}


def seamless(img):
    """Blend borders toward the wrapped opposite edge so tiles repeat cleanly."""
    w, h = img.size
    wrap = Image.new("RGB", (w, h))
    wrap.paste(img, (-w // 2, -h // 2)); wrap.paste(img, (w // 2, -h // 2))
    wrap.paste(img, (-w // 2, h // 2)); wrap.paste(img, (w // 2, h // 2))
    mask = Image.new("L", (w, h), 0)
    px = mask.load()
    band = 18
    for y in range(h):
        for x in range(w):
            d = min(x, y, w - 1 - x, h - 1 - y)
            if d < band:
                px[x, y] = int(200 * (1 - d / band))
    return Image.composite(wrap.filter(ImageFilter.GaussianBlur(2)), img, mask)


def detail(img, rng, glow):
    d = ImageDraw.Draw(img, "RGBA")
    w, h = img.size
    # multi-scale speckle: dark pits + light grains
    for _ in range(900):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        r = rng.uniform(0.6, 2.2)
        c = (0, 0, 0, rng.randint(18, 55)) if rng.random() < 0.55 else (255, 250, 235, rng.randint(14, 42))
        d.ellipse([x - r, y - r, x + r, y + r], fill=c)
    # pebbles with highlight + shadow
    for _ in range(rng.randint(5, 11)):
        x, y, r = rng.uniform(6, w - 6), rng.uniform(6, h - 6), rng.uniform(2.5, 6)
        d.ellipse([x - r, y - r * 0.7 + 1.5, x + r, y + r * 0.7 + 1.5], fill=(0, 0, 0, 70))
        tone = rng.randint(70, 150)
        d.ellipse([x - r, y - r * 0.7, x + r, y + r * 0.7], fill=(tone, tone - 8, tone - 18, 200))
        d.ellipse([x - r * 0.5, y - r * 0.55, x + r * 0.1, y - r * 0.1], fill=(255, 255, 255, 70))
    # wandering crack
    if rng.random() < 0.75:
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        ang = rng.uniform(0, math.tau)
        pts = [(x, y)]
        for _ in range(rng.randint(5, 9)):
            ang += rng.uniform(-0.7, 0.7)
            x += math.cos(ang) * rng.uniform(8, 18); y += math.sin(ang) * rng.uniform(8, 18)
            pts.append((x, y))
        d.line(pts, fill=(0, 0, 0, 110), width=2)
        d.line([(px + 1, py + 1) for px, py in pts], fill=(255, 255, 255, 28), width=1)
    # biome glow flecks
    if glow:
        for _ in range(rng.randint(4, 12)):
            x, y, r = rng.uniform(0, w), rng.uniform(0, h), rng.uniform(1, 3)
            d.ellipse([x - r * 2.4, y - r * 2.4, x + r * 2.4, y + r * 2.4], fill=glow + (36,))
            d.ellipse([x - r, y - r, x + r, y + r], fill=glow + (170,))
    return img


def make_variants():
    n = 0
    for biome in BIOMES:
        bases = []
        for v in "abc":
            p = os.path.join(ROOT, f"btv_tile_{biome}_{v}_v04.png")
            if os.path.exists(p):
                bases.append(Image.open(p).convert("RGB"))
        if not bases:
            print("skip", biome); continue
        for i, letter in enumerate("abcdefgh"):
            rng = random.Random(hash((biome, letter)) & 0xFFFFFFFF)
            img = bases[i % len(bases)].copy()
            if i & 1: img = img.transpose(Image.FLIP_LEFT_RIGHT)
            if i & 2: img = img.transpose(Image.FLIP_TOP_BOTTOM)
            if i >= 4: img = img.rotate(90 * (i - 3), expand=False)
            img = ImageEnhance.Brightness(img).enhance(rng.uniform(0.90, 1.08))
            img = ImageEnhance.Color(img).enhance(rng.uniform(0.92, 1.18))
            img = ImageEnhance.Contrast(img).enhance(rng.uniform(0.98, 1.12))
            img = detail(img, rng, GLOW.get(biome))
            img = seamless(img)
            img.save(os.path.join(ROOT, f"btv_tile_{biome}_{letter}_v05.png"))
            n += 1
    print("v05 tile variants:", n)


def overlay(name, draw_fn):
    img = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(img, "RGBA"), random.Random(hash(name) & 0xFFFFFFFF))
    img.save(os.path.join(ROOT, f"btv_tile_detail_{name}_v05.png"))


def make_overlays():
    def crack(d, rng):
        x, y, ang = 10, rng.uniform(30, 90), rng.uniform(-0.4, 0.4)
        pts = [(x, y)]
        for _ in range(8):
            ang += rng.uniform(-0.6, 0.6); x += 14; y += math.sin(ang) * 16
            pts.append((x, y))
        d.line(pts, fill=(0, 0, 0, 150), width=4)
        d.line([(a, b + 2) for a, b in pts], fill=(255, 255, 255, 40), width=2)
    def pebbles(d, rng):
        for _ in range(16):
            x, y, r = rng.uniform(14, 114), rng.uniform(40, 100), rng.uniform(3, 9)
            d.ellipse([x - r, y - r * .65 + 2, x + r, y + r * .65 + 2], fill=(0, 0, 0, 90))
            t = rng.randint(80, 165)
            d.ellipse([x - r, y - r * .65, x + r, y + r * .65], fill=(t, t - 10, t - 22, 235))
            d.ellipse([x - r * .5, y - r * .55, x, y - r * .1], fill=(255, 255, 255, 90))
    def tuft(color, glow=None):
        def fn(d, rng):
            for _ in range(26):
                x = rng.uniform(24, 104); y = rng.uniform(78, 104); hgt = rng.uniform(18, 46)
                lean = rng.uniform(-12, 12)
                d.line([(x, y), (x + lean, y - hgt)], fill=color + (235,), width=3)
                if glow and rng.random() < 0.3:
                    d.ellipse([x + lean - 3, y - hgt - 3, x + lean + 3, y - hgt + 3], fill=glow + (230,))
        return fn
    def rubble(d, rng):
        for _ in range(9):
            x, y, s = rng.uniform(18, 110), rng.uniform(50, 102), rng.uniform(7, 18)
            t = rng.randint(75, 140)
            d.polygon([(x - s, y), (x - s * .3, y - s * .8), (x + s * .6, y - s * .5), (x + s, y)],
                      fill=(t, t - 12, t - 24, 240))
            d.line([(x - s * .3, y - s * .8), (x + s * .2, y)], fill=(0, 0, 0, 90), width=2)
    def scorch(d, rng):
        for r, a in [(52, 60), (40, 90), (27, 130), (15, 170)]:
            d.ellipse([64 - r, 70 - r * .62, 64 + r, 70 + r * .62], fill=(12, 8, 6, a))
        for _ in range(14):
            x, y = rng.uniform(34, 94), rng.uniform(48, 92)
            d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(255, 130, 45, rng.randint(90, 200)))
    def sparkle(d, rng):
        for _ in range(22):
            x, y = rng.uniform(12, 116), rng.uniform(20, 112); r = rng.uniform(2, 5)
            d.line([(x - r, y), (x + r, y)], fill=(220, 245, 255, 200), width=2)
            d.line([(x, y - r), (x, y + r)], fill=(220, 245, 255, 200), width=2)
    def bones(d, rng):
        for _ in range(5):
            x, y, ang = rng.uniform(30, 98), rng.uniform(55, 95), rng.uniform(0, math.tau)
            dx, dy = math.cos(ang) * 20, math.sin(ang) * 20
            d.line([(x - dx, y - dy), (x + dx, y + dy)], fill=(226, 218, 196, 235), width=6)
            for sx, sy in [(x - dx, y - dy), (x + dx, y + dy)]:
                d.ellipse([sx - 6, sy - 6, sx + 6, sy + 6], fill=(226, 218, 196, 235))
    def motes(d, rng):
        for _ in range(18):
            x, y, r = rng.uniform(10, 118), rng.uniform(14, 110), rng.uniform(1.5, 4)
            d.ellipse([x - r * 2.6, y - r * 2.6, x + r * 2.6, y + r * 2.6], fill=(255, 170, 70, 34))
            d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 190, 90, 210))
    overlay("crack", crack); overlay("pebbles", pebbles); overlay("rubble", rubble)
    overlay("scorch", scorch); overlay("sparkle", sparkle); overlay("bones", bones)
    overlay("motes", motes)
    overlay("tuft_dark", tuft((38, 52, 44)))
    overlay("tuft_glow", tuft((52, 96, 84), (150, 255, 205)))
    overlay("reeds", tuft((96, 128, 88)))
    print("detail overlays: 10")


if __name__ == "__main__":
    make_variants(); make_overlays()

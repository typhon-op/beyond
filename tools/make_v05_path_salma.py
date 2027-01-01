#!/usr/bin/env python3
"""Salma V05 valley art: PATH/DECALS only.

Repaints in-place, same size:
  game/assets/sprites/btv_fx_worn_path_v05.png   512x160 worn ash path
  game/assets/sprites/btv_decal_ember_patch_v01.png 128x80 ember patch
Deterministic (fixed seeds), PIL only, supersampled then downscaled.
Backs originals up to shots-v05/before/ (never overwrites an existing backup)
and writes shots-v05/salma-sheet.png (before/after on dusk ground).
"""
import math
import os
import random
import shutil

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
SHOTS = os.path.join(ROOT, "shots-v05")
BEFORE = os.path.join(SHOTS, "before")
PATH_NAME = "btv_fx_worn_path_v05.png"
EMBER_NAME = "btv_decal_ember_patch_v01.png"


def backup(name):
    os.makedirs(BEFORE, exist_ok=True)
    dst = os.path.join(BEFORE, name)
    if not os.path.exists(dst):
        shutil.copy2(os.path.join(SPRITES, name), dst)
    return dst


def dab(draw, cx, cy, rx, ry, color):
    draw.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=color)


def jitter_poly(rng, cx, cy, rx, ry, n=7, jag=0.35):
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n + rng.uniform(-0.18, 0.18)
        r = 1.0 + rng.uniform(-jag, jag)
        pts.append((cx + math.cos(a) * rx * r, cy + math.sin(a) * ry * r))
    return pts


def apply_mask(img, mask):
    """Multiply img alpha by mask (L, 0..255)."""
    a = img.getchannel("A")
    px_a, px_m = a.load(), mask.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            px_a[x, y] = px_a[x, y] * px_m[x, y] // 255
    img.putalpha(a)
    return img


# ---------------------------------------------------------------- path ----
def make_path():
    SS = 3
    W, H = 512 * SS, 160 * SS
    rng = random.Random(20270101)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img, "RGBA")

    def centre_y(x):  # gentle wander of the track
        return (80 + 7 * math.sin(x / 512.0 * math.pi * 1.6 + 0.4)) * SS

    def half_w(x):  # worn width breathes along its length
        return (46 + 7 * math.sin(x / 512.0 * math.pi * 2.3 + 1.1)
                + 4 * math.sin(x / 512.0 * math.pi * 5.7)) * SS

    # 1) outer umber wash, then ash body: thousands of horizontal brush dabs
    layers = [
        # (width scale, palette, alpha, dab rx range, count)
        (1.18, [(74, 60, 48), (88, 72, 56), (64, 52, 44)], 115, (26, 60), 900),
        (1.00, [(124, 108, 88), (140, 122, 98), (112, 98, 80),
                (152, 134, 106)], 188, (20, 48), 1600),
        (0.78, [(158, 140, 112), (172, 154, 124), (146, 128, 102)], 202,
         (16, 40), 1300),
        (0.52, [(182, 166, 136), (194, 178, 148), (170, 154, 126)], 212,
         (12, 32), 900),  # pale trodden centre, dusk-readable
    ]
    for wscale, palette, alpha, (rx0, rx1), count in layers:
        for _ in range(count):
            x = rng.uniform(0, 512)
            t = rng.gauss(0, 0.52)  # denser in the middle
            t = max(-1.15, min(1.15, t))
            y = centre_y(x) + t * half_w(x) * wscale
            rx = rng.uniform(rx0, rx1) * SS * 0.5
            ry = rx * rng.uniform(0.16, 0.30)
            c = rng.choice(palette)
            dab(d, x * SS, y, rx, ry, c + (alpha + rng.randint(-18, 18),))

    # 2) two darker wheel/foot ruts, broken and wandering
    for side in (-1, 1):
        for x in range(6, 508, 3):
            if rng.random() < 0.16:
                continue  # worn gaps
            y = centre_y(x) + side * half_w(x) * 0.46 \
                + math.sin(x / 37.0 + side) * 3 * SS
            rx = rng.uniform(7, 15) * SS * 0.5
            dab(d, x * SS, y, rx, rx * 0.34,
                rng.choice([(84, 70, 56), (96, 80, 62), (72, 60, 48)])
                + (rng.randint(65, 105),))
    # scuffed cross-strokes + grain
    for _ in range(420):
        x = rng.uniform(4, 508)
        t = max(-1, min(1, rng.gauss(0, 0.55)))
        y = centre_y(x) + t * half_w(x)
        rx = rng.uniform(2, 7) * SS * 0.5
        c = rng.choice([(196, 182, 152), (96, 82, 66), (128, 112, 90),
                        (70, 58, 46)])
        dab(d, x * SS, y, rx, rx * 0.4, c + (rng.randint(65, 125),))

    img = img.filter(ImageFilter.GaussianBlur(1.1 * SS))

    # soft alpha mask: wavy band, feathered sides and ends (segments join)
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    top, bot = [], []
    for x in range(0, 513, 8):
        top.append((x * SS, centre_y(x) - half_w(x) * 1.12))
        bot.append((x * SS, centre_y(x) + half_w(x) * 1.12))
    md.polygon(top + bot[::-1], fill=238)
    mask = mask.filter(ImageFilter.GaussianBlur(9 * SS))
    # end fade
    grad = Image.new("L", (W, H), 255)
    gd = ImageDraw.Draw(grad)
    for x in range(0, 56 * SS):
        v = int(255 * (x / (56 * SS)) ** 1.4)
        gd.line([(x, 0), (x, H)], fill=v)
        gd.line([(W - 1 - x, 0), (W - 1 - x, H)], fill=v)
    mask = _mul(mask, grad)
    img = apply_mask(img, mask)

    d = ImageDraw.Draw(img, "RGBA")

    # 3) footprints: alternating prints, dark hollow + pale lit rim
    for i in range(15):
        x = 34 + i * 31 + rng.uniform(-4, 4)
        side = -1 if i % 2 == 0 else 1
        y = centre_y(x) / SS + side * rng.uniform(9, 15)
        ang = rng.uniform(-0.16, 0.16) + side * 0.10
        print_img = Image.new("RGBA", (34 * SS, 22 * SS), (0, 0, 0, 0))
        pd = ImageDraw.Draw(print_img, "RGBA")
        # rim light first (offset down-right), then the hollow
        dab(pd, 19 * SS, 11.6 * SS, 10.5 * SS, 5.6 * SS, (214, 198, 168, 70))
        dab(pd, 18 * SS, 10.4 * SS, 10.5 * SS, 5.6 * SS, (52, 42, 32, 152))
        dab(pd, 7.5 * SS, 11.4 * SS, 4.6 * SS, 4.4 * SS, (214, 198, 168, 65))
        dab(pd, 6.6 * SS, 10.3 * SS, 4.6 * SS, 4.4 * SS, (48, 38, 30, 158))
        # tread scuffs
        for k in range(4):
            dab(pd, (13 + k * 4.2) * SS, 10.4 * SS, 1.5 * SS, 3.6 * SS,
                (112, 96, 74, 52))
        fade = rng.uniform(0.55, 0.95)
        print_img.putalpha(print_img.getchannel("A").point(
            lambda v: int(v * fade)))
        print_img = print_img.rotate(math.degrees(-ang), resample=Image.BICUBIC,
                                     expand=True)
        img.alpha_composite(print_img,
                            (int(x * SS - print_img.width / 2),
                             int(y * SS - print_img.height / 2)))
    d = ImageDraw.Draw(img, "RGBA")

    # 4) edge stones: clustered basalt, lit top facet, gaps; a few coppery
    for side in (-1, 1):
        x = rng.uniform(26, 44)
        while x < 486:
            if rng.random() < 0.22:  # gap in the edging
                x += rng.uniform(14, 34)
                continue
            cluster = rng.randint(1, 3)
            for _ in range(cluster):
                sx = x + rng.uniform(-5, 5)
                sy = centre_y(sx) / SS + side * (half_w(sx) / SS
                                                 * rng.uniform(0.84, 1.14))
                rx = rng.uniform(6, 13)
                ry = rx * rng.uniform(0.55, 0.78)
                coppery = rng.random() < 0.18
                base = (104, 72, 50) if coppery else \
                    rng.choice([(58, 52, 50), (70, 62, 56), (48, 44, 44),
                                (82, 72, 60)])
                # contact shadow
                dab(d, sx * SS, (sy + ry * 0.55) * SS, rx * SS, ry * 0.6 * SS,
                    (30, 24, 18, 120))
                pts = jitter_poly(rng, sx * SS, sy * SS, rx * SS, ry * SS,
                                  n=rng.randint(6, 8))
                d.polygon(pts, fill=base + (242,))
                # lit upper facet
                facet = jitter_poly(rng, (sx - rx * 0.14) * SS,
                                    (sy - ry * 0.34) * SS,
                                    rx * 0.62 * SS, ry * 0.5 * SS, n=6)
                hi = tuple(min(255, c + (52 if coppery else 46))
                           for c in base)
                d.polygon(facet, fill=hi + (235,))
                # spark of rim light
                dab(d, (sx - rx * 0.3) * SS, (sy - ry * 0.5) * SS,
                    rx * 0.22 * SS, ry * 0.16 * SS,
                    (222, 206, 176, 200))
                x += rx * rng.uniform(1.15, 1.7)
            x += rng.uniform(2, 10)

    # scattered pebbles on the track
    for _ in range(90):
        x = rng.uniform(16, 496)
        t = max(-1, min(1, rng.gauss(0, 0.7)))
        y = centre_y(x) / SS + t * half_w(x) / SS
        r = rng.uniform(1.6, 4.2)
        c = rng.choice([(84, 76, 68), (110, 96, 78), (64, 56, 50)])
        d.polygon(jitter_poly(rng, x * SS, y * SS, r * SS, r * 0.7 * SS, n=6),
                  fill=c + (230,))
        dab(d, (x - r * 0.3) * SS, (y - r * 0.35) * SS, r * 0.4 * SS,
            r * 0.25 * SS, (210, 194, 164, 170))

    # 5) copper flecks glinting in the ash
    for _ in range(46):
        x = rng.uniform(12, 500)
        t = max(-1, min(1, rng.gauss(0, 0.6)))
        y = centre_y(x) / SS + t * half_w(x) / SS
        r = rng.uniform(0.8, 2.0)
        dab(d, x * SS, y * SS, r * SS, r * 0.8 * SS,
            rng.choice([(217, 138, 74), (255, 179, 107), (184, 102, 52)])
            + (rng.randint(130, 205),))
        if rng.random() < 0.18:  # tiny cross-glint
            d.line([(x - 2.6) * SS, y * SS, (x + 2.6) * SS, y * SS],
                   fill=(255, 205, 140, 130), width=max(1, SS // 2))

    img = img.resize((512, 160), Image.LANCZOS)
    return img


def _mul(a, b):
    pa, pb = a.load(), b.load()
    w, h = a.size
    out = Image.new("L", (w, h), 0)
    po = out.load()
    for y in range(h):
        for x in range(w):
            po[x, y] = pa[x, y] * pb[x, y] // 255
    return out


# --------------------------------------------------------------- ember ----
def make_ember():
    SS = 4
    W, H = 128 * SS, 80 * SS
    rng = random.Random(20270102)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img, "RGBA")
    cx, cy = 64 * SS, 40 * SS

    # irregular blob silhouette
    blob = []
    for i in range(28):
        a = 2 * math.pi * i / 28
        r = 1 + 0.13 * math.sin(a * 3 + 0.7) + rng.uniform(-0.07, 0.07)
        blob.append((cx + math.cos(a) * 58 * SS * r,
                     cy + math.sin(a) * 34 * SS * r))
    d.polygon(blob, fill=(23, 18, 15, 255))

    # basalt plates: angular shards, darker at rim, warm near centre
    for _ in range(64):
        a = rng.uniform(0, 2 * math.pi)
        rr = math.sqrt(rng.random())
        px = 64 + math.cos(a) * 54 * rr
        py = 40 + math.sin(a) * 31 * rr
        rad = rng.uniform(6, 14) * (1.15 - 0.45 * rr)
        warm = 1 - rr
        base = (int(44 + 30 * warm + rng.randint(-6, 8)),
                int(36 + 18 * warm + rng.randint(-5, 6)),
                int(30 + 8 * warm + rng.randint(-4, 5)))
        pts = jitter_poly(rng, px * SS, py * SS, rad * SS, rad * 0.72 * SS,
                          n=rng.randint(5, 7), jag=0.3)
        d.polygon(pts, fill=base + (255,))
        # facet highlight on upper edge
        hi = tuple(min(255, c + 42) for c in base)
        facet = jitter_poly(rng, (px - rad * 0.15) * SS,
                            (py - rad * 0.3) * SS,
                            rad * 0.55 * SS, rad * 0.34 * SS, n=5, jag=0.3)
        d.polygon(facet, fill=hi + (200,))

    # glowing crack network: seeded branching walkers from the hot heart
    cracks = []

    def walker(x, y, ang, length, width, depth):
        pts = [(x, y)]
        steps = max(3, int(length / 4))
        for _ in range(steps):
            ang += rng.uniform(-0.42, 0.42)
            x += math.cos(ang) * 4
            y += math.sin(ang) * 2.6
            pts.append((x, y))
            if depth < 2 and rng.random() < 0.16:
                walker(x, y, ang + rng.choice([-1, 1]) * rng.uniform(0.6, 1.1),
                       length * 0.45, width * 0.65, depth + 1)
        cracks.append((pts, width))

    for i in range(7):
        a = i / 7 * 2 * math.pi + rng.uniform(-0.25, 0.25)
        walker(64 + rng.uniform(-6, 6), 40 + rng.uniform(-4, 4), a,
               rng.uniform(30, 52), rng.uniform(1.3, 2.1), 0)

    # glow pass (blurred), then orange, then pale hot core
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow, "RGBA")
    for pts, wdt in cracks:
        gd.line([(x * SS, y * SS) for x, y in pts],
                fill=(255, 84, 18, 130), width=int(wdt * 2.6 * SS),
                joint="curve")
    dab(gd, cx, cy, 12 * SS, 7 * SS, (255, 96, 20, 150))
    glow = glow.filter(ImageFilter.GaussianBlur(3.2 * SS))
    img.alpha_composite(glow)

    d = ImageDraw.Draw(img, "RGBA")
    for pts, wdt in cracks:
        sp = [(x * SS, y * SS) for x, y in pts]
        d.line(sp, fill=(214, 62, 10, 255), width=max(2, int(wdt * 1.35 * SS)),
               joint="curve")
        d.line(sp, fill=(255, 140, 32, 255), width=max(1, int(wdt * 0.8 * SS)),
               joint="curve")
        d.line(sp, fill=(255, 214, 120, 255),
               width=max(1, int(wdt * 0.3 * SS)), joint="curve")

    # molten heart
    for rx, ry, c in [(8.5, 5.0, (198, 58, 8, 235)), (5.8, 3.4, (255, 122, 24, 245)),
                      (3.4, 2.0, (255, 186, 74, 255)),
                      (1.6, 1.0, (255, 240, 190, 255))]:
        dab(d, cx + rng.uniform(-1, 1) * SS, cy, rx * SS, ry * SS, c)

    # ember sparks + ash dusting, heavier at the rim
    for _ in range(120):
        a = rng.uniform(0, 2 * math.pi)
        rr = math.sqrt(rng.random())
        px, py = 64 + math.cos(a) * 56 * rr, 40 + math.sin(a) * 32 * rr
        r = rng.uniform(0.5, 1.5)
        if rng.random() < 0.55:
            c = rng.choice([(255, 150, 48), (255, 196, 96), (230, 92, 22)])
            dab(d, px * SS, py * SS, r * SS, r * SS,
                c + (rng.randint(150, 255),))
        else:
            dab(d, px * SS, py * SS, r * 1.6 * SS, r * SS,
                (168, 152, 130, rng.randint(60, 140)))
    # a few cold rim stones catching the glow on one side
    for _ in range(16):
        a = rng.uniform(0, 2 * math.pi)
        px, py = 64 + math.cos(a) * rng.uniform(48, 57), \
            40 + math.sin(a) * rng.uniform(27, 33)
        r = rng.uniform(2.4, 5)
        d.polygon(jitter_poly(rng, px * SS, py * SS, r * SS, r * 0.7 * SS, n=6),
                  fill=(40, 34, 30, 255))
        dab(d, (px - r * 0.2) * SS, (py - r * 0.3) * SS, r * 0.45 * SS,
            r * 0.25 * SS, (150, 84, 44, 190))

    # soft alpha edge from the blob, glow allowed to breathe just outside
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).polygon(blob, fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(2.6 * SS))
    img = apply_mask(img, mask)
    return img.resize((128, 80), Image.LANCZOS)


# ---------------------------------------------------------------- sheet ---
def make_sheet(before_path, before_ember, after_path, after_ember):
    # dusk valley ground: dark ash-brown with faint noise
    rng = random.Random(7)
    sheet = Image.new("RGB", (1088, 688), (38, 31, 27))
    d = ImageDraw.Draw(sheet, "RGBA")
    for _ in range(2600):
        x, y = rng.uniform(0, 1088), rng.uniform(0, 688)
        c = rng.choice([(52, 43, 36), (30, 25, 22), (62, 50, 40),
                        (44, 38, 34)])
        dab(d, x, y, rng.uniform(2, 9), rng.uniform(1, 4), c + (90,))

    def label(x, y, text):
        d.rectangle([x - 4, y - 3, x + 8 * len(text), y + 15],
                    fill=(16, 12, 10, 190))
        d.text((x, y), text, fill=(238, 222, 192))

    sheet.paste(before_path, (16, 34), before_path)
    label(16, 12, "BEFORE path 512x160")
    sheet.paste(after_path, (16, 222), after_path)
    label(16, 200, "AFTER path - worn ash, edge stones, footprints, copper")
    # joined segment preview (ends feathered)
    sheet.paste(after_path, (16, 410), after_path)
    sheet.paste(after_path, (528, 410), after_path)
    label(16, 388, "AFTER path x2 joined")
    be = before_ember.resize((384, 240), Image.NEAREST)
    ae = after_ember.resize((384, 240), Image.NEAREST)
    sheet.paste(be, (560, 34), be)
    label(560, 12, "BEFORE ember 128x80 (x3)")
    sheet.paste(ae, (560, 300), ae)
    label(560, 278, "AFTER ember - glowing cracks on black basalt (x3)")
    out = os.path.join(SHOTS, "salma-sheet.png")
    sheet.save(out)
    return out


def main():
    bp = Image.open(backup(PATH_NAME)).convert("RGBA")
    be = Image.open(backup(EMBER_NAME)).convert("RGBA")
    path = make_path()
    ember = make_ember()
    assert path.size == (512, 160) and ember.size == (128, 80)
    path.save(os.path.join(SPRITES, PATH_NAME))
    ember.save(os.path.join(SPRITES, EMBER_NAME))
    sheet = make_sheet(bp, be, path, ember)
    for name, im in [(PATH_NAME, path), (EMBER_NAME, ember)]:
        p = os.path.join(SPRITES, name)
        print(name, im.size, os.path.getsize(p), "bytes, alpha",
              im.getchannel("A").getextrema())
    print("sheet", sheet, os.path.getsize(sheet), "bytes")


if __name__ == "__main__":
    main()

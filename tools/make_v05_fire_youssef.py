#!/usr/bin/env python3
"""V05 valley FIRE/SHRINE props repaint — Youssef.
Painterly ember flame, copper bowl / black basalt brazier, black-marble
ash shrine with copper seal. Deterministic PIL, 4x supersampled.
In-place same sizes; originals backed up once to shots-v05/before/.
"""
import math, os, random, shutil
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "game/assets/sprites")
BEFORE = os.path.join(ROOT, "shots-v05/before")
SS = 4
rng = random.Random(20270105)

def C(hexs, a=255):
    h = hexs.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)
def lerp(c1, c2, t): return tuple(int(c1[i] + (c2[i]-c1[i])*t) for i in range(4))
def S(v): return v*SS
def pts(p): return [(S(x), S(y)) for x, y in p]

def canvas(w, h): return Image.new("RGBA", (S(w), S(h)), (0, 0, 0, 0))

def grad_poly(img, poly, top, bot, outline=None, ow=1):
    """Vertical-gradient filled polygon (painterly base tone)."""
    mask = Image.new("L", img.size, 0); md = ImageDraw.Draw(mask)
    md.polygon(pts(poly), fill=255)
    ys = [p[1] for p in poly]; y0, y1 = min(ys), max(ys)
    grad = Image.new("RGBA", img.size)
    gd = ImageDraw.Draw(grad)
    for y in range(S(int(y0)), S(int(y1))+1):
        t = (y/SS - y0) / max(1, (y1-y0)); gd.line([(0, y), (img.width, y)], fill=lerp(C(top), C(bot), t))
    img.paste(grad, (0, 0), mask)
    if outline:
        ImageDraw.Draw(img).polygon(pts(poly), outline=C(outline), width=S(ow))
    return mask

def grad_ellipse(img, box, top, bot, outline=None, ow=1):
    x0, y0, x1, y1 = box
    poly = [( (x0+x1)/2 + (x1-x0)/2*math.cos(a), (y0+y1)/2 + (y1-y0)/2*math.sin(a))
            for a in [i*math.pi/36 for i in range(72)]]
    return grad_poly(img, poly, top, bot, outline, ow)

def texture(img, mask, colors, n, size=(1, 3), alpha=(25, 90), streak=False):
    """Seeded speckle / brush streaks clipped to mask."""
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0)); d = ImageDraw.Draw(layer)
    bb = mask.getbbox()
    if not bb: return
    for _ in range(n):
        x = rng.uniform(bb[0], bb[2]); y = rng.uniform(bb[1], bb[3])
        if mask.getpixel((int(min(x, img.width-1)), int(min(y, img.height-1)))) == 0: continue
        col = C(rng.choice(colors), rng.randint(*alpha)); r = rng.uniform(*size)*SS
        if streak:
            ang = rng.uniform(-0.5, 0.5); ln = rng.uniform(4, 14)*SS
            d.line([(x, y), (x+ln*math.cos(ang), y+ln*math.sin(ang))], fill=col, width=max(1, int(r)))
        else:
            d.ellipse([x-r, y-r*0.7, x+r, y+r*0.7], fill=col)
    img.alpha_composite(layer)

def glow(img, cx, cy, rx, ry, color, alpha):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0)); d = ImageDraw.Draw(layer)
    for i in range(10, 0, -1):
        t = i/10; d.ellipse([S(cx-rx*t), S(cy-ry*t), S(cx+rx*t), S(cy+ry*t)],
                            fill=C(color, int(alpha*(1-t)**1.5)))
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(S(3))))

def flame(img, cx, base_y, w, h, lean=0.0, alpha=255):
    """Layered painterly flame tongues: outer ember -> amber -> pale core."""
    tongues = [(-0.42, 0.62, 0.34), (0.42, 0.58, 0.32), (-0.18, 0.85, 0.42),
               (0.20, 0.80, 0.40), (0.0, 1.0, 0.52)]
    layers = [("#a83c08", 1.00, 0.82), ("#e06a12", 0.80, 0.72), ("#f59a26", 0.60, 0.58),
              ("#ffc94f", 0.42, 0.42), ("#fff3c4", 0.24, 0.26)]
    for li, (col, hs, ws) in enumerate(layers):
        layer = Image.new("RGBA", img.size, (0, 0, 0, 0)); d = ImageDraw.Draw(layer)
        for off, th, tw in tongues:
            if li > 1 and abs(off) > 0.3: continue
            bx, by = cx + off*w, base_y
            hh, ww = h*th*hs, w*tw*ws*2
            tipx = bx + lean*hh + rng.uniform(-2, 2)
            # teardrop via sampled bezier-ish curve
            left, right = [], []
            for i in range(21):
                t = i/20; y = by - hh*t
                bulge = math.sin(math.pi*min(1, t*1.15))**0.8 * (1-t*0.85)
                xc = bx + (tipx-bx)*(t**1.6)
                left.append((xc - ww/2*bulge, y)); right.append((xc + ww/2*bulge, y))
            d.polygon(pts(left + right[::-1]), fill=C(col, alpha))
        img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(S(0.7 if li < 2 else 0.4))))
    # bright heart + ember sparks
    d = ImageDraw.Draw(img)
    d.polygon(pts([(cx, base_y-h*0.34), (cx+w*0.10, base_y-h*0.10), (cx+w*0.06, base_y-1), (cx-w*0.06, base_y-1), (cx-w*0.10, base_y-h*0.10)]), fill=C("#fffbe8", alpha))
    for _ in range(26 if w > 12 else 5):
        x = cx + rng.gauss(0, w*0.42); y = base_y - rng.uniform(h*0.35, h*1.25)
        r = rng.uniform(0.5, 1.4)
        d.ellipse([S(x-r), S(y-r), S(x+r), S(y+r)], fill=C(rng.choice(["#ffb347", "#ffd97a", "#ff7a26"]), rng.randint(120, 235)))

def finish(img, w, h):
    out = img.resize((w, h), Image.LANCZOS)
    out = ImageEnhance.Color(out).enhance(1.06)
    out = ImageEnhance.Sharpness(out).enhance(1.25)
    return out

# ---------------------------------------------------------------- brazier
def brazier():
    W, H = 128, 144; img = canvas(W, H); d = ImageDraw.Draw(img)
    glow(img, 64, 52, 58, 52, "#ff8a2a", 95)          # halo behind flame
    glow(img, 64, 130, 60, 15, "#ff9a3a", 110)         # warm light pool on ground
    d = ImageDraw.Draw(img)
    d.ellipse(pts([(8, 122), (120, 140)]), fill=C("#3a2418", 90))  # contact shadow
    # black basalt legs (tapered, faceted) + copper bands + feet
    for lx, spread in [(34, -7), (64, 0), (94, 7)]:
        leg = [(lx-8, 88), (lx+8, 88), (lx+spread+6, 132), (lx+spread-6, 132)]
        m = grad_poly(img, leg, "#4a423e", "#17130f", "#0d0a08")
        texture(img, m, ["#6a5c50", "#241c16", "#8a6a4a"], 90, (0.6, 1.8), (30, 80), streak=True)
        d = ImageDraw.Draw(img)
        d.line(pts([(lx-3, 92), (lx+spread-2, 128)]), fill=C("#9a7a58", 150), width=S(2))  # warm facet edge
        for by in (100, 120):  # copper bands
            t = (by-88)/44; bx = lx + spread*t
            d.line(pts([(bx-7.5, by), (bx+7.5, by)]), fill=C("#8a4c22"), width=S(2))
            d.line(pts([(bx-7.5, by-1), (bx+7.5, by-1)]), fill=C("#d89a58", 180), width=S(1))
        d.polygon(pts([(lx+spread-10, 132), (lx+spread+10, 132), (lx+spread+7, 138), (lx+spread-7, 138)]),
                  fill=C("#241c16"), outline=C("#0d0a08"), width=S(1))
    # copper bowl body
    bowl = [(14, 66), (114, 66), (102, 92), (82, 102), (46, 102), (26, 92)]
    m = grad_poly(img, bowl, "#c47a3e", "#4a2410", "#2a1408")
    texture(img, m, ["#e8a860", "#7a3c18", "#f2c184", "#3f7a6a"], 420, (0.7, 2.4), (25, 85))  # hammered + patina
    d = ImageDraw.Draw(img)
    # engraved diamond band
    for i in range(9):
        x = 28 + i*9; y = 84 - abs(i-4)*0.7
        d.polygon(pts([(x, y-4), (x+4, y), (x, y+4), (x-4, y)]), outline=C("#3a1c0a", 200), width=S(1))
        d.ellipse([S(x-1), S(y-1), S(x+1), S(y+1)], fill=C("#d8a868", 150))
    d.line(pts([(20, 74), (108, 74)]), fill=C("#5a2c12", 180), width=S(2))
    d.line(pts([(22, 76), (106, 76)]), fill=C("#f0b070", 160), width=S(1))
    # rim ellipse + inner coals
    grad_ellipse(img, (10, 56, 118, 78), "#e09a54", "#6a3414", "#2a1408")
    grad_ellipse(img, (17, 59, 111, 75), "#2a140c", "#120806")
    d = ImageDraw.Draw(img)
    for _ in range(46):  # coal lumps with ember cracks
        x = rng.gauss(64, 24); x = max(24, min(104, x))
        y = 67 + rng.gauss(0, 3.2) - abs(x-64)*0.03; r = rng.uniform(2.5, 5.5)
        d.ellipse([S(x-r), S(y-r*0.55), S(x+r), S(y+r*0.55)], fill=C(rng.choice(["#1c1210", "#2e1a12", "#3a2014"])))
        d.line(pts([(x-r*0.6, y), (x, y-r*0.3), (x+r*0.6, y+r*0.15)]),
               fill=C(rng.choice(["#ff7a1e", "#ffb347", "#ff4d08"]), rng.randint(170, 255)), width=S(1))
    # flame
    flame(img, 64, 68, 46, 62, lean=0.06)
    # rim highlight catching firelight (front lip)
    d = ImageDraw.Draw(img)
    d.arc([S(10), S(56), S(118), S(78)], 15, 165, fill=C("#ffd9a0", 235), width=S(2))
    d.arc([S(14), S(58), S(114), S(76)], 30, 150, fill=C("#fff0cc", 160), width=S(1))
    glow(img, 64, 62, 34, 16, "#ffab4a", 70)
    return finish(img, W, H)

# ---------------------------------------------------------------- shrine
def candle(img, x, y, s=1.0):
    d = ImageDraw.Draw(img)
    grad_ellipse(img, (x-6*s, y-2*s, x+6*s, y+3*s), "#c47a3e", "#5a2c12", "#2a1408")  # copper dish
    body = [(x-3.2*s, y-13*s), (x+3.2*s, y-13*s), (x+3.2*s, y), (x-3.2*s, y)]
    m = grad_poly(img, body, "#f2e4c8", "#a88a64", "#5a4630")
    d = ImageDraw.Draw(img)
    d.line(pts([(x-1.6*s, y-12*s), (x-1.6*s, y-2*s)]), fill=C("#fff6e0", 200), width=S(1))
    d.line(pts([(x+2.4*s, y-13*s), (x+2.4*s, y-6*s)]), fill=C("#e8d4ae"), width=S(2))  # wax drip
    flame(img, x, y-13*s, 7*s, 13*s, lean=0.05)

def shrine():
    W, H = 192, 256; img = canvas(W, H)
    glow(img, 96, 120, 88, 105, "#ff8a2a", 55)
    glow(img, 96, 240, 90, 17, "#ff9a3a", 105)         # warm light pool
    d = ImageDraw.Draw(img)
    d.ellipse(pts([(10, 232), (182, 252)]), fill=C("#33200f", 95))
    # stepped black-marble base (perspective tiers, ash-dusted tops)
    tiers = [([(22, 246), (170, 246), (158, 228), (34, 228)], "#3d383e", "#161318"),
             ([(36, 228), (156, 228), (146, 210), (46, 210)], "#494249", "#1c191f"),
             ([(52, 210), (140, 210), (132, 194), (60, 194)], "#554d55", "#221e26")]
    for poly, top, bot in tiers:
        m = grad_poly(img, poly, top, bot, "#0c0a0e")
        texture(img, m, ["#8a828e", "#241f28", "#c9bda8", "#6a5a48"], 260, (0.6, 2.0), (22, 75), streak=True)
        d = ImageDraw.Draw(img)
        d.line(pts([poly[3], poly[2]]), fill=C("#d8c4a4", 190), width=S(2))  # ash / firelit top edge
        # marble veins
        for _ in range(7):
            x = rng.uniform(poly[3][0]+8, poly[2][0]-8); y = rng.uniform(poly[3][1]+3, poly[0][1]-3)
            d.line(pts([(x, y), (x+rng.uniform(-14, 14), y+rng.uniform(2, 6))]), fill=C("#b8b0bc", 90), width=S(1))
    # side pillars: black basalt, copper caps, flame bowls
    for px in (38, 154):
        body = [(px-11, 196), (px+11, 196), (px+9, 138), (px-9, 138)]
        m = grad_poly(img, body, "#453f46", "#141116", "#0c0a0e")
        texture(img, m, ["#7a707c", "#201a22", "#9a7a58"], 200, (0.6, 1.9), (25, 80), streak=True)
        d = ImageDraw.Draw(img)
        d.line(pts([(px-6, 142), (px-7, 192)]), fill=C("#c99a68", 165), width=S(2))  # firelit edge
        d.rectangle([S(px-13), S(130), S(px+13), S(139)], fill=C("#8a4c22"), outline=C("#2a1408"), width=S(1))
        d.line(pts([(px-13, 132), (px+13, 132)]), fill=C("#f0b070"), width=S(2))
        d.rectangle([S(px-13), S(194), S(px+13), S(201)], fill=C("#241f28"), outline=C("#0c0a0e"), width=S(1))
        # copper flame bowl on cap
        grad_poly(img, [(px-12, 130), (px+12, 130), (px+6, 121), (px-6, 121)], "#c47a3e", "#4a2410", "#2a1408")
        grad_ellipse(img, (px-12, 117, px+12, 126), "#e09a54", "#3a1c0a", "#2a1408")
        flame(img, px, 121, 17, 30, lean=0.05 if px < 96 else -0.05)
    # central black-marble stele (faceted obelisk, warm left / dark right)
    left = [(72, 198), (96, 198), (96, 34), (84, 52), (74, 96)]
    right = [(96, 198), (120, 198), (118, 96), (108, 52), (96, 34)]
    m1 = grad_poly(img, left, "#5a525c", "#211c24", "#0c0a0e")
    texture(img, m1, ["#a89eae", "#2c252e", "#c9a878"], 340, (0.6, 2.0), (25, 85), streak=True)
    m2 = grad_poly(img, right, "#332e38", "#100d13", "#0c0a0e")
    texture(img, m2, ["#6a606e", "#18131c", "#8a6a4a"], 300, (0.6, 2.0), (22, 75), streak=True)
    d = ImageDraw.Draw(img)
    d.line(pts([(96, 36), (96, 196)]), fill=C("#d8b888", 170), width=S(2))       # centre ridge light
    d.line(pts([(76, 100), (84, 56)]), fill=C("#e8c898", 130), width=S(2))
    for _ in range(16):  # marble veins
        x = rng.uniform(76, 116); y = rng.uniform(60, 190)
        d.line(pts([(x, y), (x+rng.uniform(-10, 10), y+rng.uniform(8, 22))]), fill=C("#c4bcc8", rng.randint(50, 120)), width=S(1))
    # ember crack low on stele
    crack = [(84, 196), (88, 178), (83, 164), (90, 150)]
    d.line(pts(crack), fill=C("#0a0808"), width=S(3))
    d.line(pts(crack), fill=C("#ff7a1e", 190), width=S(1))
    # copper seal: ring, rivets, dark disc, glowing glyph
    glow(img, 96, 112, 42, 42, "#ff9a3a", 80)
    d = ImageDraw.Draw(img)
    for r, col in [(30, "#5a2c12"), (28, "#c47a3e"), (24, "#e8a860"), (21, "#7a3c18")]:
        d.ellipse([S(96-r), S(112-r), S(96+r), S(112+r)], fill=C(col))
    d.ellipse([S(96-19), S(112-19), S(96+19), S(112+19)], fill=C("#171017"), outline=C("#ffb35e"), width=S(1))
    for i in range(12):  # rivets
        a = i*math.pi/6; x, y = 96+25.5*math.cos(a), 112+25.5*math.sin(a)
        d.ellipse([S(x-1.8), S(y-1.8), S(x+1.8), S(y+1.8)], fill=C("#ffd9a0"), outline=C("#5a2c12"), width=S(1))
    d.arc([S(96-28), S(112-28), S(96+28), S(112+28)], 120, 300, fill=C("#ffe4b0", 220), width=S(3))
    # seal glyph: ember diamond + flame notch (abstract, no text)
    glyph = [(96, 96), (107, 112), (96, 128), (85, 112)]
    d.polygon(pts(glyph), outline=C("#ffab4a"), width=S(3))
    d.polygon(pts([(96, 103), (101, 112), (96, 121), (91, 112)]), fill=C("#ffc94f"))
    d.ellipse([S(93), S(109), S(99), S(115)], fill=C("#fff3c4"))
    for a in (45, 135, 225, 315):  # small seal ticks
        x1, y1 = 96+13*math.cos(math.radians(a)), 112+13*math.sin(math.radians(a))
        x2, y2 = 96+17*math.cos(math.radians(a)), 112+17*math.sin(math.radians(a))
        d.line(pts([(x1, y1), (x2, y2)]), fill=C("#ffab4a"), width=S(2))
    # copper chains pillar -> stele
    d = ImageDraw.Draw(img)
    for x0, x1 in [(49, 76), (143, 116)]:
        for i in range(9):
            t = i/8; x = x0+(x1-x0)*t; y = 146 + math.sin(math.pi*t)*9
            d.ellipse([S(x-2), S(y-2), S(x+2), S(y+2)], outline=C("#c47a3e"), width=S(1))
    # ash piles + scattered embers on steps
    for x, y, r in [(64, 207, 13), (128, 207, 11), (96, 224, 16), (58, 242, 12), (136, 242, 12)]:
        d.ellipse([S(x-r), S(y-4), S(x+r), S(y+4)], fill=C("#8a7f74", 70))
        d.ellipse([S(x-r*0.6), S(y-5), S(x+r*0.6), S(y+2)], fill=C("#b0a294", 55))
    for _ in range(34):
        x, y = rng.uniform(34, 158), rng.uniform(200, 244)
        d.ellipse([S(x-1), S(y-1), S(x+1), S(y+1)], fill=C(rng.choice(["#ffb347", "#ff7a26"]), rng.randint(90, 210)))
    # front candles on the steps
    for x, y in [(62, 226), (82, 226), (110, 226), (130, 226)]:
        candle(img, x, y, 0.95)
    glow(img, 96, 112, 26, 26, "#ffab4a", 55)
    return finish(img, W, H)

def main():
    os.makedirs(BEFORE, exist_ok=True)
    jobs = [("btv_prop_brazier_v05.png", brazier), ("btv_prop_ash_shrine_v05.png", shrine)]
    afters = {}
    for name, fn in jobs:
        src = os.path.join(SPR, name); bak = os.path.join(BEFORE, name)
        if not os.path.exists(bak): shutil.copy2(src, bak)
        im = fn(); im.save(src); afters[name] = im
        print(name, im.size, os.path.getsize(src), "backup", os.path.getsize(bak))
    # contact sheet: before/after on dark valley ground + hero for scale
    sheet = Image.new("RGB", (1180, 1080), (32, 29, 36)); d = ImageDraw.Draw(sheet)
    def place2(im, x, y, s, label):
        bg = Image.new("RGBA", im.size, (66, 58, 52, 255)); bg.alpha_composite(im.convert("RGBA"))
        bg = bg.resize((im.width*s, im.height*s), Image.NEAREST)
        sheet.paste(bg, (x, y)); d.text((x, y-16), label, fill=(255, 220, 170))
    place2(Image.open(os.path.join(BEFORE, jobs[0][0])), 20, 30, 3, "brazier BEFORE 128x144")
    place2(afters[jobs[0][0]], 430, 30, 3, "brazier AFTER")
    hero = Image.open(os.path.join(SPR, "btv_char_hero_idle_down_v05.png"))
    place2(hero, 850, 30, 2, "painted hero v05 (scale ref)")
    place2(Image.open(os.path.join(BEFORE, jobs[1][0])), 20, 540, 2, "ash shrine BEFORE 192x256")
    place2(afters[jobs[1][0]], 450, 540, 2, "ash shrine AFTER")
    place2(afters[jobs[0][0]], 880, 540, 1, "brazier 1x")
    place2(afters[jobs[1][0]], 880, 720, 1, "shrine 1x")
    out = os.path.join(ROOT, "shots-v05/youssef-sheet.png"); sheet.save(out)
    print("sheet", out, sheet.size)

if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Beyond the Veil boss art v03 — higher tier than v02.

256x256 idle sprites for 10 bosses, drawn supersampled (4x) with gradient
shading, rim light (top-left, per style sheet), clipped texture speckle,
cloth folds, faceted gems, slit glowing eyes and asymmetric, menacing
silhouettes. Palette-locked to cycle1-style.md core colors; all shading
is tints/shades derived from those base colors. Original procedural art,
no external assets. Idle frames first, for Lucas verdict.
"""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
S, SS = 256, 4
W = S * SS

# Locked palette (cycle1-style.md) + region accents already used in v02
C = dict(char="#1B1E24", char2="#2A2E36", ash_d="#4A4A4F", ash_l="#8A8D93",
         bone="#D8D2C4", copper_d="#8C5A2B", copper="#C47F42", flame="#6FC7E8",
         flame_d="#2E6E9E", ember="#E86A2C", ember_y="#F2B544", rust="#7A2E22",
         red="#C0392B", iron="#B9C4CC", scorch="#3A2A24", vein="#FF7A33",
         teal="#2E7E7A", sand="#D8B878", violet="#5A4A7A", ink="#232838")

def hx(h, a=255):
    h = h.lstrip('#')
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)

def mix(c1, c2, t):
    a, b = hx(c1) if isinstance(c1, str) else c1, hx(c2) if isinstance(c2, str) else c2
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (a[3],)

def shade(c, t):   # t>0 lighten toward bone, t<0 darken toward charcoal
    return mix(c, C['bone'], t) if t >= 0 else mix(c, C['char'], -t)

def P(pts):  # scale points 256-space -> supersampled
    return [(x * SS, y * SS) for x, y in pts]

def _gradient_layer(base, box, light=0.38, dark=0.42, diag=0.35):
    """Diagonal (top-left light) gradient RGBA layer for box (SS coords)."""
    x0, y0, x1, y1 = [int(v) for v in box]
    w, h = max(2, x1 - x0), max(2, y1 - y0)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = np.clip((yy / h) * (1 - diag) + (xx / w) * diag, 0, 1)
    top, mid, bot = shade(base, light), hx(base) if isinstance(base, str) else base, shade(base, -dark)
    arr = np.zeros((h, w, 4), np.uint8)
    for i in range(3):
        arr[..., i] = np.where(t < 0.5,
                               top[i] + (mid[i] - top[i]) * (t * 2),
                               mid[i] + (bot[i] - mid[i]) * ((t - 0.5) * 2))
    arr[..., 3] = mid[3]
    return Image.fromarray(arr, "RGBA"), (x0, y0)

def shape(im, pts, base, outline=True, ow=1.6, light=0.38, dark=0.42,
          rim=None, tex=0, seed=1, alpha=255):
    """Gradient-shaded polygon with dark outline, optional rim light + texture."""
    sp = P(pts)
    xs, ys = [p[0] for p in sp], [p[1] for p in sp]
    box = (min(xs), min(ys), max(xs), max(ys))
    layer, off = _gradient_layer(base, box, light, dark)
    if alpha < 255:
        layer.putalpha(layer.split()[3].point(lambda a: a * alpha // 255))
    mask = Image.new("L", layer.size, 0)
    ImageDraw.Draw(mask).polygon([(x - off[0], y - off[1]) for x, y in sp], fill=255)
    if alpha < 255:
        layer.putalpha(Image.fromarray(
            np.minimum(np.array(layer.split()[3]), np.array(mask)).astype(np.uint8), "L"))
    else:
        layer.putalpha(mask)
    im.alpha_composite(layer, off)
    d = ImageDraw.Draw(im)
    if tex:
        rng = random.Random(seed)
        for _ in range(int(tex*0.4)):
            x, y = rng.uniform(box[0], box[2]), rng.uniform(box[1], box[3])
            mx = min(mask.width - 1, max(0, int(x - off[0])))
            my = min(mask.height - 1, max(0, int(y - off[1])))
            if mask.getpixel((mx, my)) > 0:
                r = rng.uniform(0.7, 2.2) * SS / 2
                col = shade(base, rng.choice([-0.5, -0.3, 0.25, 0.45]))
                d.ellipse([x - r, y - r, x + r, y + r], fill=col[:3] + (48,))
    if rim:  # top-left rim: stroke edges facing up-left
        for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
            if (y2 - y1) + (x2 - x1) * 0.4 < 2:
                d.line(P([(x1, y1), (x2, y2)]), fill=hx(rim, 200), width=int(1.5 * SS))
    if outline:
        d.line(sp + [sp[0]], fill=hx(C['char']), width=int(ow * SS), joint="curve")
    return d

def ell(im, box, base, outline=True, ow=1.6, light=0.42, dark=0.45, rim=None, tex=0, seed=2, alpha=255):
    x0, y0, x1, y1 = box
    pts = [( (x0+x1)/2 + (x1-x0)/2*math.cos(math.radians(a)),
             (y0+y1)/2 + (y1-y0)/2*math.sin(math.radians(a))) for a in range(0, 360, 6)]
    return shape(im, pts, base, outline, ow, light, dark, rim, tex, seed, alpha)

def line(im, pts, color, w=2.0, alpha=255):
    d = ImageDraw.Draw(im)
    col = hx(color, alpha) if isinstance(color, str) else color[:3] + (alpha,)
    d.line(P(pts), fill=col, width=max(1, int(w * SS)), joint="curve")
    for x, y in (pts[0], pts[-1]):
        r = w * SS / 2
        d.ellipse([x*SS-r, y*SS-r, x*SS+r, y*SS+r], fill=col)
    return d

def limb(im, p1, p2, w1, w2, base, rim=None, tex=0, seed=3):
    """Tapered shaded limb between two points."""
    (x1, y1), (x2, y2) = p1, p2
    dx, dy = x2 - x1, y2 - y1
    L = max(1.0, math.hypot(dx, dy)); nx, ny = -dy / L, dx / L
    pts = [(x1 + nx*w1/2, y1 + ny*w1/2), (x2 + nx*w2/2, y2 + ny*w2/2),
           (x2 - nx*w2/2, y2 - ny*w2/2), (x1 - nx*w1/2, y1 - ny*w1/2)]
    shape(im, pts, base, rim=rim, tex=tex, seed=seed)
    ell(im, [x2-w2/2, y2-w2/2, x2+w2/2, y2+w2/2], base, ow=1.2)

def curve(im, pts, color, w=2.0, alpha=255):
    """Smooth Catmull-Rom-ish curve through points."""
    if len(pts) < 3:
        return line(im, pts, color, w, alpha)
    ext = [pts[0]] + list(pts) + [pts[-1]]; out = []
    for i in range(len(ext) - 3):
        p0, p1, p2, p3 = ext[i:i+4]
        for t in np.linspace(0, 1, 14, endpoint=False):
            out.append(tuple(0.5*((2*p1[k]) + (-p0[k]+p2[k])*t +
                       (2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*t*t +
                       (-p0[k]+3*p1[k]-3*p2[k]+p3[k])*t**3) for k in (0, 1)))
    out.append(pts[-1])
    return line(im, out, color, w, alpha)

def glow(im, cx, cy, r, color, a=110):
    ov = Image.new("RGBA", im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(ov)
    for i in range(int(r*SS), 0, -3*SS):
        d.ellipse([cx*SS-i, cy*SS-i, cx*SS+i, cy*SS+i],
                  fill=hx(color, int(a * (1 - i/(r*SS))**1.6) + 4))
    im.alpha_composite(ov.filter(ImageFilter.GaussianBlur(3*SS)))

def gem(im, cx, cy, rx, ry, base, core=None):
    """Faceted gem: 4 facet shades + bright core + sparkle."""
    shape(im, [(cx, cy-ry), (cx+rx, cy), (cx, cy+ry), (cx-rx, cy)], base, ow=1.4)
    shape(im, [(cx, cy-ry), (cx+rx, cy), (cx, cy)], shade(base, 0.25), outline=False)
    shape(im, [(cx, cy-ry), (cx-rx, cy), (cx, cy)], shade(base, 0.55), outline=False)
    shape(im, [(cx-rx, cy), (cx, cy+ry), (cx, cy)], shade(base, -0.25), outline=False)
    ell(im, [cx-rx*0.32, cy-ry*0.32, cx+rx*0.32, cy+ry*0.32], core or shade(base, 0.7), outline=False)
    line(im, [(cx-rx*0.5, cy-ry*0.55), (cx-rx*0.15, cy-ry*0.2)], C['bone'], 1.4, 220)

def slit_eyes(im, cx, cy, gap, color, w=11, slant=3.5, glow_r=13):
    """Menacing angled glowing slit eyes under brow shadow."""
    glow(im, cx, cy, glow_r, color, 90)
    for s in (-1, 1):
        ex = cx + s * gap
        shape(im, [(ex-w/2, cy-slant*s*0+ (slant if s<0 else 0)), (ex+w/2, cy+(0 if s<0 else slant)),
                   (ex+w/2-2, cy+4.5), (ex-w/2+2, cy+4.5)], color, outline=False, light=0.6, dark=0.1)
        line(im, [(ex-w/2-2, cy-4+(slant if s<0 else 0)), (ex+w/2+2, cy-4+(0 if s<0 else slant))],
             C['char'], 3.2)

def ground_shadow(im, cx=128, cy=234, w=86, a=130):
    ov = Image.new("RGBA", im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(ov)
    d.ellipse([(cx-w)*SS, (cy-11)*SS, (cx+w)*SS, (cy+11)*SS], fill=(12, 10, 16, a))
    im.alpha_composite(ov.filter(ImageFilter.GaussianBlur(4*SS)))

def particles(im, seed, color, n=26, box=(18, 20, 238, 236), rmax=2.6, alpha=170):
    rng = random.Random(seed); d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y = rng.uniform(box[0], box[2]), rng.uniform(box[1], box[3])
        r = rng.uniform(0.7, rmax)
        d.ellipse([(x-r)*SS, (y-r)*SS, (x+r)*SS, (y+r)*SS],
                  fill=hx(color, rng.randint(50, alpha)))

def folds(im, x_top, y_top, x_bot, y_bot, n, spread_top, spread_bot, color, alpha=110):
    for i in range(n):
        t = i / max(1, n - 1) - 0.5
        curve(im, [(x_top + t*spread_top, y_top),
                   ((x_top+x_bot)/2 + t*(spread_top+spread_bot)/2 + 4, (y_top+y_bot)/2),
                   (x_bot + t*spread_bot, y_bot)], color, 1.6, alpha)

def rivets(im, pts, r=2.6, base=None):
    for x, y in pts:
        ell(im, [x-r, y-r, x+r, y+r], base or C['copper'], ow=0.9, light=0.6)
        ell(im, [x-r*0.4, y-r*0.5, x+r*0.1, y], C['bone'], outline=False)

def cracks(im, lines, color, w=1.7):
    for pts in lines:
        line(im, pts, C['char'], w + 1.6, 200)
        line(im, pts, color, w)

def new_canvas():
    return Image.new("RGBA", (W, W), (0, 0, 0, 0))

# ---------------------------------------------------------------- bosses
def haris(im):
    ground_shadow(im, w=96)
    # dragging chain anchors
    for s, ax in ((-1, 26), (1, 232)):
        curve(im, [(128+s*52, 150), (128+s*86, 196), (ax, 226)], C['ash_d'], 5)
        for t in np.linspace(0.08, 0.92, 7):
            x = 128+s*52 + (ax-(128+s*52))*t; y = 150 + 76*t*t
            ell(im, [x-5, y-4, x+5, y+4], C['iron'], ow=1.1)
        shape(im, [(ax-16, 214), (ax+16, 214), (ax+8, 238), (ax-8, 238)], C['ash_d'],
              rim=C['ash_l'], tex=60, seed=11+s)
        shape(im, [(ax, 196), (ax+7, 216), (ax-7, 216)], C['iron'], rim=C['bone'])
    # massive stone legs, staggered stance
    limb(im, (102, 168), (88, 230), 34, 26, C['char2'], tex=90, seed=12)
    limb(im, (156, 168), (176, 228), 34, 26, C['char2'], tex=90, seed=13)
    shape(im, [(66, 226), (108, 226), (112, 240), (60, 240)], C['ash_d'], tex=50, seed=14)
    shape(im, [(154, 224), (198, 224), (206, 238), (150, 238)], C['ash_d'], tex=50, seed=15)
    # hunched torso slab, asymmetric
    shape(im, [(58, 92), (96, 66), (168, 62), (202, 96), (190, 178), (74, 182)],
          C['ash_d'], rim=C['ash_l'], tex=260, seed=16, light=0.3, dark=0.5)
    shape(im, [(58, 92), (96, 66), (128, 64), (122, 180), (74, 182)], C['char2'],
          outline=False, alpha=120)
    # chest plates + ember core with crack network
    shape(im, [(82, 96), (122, 86), (126, 128), (88, 138)], C['char2'], rim=C['ash_l'], tex=80, seed=17)
    shape(im, [(140, 84), (182, 94), (176, 136), (140, 128)], C['char2'], rim=C['ash_l'], tex=80, seed=18)
    glow(im, 131, 126, 34, C['ember'], 120)
    gem(im, 131, 126, 17, 24, C['ember'], C['ember_y'])
    cracks(im, [[(131, 104), (118, 88), (124, 72)], [(146, 118), (168, 108), (180, 118)],
                [(116, 140), (96, 152), (88, 168)], [(144, 146), (160, 162), (156, 176)]],
           C['vein'], 2.0)
    rivets(im, [(92, 100), (170, 100), (96, 168), (168, 166)])
    # huge left pauldron, smaller right (asymmetry)
    ell(im, [26, 58, 104, 122], C['copper_d'], rim=C['copper'], tex=120, seed=19)
    ell(im, [40, 68, 92, 108], C['copper'], ow=1.2, tex=60, seed=20)
    shape(im, [(30, 104), (100, 104), (92, 122), (38, 122)], C['rust'], tex=50, seed=21)
    ell(im, [168, 66, 222, 112], C['copper_d'], rim=C['copper'], tex=90, seed=22)
    # left arm knuckles to ground, right arm gripping hammer resting head-down
    limb(im, (58, 112), (40, 188), 30, 24, C['ash_d'], tex=100, seed=23)
    shape(im, [(16, 184), (64, 184), (68, 222), (20, 226)], C['char2'], rim=C['ash_l'], tex=90, seed=24)
    for i in range(4):
        line(im, [(28+i*11, 192), (28+i*11, 216)], C['char'], 2.4)
    limb(im, (196, 104), (216, 158), 28, 22, C['ash_d'], tex=90, seed=25)
    line(im, [(222, 128), (210, 216)], C['scorch'], 9)
    line(im, [(219, 132), (208, 210)], C['copper_d'], 3)
    shape(im, [(182, 204), (240, 198), (244, 236), (186, 240)], C['iron'],
          rim=C['bone'], tex=70, seed=26)
    line(im, [(184, 220), (242, 214)], C['copper'], 4)
    gem(im, 213, 219, 7, 9, C['ember'], C['ember_y'])
    # broken horned helm, sunken head
    shape(im, [(96, 78), (162, 78), (156, 34), (104, 30)], C['char2'],
          rim=C['ash_l'], tex=110, seed=27)
    shape(im, [(104, 34), (64, 8), (52, 16), (88, 52), (102, 58)], C['bone'], rim=C['bone'], tex=40, seed=28)
    shape(im, [(156, 36), (190, 16), (182, 44), (160, 58)], C['bone'], tex=40, seed=29)  # snapped horn
    line(im, [(98, 52), (160, 50)], C['copper'], 6)
    shape(im, [(112, 78), (148, 78), (142, 94), (118, 94)], C['ash_d'], tex=40, seed=30)
    slit_eyes(im, 129, 66, 15, C['ember_y'], w=15)
    particles(im, 31, C['vein'], 22, (30, 90, 226, 238))

def nassaj(im):
    ground_shadow(im, w=104)
    # 8 jointed spider legs
    for s in (-1, 1):
        for j in range(4):
            hip = (128+s*30, 128+j*14); knee = (128+s*(78+j*10), 92+j*26)
            foot = (128+s*(104-j*8), 234-j*6)
            limb(im, hip, knee, 13-j, 9-j, C['char2'], rim=C['violet'])
            limb(im, knee, foot, 8-j, 3.5, C['char'], rim=C['violet'])
            ell(im, [knee[0]-6, knee[1]-6, knee[0]+6, knee[1]+6], C['violet'], ow=1.1)
    # silk web strands behind
    for x in (16, 52, 204, 240):
        curve(im, [(x, 0), ((x+128)/2, 60), (128, 96)], C['bone'], 1.2, 80)
    for r in (46, 74, 102):
        pts = [(128+r*math.cos(math.radians(a)), 96+r*0.72*math.sin(math.radians(a)))
               for a in range(200, 341, 14)]
        line(im, pts, C['bone'], 1.1, 70)
    # elongated abdomen under tattered veil
    ell(im, [78, 116, 178, 226], C['violet'], rim=C['flame_d'], tex=140, seed=41, light=0.32, dark=0.5)
    for i, yy in enumerate((142, 164, 186, 206)):
        curve(im, [(88, yy), (128, yy+12), (168, yy)], C['violet'], 3, 150)
    glow(im, 128, 168, 26, C['violet'], 80)
    gem(im, 128, 168, 12, 16, C['violet'], C['flame'])
    # translucent veil layers
    for k, (wdt, a) in enumerate(((64, 70), (52, 95), (40, 130))):
        shape(im, [(128, 26+k*8), (128+wdt, 96), (128+wdt-14, 196-k*16), (128+16, 168-k*10),
                   (128, 202-k*14), (128-16, 168-k*10), (128-wdt+14, 196-k*16), (128-wdt, 96)],
              C['violet'], outline=False, alpha=a, light=0.42, dark=0.35)
    folds(im, 128, 60, 128, 196, 7, 70, 96, C['char'], 130)
    # hooded face, cluster of eyes
    ell(im, [102, 34, 154, 92], C['ink'], rim=C['flame'], light=0.35, dark=0.45)
    slit_eyes(im, 128, 62, 13, C['flame'], w=13)
    for s in (-1, 1):
        for dx, dy, r in ((24, -12, 3.4), (26, 4, 2.8), (20, 16, 2.4)):
            glow(im, 128+s*dx, 62+dy, 8, C['flame'], 70)
            ell(im, [128+s*dx-r, 62+dy-r, 128+s*dx+r, 62+dy+r], C['flame'], outline=False)
    curve(im, [(116, 84), (128, 90), (140, 84)], C['violet'], 2.4)
    # needle arms, one raised weaving
    limb(im, (104, 104), (52, 66), 11, 7, C['char2'], rim=C['violet'])
    limb(im, (152, 104), (206, 150), 11, 7, C['char2'], rim=C['violet'])
    for cx, cy, s in ((52, 66, -1), (206, 150, 1)):
        for k in (-14, 0, 14):
            line(im, [(cx, cy), (cx+s*30, cy+16+k)], C['iron'], 2.6)
    curve(im, [(30, 82), (84, 130), (196, 142)], C['bone'], 1.6, 170)
    # silk orb cradled low
    glow(im, 196, 182, 20, C['flame_d'], 60)
    ell(im, [176, 162, 216, 202], C['bone'], rim=C['bone'], tex=50, seed=42)
    for i in range(4):
        curve(im, [(180, 170+i*8), (196, 182), (212, 170+i*8)], C['ash_l'], 1.5, 180)
    particles(im, 43, C['flame'], 18, (24, 30, 232, 220), alpha=120)

def ghawwas(im):
    ground_shadow(im, w=96)
    # curling tentacles with suckers
    for i, (x, s) in enumerate(((70, -1), (104, -1), (154, 1), (190, 1))):
        pts = [(x, 184), (x+s*22, 212), (x+s*44, 204), (x+s*50, 178)]
        curve(im, pts, C['char'], 21)
        curve(im, pts, C['teal'], 15)
        curve(im, [(x-4, 180), (x+s*16, 204), (x+s*38, 196)], shade(C['teal'], 0.35), 4, 180)
        for t in (0.35, 0.6, 0.85):
            sx, sy = x+s*46*t, 196-14*t
            ell(im, [sx-4, sy-4, sx+4, sy+4], C['bone'], ow=0.9)
    # layered shell armor torso
    ell(im, [58, 104, 198, 214], C['copper_d'], rim=C['copper'], tex=160, seed=51)
    for i, (yy, wdt) in enumerate(((128, 62), (152, 68), (176, 62))):
        shape(im, [(128-wdt, yy), (128+wdt, yy), (128+wdt-16, yy+30), (128, yy+38),
                   (128-wdt+16, yy+30)], C['teal'] if i % 2 else C['copper'],
              rim=C['copper'] if i % 2 else C['ember_y'], tex=70, seed=52+i)
    glow(im, 128, 158, 24, C['flame'], 70)
    gem(im, 128, 158, 11, 15, C['flame_d'], C['flame'])
    # barnacles + patina
    rng = random.Random(53)
    for _ in range(16):
        x, y, r = rng.uniform(66, 190), rng.uniform(112, 200), rng.uniform(3, 7)
        ell(im, [x-r, y-r, x+r, y+r], C['bone'], ow=0.9, tex=10, seed=int(x))
    # massive copper diving helm
    glow(im, 128, 66, 40, C['flame_d'], 60)
    ell(im, [70, 12, 186, 122], C['copper'], rim=C['ember_y'], tex=170, seed=54)
    ell(im, [84, 24, 172, 108], C['copper_d'], ow=1.4, tex=90, seed=55)
    # glass porthole, face in dark water
    ell(im, [94, 34, 162, 100], C['flame_d'], rim=C['flame'], light=0.15, dark=0.55)
    ell(im, [102, 42, 154, 92], C['ink'], outline=False, light=0.05, dark=0.4)
    slit_eyes(im, 128, 64, 13, C['flame'], w=14, glow_r=16)
    curve(im, [(112, 84), (128, 90), (144, 84)], C['teal'], 3)
    line(im, [(106, 46), (124, 82)], C['bone'], 5, 110)  # glass reflection
    line(im, [(116, 42), (128, 66)], C['bone'], 2.6, 90)
    for a in range(0, 360, 30):
        x, y = 128+47*math.cos(math.radians(a)), 67+47*math.sin(math.radians(a))
        rivets(im, [(x, y)], 3.2, C['iron'])
    # side valves, top lamp, hose
    for s in (-1, 1):
        ell(im, [128+s*58-13, 58, 128+s*58+13, 84], C['copper_d'], rim=C['copper'], tex=40, seed=56+s)
        line(im, [(128+s*58, 62), (128+s*58, 80)], C['iron'], 3)
        line(im, [(128+s*50, 71), (128+s*66, 71)], C['iron'], 3)
    line(im, [(128, 14), (128, 2)], C['copper_d'], 7)
    glow(im, 128, 6, 14, C['ember_y'], 110)
    ell(im, [119, -3, 137, 13], C['ember_y'], rim=C['bone'])
    curve(im, [(178, 44), (224, 70), (216, 140), (192, 168)], C['char2'], 11)
    curve(im, [(178, 44), (224, 70), (216, 140), (192, 168)], C['ash_d'], 6)
    # harpoon arm raised, claw arm low
    limb(im, (182, 132), (222, 92), 20, 14, C['teal'], tex=60, seed=57)
    line(im, [(214, 116), (240, 30)], C['scorch'], 7)
    shape(im, [(240, 8), (250, 40), (232, 44), (234, 26)], C['iron'], rim=C['bone'])
    line(im, [(236, 34), (224, 44)], C['iron'], 3.4)
    limb(im, (74, 132), (38, 176), 20, 14, C['teal'], tex=60, seed=58)
    for k in (-16, 0, 16):
        curve(im, [(38, 176), (18, 190+k), (26, 210+k)], C['copper'], 6)
    for x, y, r in ((34, 56, 8), (52, 30, 5), (222, 150, 6), (238, 116, 4), (20, 110, 5)):
        ell(im, [x-r, y-r, x+r, y+r], C['flame'], outline=False, alpha=70)
        line(im, [(x-r*0.5, y-r*0.5), (x-r*0.1, y-r*0.1)], C['bone'], 2, 200)
    particles(im, 59, C['flame'], 20, (16, 20, 240, 226), alpha=110)

def marid(im):
    ground_shadow(im, w=78)
    # broken sun disc halo
    glow(im, 128, 64, 62, C['ember_y'], 90)
    ell(im, [62, 0, 194, 126], C['ember_y'], rim=C['bone'], tex=90, seed=61, light=0.35, dark=0.3)
    ell(im, [78, 14, 178, 112], C['ember'], ow=1.4, tex=70, seed=62)
    for a in range(0, 360, 24):
        if a in (96, 264):
            continue  # broken rays
        L = 20 if a % 48 else 30
        x1, y1 = 128+62*math.cos(math.radians(a)), 63+60*math.sin(math.radians(a))
        x2, y2 = 128+(62+L)*math.cos(math.radians(a)), 63+(60+L)*math.sin(math.radians(a))
        line(im, [(x1, y1), (x2, y2)], C['ember'], 7)
        line(im, [(x1, y1), (x2, y2)], C['ember_y'], 3)
    # sand tornado lower body, spiral bands
    for i, (wdt, yy) in enumerate(((66, 182), (56, 200), (42, 216), (26, 230))):
        ell(im, [128-wdt, yy-13, 128+wdt, yy+13], C['sand'] if i % 2 else C['copper'],
            rim=C['ember_y'], tex=90, seed=63+i)
    for i in range(5):
        curve(im, [(72+i*8, 176+i*12), (128, 188+i*12), (184-i*8, 174+i*12)],
              C['copper_d'], 3, 160)
    particles(im, 64, C['sand'], 34, (36, 150, 220, 242), rmax=3.2)
    # muscular torso, sash, gold cuffs
    shape(im, [(76, 88), (180, 88), (166, 186), (90, 186)], C['copper'],
          rim=C['ember_y'], tex=130, seed=65)
    ell(im, [92, 96, 126, 132], C['sand'], outline=False, alpha=150)
    ell(im, [130, 96, 164, 132], C['sand'], outline=False, alpha=110)
    curve(im, [(96, 140), (128, 150), (160, 140)], C['copper_d'], 4)
    shape(im, [(78, 118), (178, 150), (170, 176), (86, 144)], C['rust'], rim=C['ember'], tex=60, seed=66)
    glow(im, 128, 162, 22, C['ember'], 100)
    gem(im, 128, 162, 12, 16, C['ember'], C['ember_y'])
    # huge arms: left fist clenched, right gripping sun spear
    limb(im, (82, 100), (44, 152), 34, 26, C['copper'], tex=80, seed=67)
    ell(im, [22, 142, 66, 186], C['copper'], rim=C['ember_y'], tex=70, seed=68)
    for i in range(4):
        curve(im, [(30+i*10, 152), (30+i*10, 168)], C['copper_d'], 3)
    shape(im, [(52, 118), (78, 128), (70, 150), (46, 140)], C['ember_y'], rim=C['bone'], tex=30, seed=69)
    limb(im, (174, 100), (212, 140), 34, 26, C['copper'], tex=80, seed=70)
    shape(im, [(178, 118), (204, 128), (196, 150), (172, 140)], C['ember_y'], rim=C['bone'], tex=30, seed=71)
    line(im, [(204, 176), (228, 52)], C['scorch'], 8)
    shape(im, [(228, 16), (244, 58), (216, 64), (220, 40)], C['ember_y'], rim=C['bone'])
    gem(im, 230, 48, 6, 9, C['ember'], C['ember_y'])
    # turban crown, smoke beard, earrings
    ell(im, [102, 40, 154, 96], C['copper'], rim=C['ember_y'], tex=70, seed=72)
    shape(im, [(98, 58), (158, 58), (150, 30), (128, 18), (106, 30)], C['bone'],
          rim=C['bone'], tex=60, seed=73)
    curve(im, [(102, 48), (128, 40), (154, 48)], C['copper'], 5)
    gem(im, 128, 40, 8, 11, C['red'], C['ember_y'])
    for s in (-1, 1):
        ell(im, [128+s*30-6, 66, 128+s*30+6, 82], C['ember_y'], rim=C['bone'])
    shape(im, [(108, 82), (148, 82), (140, 116), (128, 104), (116, 118)], C['char2'],
          tex=70, seed=74, light=0.25, dark=0.5)
    slit_eyes(im, 128, 68, 13, C['ember_y'], w=14)
    particles(im, 75, C['vein'], 18, (30, 40, 226, 190))

def banna(im):
    ground_shadow(im, w=100)
    # crane frame behind, hanging block + hook
    line(im, [(34, 238), (34, 26), (206, 26)], C['copper_d'], 11)
    line(im, [(34, 26), (206, 26)], C['copper'], 4)
    line(im, [(34, 78), (92, 26)], C['copper_d'], 7)
    for x in range(52, 200, 24):
        rivets(im, [(x, 26)], 3)
    line(im, [(192, 26), (192, 66)], C['ash_l'], 4)
    shape(im, [(168, 66), (216, 66), (208, 96), (176, 96)], C['ash_d'],
          rim=C['ash_l'], tex=70, seed=81)
    curve(im, [(192, 96), (192, 112), (204, 116)], C['iron'], 6)
    # piston legs
    for s, x in ((-1, 92), (1, 164)):
        limb(im, (x, 176), (x+s*10, 228), 32, 26, C['char2'], tex=80, seed=82+s)
        line(im, [(x, 192), (x+s*8, 220)], C['iron'], 9)
        shape(im, [(x-26, 226), (x+28, 226), (x+34, 242), (x-30, 242)], C['ash_d'],
              rim=C['ash_l'], tex=50, seed=84+s)
    # riveted iron torso, furnace grate chest
    shape(im, [(62, 84), (194, 84), (186, 190), (70, 190)], C['ash_d'],
          rim=C['iron'], tex=220, seed=85, light=0.3, dark=0.5)
    shape(im, [(62, 84), (128, 84), (124, 190), (70, 190)], C['char2'], outline=False, alpha=110)
    line(im, [(64, 118), (192, 118)], C['char'], 4)
    line(im, [(66, 156), (190, 156)], C['char'], 4)
    glow(im, 128, 138, 30, C['ember'], 110)
    shape(im, [(96, 112), (160, 112), (160, 164), (96, 164)], C['char'], rim=C['copper'])
    for i in range(5):
        x = 104 + i*12
        line(im, [(x, 116), (x, 160)], C['ember'] if i % 2 else C['ember_y'], 5)
    line(im, [(98, 138), (158, 138)], C['iron'], 6)
    # anvil shoulder plate left, gear right
    shape(im, [(30, 76), (96, 76), (84, 94), (96, 108), (34, 108), (46, 92)], C['iron'],
          rim=C['bone'], tex=60, seed=86)
    for a in range(0, 360, 36):
        x, y = 196+24*math.cos(math.radians(a)), 92+24*math.sin(math.radians(a))
        shape(im, [(x-7, y-7), (x+7, y-7), (x+7, y+7), (x-7, y+7)], C['copper_d'], ow=1.1)
    ell(im, [176, 72, 216, 112], C['copper'], rim=C['ember_y'], tex=50, seed=87)
    ell(im, [188, 84, 204, 100], C['char'], ow=1.2)
    # giant fist left (weakness: sticks), crane-hook arm right
    limb(im, (70, 104), (46, 164), 32, 26, C['ash_d'], tex=90, seed=88)
    shape(im, [(16, 160), (76, 160), (80, 214), (20, 218)], C['ash_d'],
          rim=C['bone'], tex=100, seed=89)
    for i in range(4):
        line(im, [(30+i*13, 170), (30+i*13, 206)], C['ash_d'], 3.4)
        ell(im, [24+i*13, 160, 38+i*13, 176], C['iron'], ow=1.1)
    limb(im, (186, 108), (218, 154), 30, 24, C['ash_d'], tex=90, seed=90)
    curve(im, [(218, 154), (232, 184), (214, 204), (196, 192)], C['iron'], 10)
    curve(im, [(218, 154), (232, 184), (214, 204)], C['bone'], 3, 180)
    rivets(im, [(76, 96), (180, 96), (78, 178), (178, 178), (128, 92)])
    # furnace head + chimney smoke
    shape(im, [(94, 86), (162, 86), (156, 38), (100, 38)], C['char2'],
          rim=C['iron'], tex=110, seed=91)
    shape(im, [(108, 38), (148, 38), (142, 14), (114, 14)], C['copper_d'], rim=C['copper'], tex=50, seed=92)
    for i, (x, y, r) in enumerate(((128, 4, 10), (140, -4, 13), (156, -8, 16))):
        ell(im, [x-r, y-r, x+r, y+r], C['ash_l'], outline=False, alpha=90-i*18)
    glow(im, 128, 62, 20, C['ember'], 100)
    slit_eyes(im, 128, 60, 14, C['ember_y'], w=15)
    for i in range(4):
        line(im, [(112+i*10, 76), (112+i*10, 84)], C['ember'], 4)
    particles(im, 93, C['vein'], 20, (24, 60, 232, 236))

def katib(im):
    ground_shadow(im, w=84)
    # layered scroll wings with script + seals
    for s in (-1, 1):
        for k in range(3):
            x0, y0 = 128+s*(22+k*6), 96+k*16
            x1, y1 = 128+s*(112-k*12), 34+k*26
            shape(im, [(x0, y0), (x1, y1), (x1-s*8, y1+58), (x0+s*10, y0+52)],
                  C['bone'] if k % 2 == 0 else C['sand'], rim=C['bone'], tex=50, seed=101+k+s)
            for i in range(4):
                t = 0.25 + i*0.18
                curve(im, [(x0+s*16, y0+8+i*11), ((x0+x1)/2, (y0+y1)/2+16+i*11),
                           (x1-s*18, y1+18+i*11)], C['ink'], 2.2, 190)
        ell(im, [128+s*88-9, 118, 128+s*88+9, 136], C['red'], rim=C['ember'], tex=20, seed=104+s)
    # floating pages
    for x, y, s in ((30, 168, -1), (226, 150, 1), (44, 44, -1)):
        shape(im, [(x, y), (x+s*26, y-10), (x+s*30, y+22), (x+s*4, y+30)], C['bone'],
              rim=C['bone'], tex=24, seed=int(x))
        line(im, [(x+s*6, y+6), (x+s*22, y)], C['ink'], 2, 180)
        line(im, [(x+s*6, y+14), (x+s*22, y+8)], C['ink'], 2, 180)
    # tall gaunt robe, ink gradient, fold shading
    shape(im, [(104, 76), (152, 76), (176, 238), (80, 238)], C['ink'],
          rim=C['flame_d'], tex=120, seed=105, light=0.28, dark=0.55)
    shape(im, [(128, 76), (152, 76), (176, 238), (128, 238)], C['char2'], outline=False, alpha=120)
    folds(im, 128, 110, 128, 234, 7, 34, 78, C['char'], 150)
    line(im, [(128, 92), (128, 232)], C['copper'], 4)
    for yy in (116, 146, 176, 206):
        gem(im, 128, yy, 7, 9, C['flame_d'], C['flame'])
    # contract scroll held left, wax seal, ribbon
    limb(im, (108, 104), (66, 140), 15, 11, C['ink'], rim=C['flame_d'])
    shape(im, [(34, 112), (88, 100), (94, 176), (40, 188)], C['bone'],
          rim=C['bone'], tex=60, seed=106)
    for i in range(5):
        curve(im, [(46, 124+i*12), (64, 120+i*12), (82, 116+i*12)], C['ink'], 2.4, 200)
    ell(im, [54, 162, 76, 184], C['red'], rim=C['ember'], tex=24, seed=107)
    curve(im, [(65, 182), (58, 206), (66, 224)], C['red'], 5)
    # quill spear right
    limb(im, (148, 104), (196, 132), 15, 11, C['ink'], rim=C['flame_d'])
    line(im, [(188, 168), (222, 44)], C['bone'], 7)
    shape(im, [(222, 6), (248, 52), (224, 78), (210, 40)], C['flame'], rim=C['bone'], tex=40, seed=108)
    curve(im, [(224, 16), (228, 52)], C['flame_d'], 3)
    for i in range(4):
        line(im, [(226, 26+i*12), (240, 38+i*10)], C['flame_d'], 2.2, 180)
    glow(im, 228, 42, 18, C['flame'], 70)
    # masked face, tall hat, ink drips
    ell(im, [104, 30, 152, 86], C['bone'], rim=C['bone'], tex=14, seed=109)
    shape(im, [(100, 44), (156, 44), (146, 4), (110, 4)], C['ink'], rim=C['flame_d'], tex=50, seed=110)
    line(im, [(102, 42), (154, 42)], C['copper'], 5)
    gem(im, 128, 24, 6, 8, C['flame_d'], C['flame'])
    slit_eyes(im, 128, 60, 12, C['flame_d'], w=13)
    curve(im, [(116, 78), (128, 82), (140, 78)], C['ink'], 2.6)
    for x in (96, 160):
        curve(im, [(x, 224), (x, 240)], C['ink'], 5)
    particles(im, 111, C['flame'], 16, (24, 30, 232, 226), alpha=110)

def malik(im):
    ground_shadow(im, w=96)
    glow(im, 128, 110, 84, C['flame_d'], 70)
    # throne back integrated into silhouette, spires + veil arch
    shape(im, [(58, 240), (58, 66), (82, 30), (104, 58), (128, 22), (152, 58),
               (174, 30), (198, 66), (198, 240)], C['char2'], rim=C['flame'],
          tex=180, seed=121, light=0.34, dark=0.45)
    shape(im, [(74, 232), (74, 78), (182, 78), (182, 232)], C['violet'],
          rim=C['flame_d'], tex=100, seed=122, alpha=235)
    for x in (70, 128, 186):
        gem(im, x, 52 if x != 128 else 40, 7, 11, C['flame_d'], C['flame'])
    curve(im, [(74, 96), (128, 76), (182, 96)], C['flame_d'], 4, 200)
    # floating veil shards, varied sizes
    for x, y, s in ((30, 62, 17), (226, 52, 20), (38, 140, 13), (220, 148, 15), (62, 200, 10), (196, 206, 11)):
        glow(im, x, y, s+8, C['flame'], 60)
        gem(im, x, y, s*0.55, s, C['flame_d'], C['flame'])
    # layered royal veil cloak
    shape(im, [(128, 66), (172, 106), (188, 238), (68, 238), (84, 106)], C['ink'],
          rim=C['flame_d'], tex=130, seed=123, light=0.26, dark=0.55)
    shape(im, [(128, 66), (158, 116), (128, 224), (98, 116)], C['violet'],
          outline=False, alpha=170, light=0.3, dark=0.45)
    folds(im, 128, 130, 128, 234, 7, 44, 92, C['char'], 150)
    # ash fur collar
    for i in range(9):
        x = 88 + i*10
        shape(im, [(x, 92), (x+10, 92), (x+5, 116+(i % 2)*8)], C['ash_l'],
              rim=C['bone'], tex=20, seed=124+i)
    # cold-flame core
    glow(im, 128, 148, 32, C['flame'], 130)
    gem(im, 128, 148, 17, 26, C['flame_d'], C['flame'])
    curve(im, [(128, 112), (118, 130), (128, 148)], C['flame'], 3, 200)
    # arms: left open palm, right scepter
    limb(im, (92, 118), (58, 168), 19, 14, C['ink'], rim=C['flame_d'])
    ell(im, [42, 158, 72, 188], C['bone'], rim=C['bone'], tex=30, seed=133)
    for i in range(4):
        line(im, [(50+i*6, 166), (44+i*7, 150)], C['bone'], 3.4)
    limb(im, (164, 118), (202, 146), 19, 14, C['ink'], rim=C['flame_d'])
    line(im, [(196, 180), (220, 66)], C['copper'], 7)
    glow(im, 222, 52, 22, C['flame'], 100)
    gem(im, 222, 50, 13, 20, C['flame_d'], C['flame'])
    shape(im, [(206, 78), (238, 78), (222, 92)], C['copper'], rim=C['ember_y'])
    # crowned mask, veil strands
    ell(im, [102, 34, 154, 92], C['bone'], rim=C['bone'], tex=14, seed=134)
    for i, x in enumerate((106, 118, 128, 138, 150)):
        h = 30 if i == 2 else 20
        shape(im, [(x-7, 46), (x, 46-h), (x+7, 46)], C['copper'], rim=C['ember_y'], tex=16, seed=135+i)
        gem(im, x, 40-h//2, 3.5, 5, C['flame_d'], C['flame'])
    for s in (-1, 1):
        curve(im, [(128+s*24, 52), (128+s*34, 96), (128+s*28, 140)], C['flame_d'], 4, 160)
    slit_eyes(im, 128, 66, 13, C['flame'], w=14, glow_r=16)
    line(im, [(118, 84), (138, 84)], C['ink'], 3)
    particles(im, 141, C['flame'], 24, (20, 24, 236, 232), alpha=130)

def mutakabbir(im):
    ground_shadow(im, w=92)
    # layered peacock feather fan
    for a in range(-76, 77, 13):
        x = 128 + 104*math.sin(math.radians(a)); y = 138 - 118*math.cos(math.radians(a))
        curve(im, [(128, 150), ((128+x)/2, (150+y)/2 - 8), (x, y)], C['teal'], 10)
        ell(im, [x-13, y-19, x+13, y+19], C['flame_d'], rim=C['ember_y'], tex=30, seed=int(a+90))
        ell(im, [x-7, y-11, x+7, y+11], C['teal'], ow=1.1)
        ell(im, [x-3.5, y-6, x+3.5, y+6], C['ember_y'], outline=False)
    # cape + skirt
    shape(im, [(92, 120), (164, 120), (182, 238), (74, 238)], C['violet'],
          rim=C['flame_d'], tex=90, seed=151)
    folds(im, 128, 150, 128, 234, 6, 46, 84, C['char'], 140)
    # engraved gold armor
    shape(im, [(84, 88), (172, 88), (164, 178), (92, 178)], C['copper'],
          rim=C['ember_y'], tex=140, seed=152)
    shape(im, [(84, 88), (128, 88), (124, 178), (92, 178)], C['ember_y'], outline=False, alpha=130)
    for yy in (108, 132, 156):
        curve(im, [(92, yy), (128, yy+10), (164, yy)], C['copper_d'], 3.4)
    glow(im, 128, 130, 24, C['red'], 80)
    gem(im, 128, 130, 14, 20, C['red'], C['ember_y'])
    rivets(im, [(96, 98), (160, 98), (98, 166), (158, 166)])
    # mirror shield, reflection gradient + cracks of pride
    limb(im, (90, 108), (58, 142), 20, 15, C['copper'], tex=50, seed=153)
    ell(im, [14, 96, 88, 196], C['ember_y'], rim=C['bone'], tex=60, seed=154)
    ell(im, [26, 108, 76, 184], C['flame'], rim=C['bone'], light=0.55, dark=0.25)
    shape(im, [(34, 176), (52, 112), (64, 112), (48, 176)], C['bone'], outline=False, alpha=150)
    cracks(im, [[(66, 120), (56, 142), (64, 160)]], C['flame_d'], 1.6)
    gem(im, 51, 146, 7, 10, C['red'], C['ember_y'])
    # jeweled sword raised
    limb(im, (166, 108), (206, 132), 20, 15, C['copper'], tex=50, seed=155)
    line(im, [(198, 148), (232, 52)], C['iron'], 9)
    line(im, [(202, 142), (233, 58)], C['bone'], 3, 200)
    shape(im, [(232, 30), (244, 58), (226, 62)], C['bone'], rim=C['bone'])
    line(im, [(188, 136), (214, 152)], C['ember_y'], 7)
    gem(im, 200, 146, 6, 8, C['red'], C['ember_y'])
    # chin-up face, towering crown
    ell(im, [104, 42, 152, 96], C['sand'], rim=C['ember_y'], tex=14, seed=156)
    for i, x in enumerate((104, 116, 128, 140, 152)):
        h = 42 if i == 2 else 28
        shape(im, [(x-8, 54), (x, 54-h), (x+8, 54)], C['ember_y'], rim=C['bone'], tex=18, seed=157+i)
        gem(im, x, 48-h//2, 4, 6, C['red'] if i % 2 else C['flame_d'],
            C['ember_y'] if i % 2 else C['flame'])
    line(im, [(104, 54), (152, 54)], C['copper'], 6)
    slit_eyes(im, 128, 72, 12, C['char'], w=12, glow_r=4)
    curve(im, [(116, 90), (132, 86)], C['rust'], 3.4)  # smirk
    for s in (-1, 1):
        ell(im, [128+s*28-6, 76, 128+s*28+6, 94], C['ember_y'], rim=C['bone'])
    particles(im, 162, C['ember_y'], 18, (24, 30, 232, 226), alpha=120)

def qabid(im):
    ground_shadow(im, w=100)
    # layered ash wings, feather rows
    for s in (-1, 1):
        shape(im, [(128+s*18, 104), (128+s*116, 30), (128+s*102, 92), (128+s*114, 118),
                   (128+s*40, 150)], C['ash_d'], rim=C['ash_l'], tex=120, seed=171+s,
              light=0.28, dark=0.55)
        for row in range(3):
            for i in range(4):
                x = 128 + s*(44+i*20-row*8); y = 74 + row*26 + i*8
                curve(im, [(x, y), (x+s*22, y+18), (x+s*10, y+36)], C['char2'], 7)
                curve(im, [(x, y), (x+s*22, y+18)], C['ash_l'], 2, 150)
    # tattered robe, deep folds
    shape(im, [(128, 52), (168, 104), (184, 238), (156, 214), (136, 240), (118, 216),
               (96, 238), (72, 238), (88, 104)], C['char'], rim=C['ash_l'],
          tex=150, seed=173, light=0.24, dark=0.55)
    shape(im, [(128, 52), (154, 112), (128, 220), (102, 112)], C['char2'], outline=False, alpha=140)
    folds(im, 128, 120, 128, 234, 8, 40, 88, C['ash_d'], 110)
    # ribcage + ember heart
    for i, yy in enumerate((122, 140, 158, 176)):
        curve(im, [(94, yy), (128, yy+16), (162, yy)], C['bone'], 6)
        curve(im, [(94, yy), (128, yy+16), (162, yy)], shade(C['bone'], -0.35), 2.4, 160)
    line(im, [(128, 112), (128, 192)], C['bone'], 6)
    glow(im, 128, 148, 26, C['ember'], 120)
    gem(im, 128, 148, 13, 18, C['ember'], C['ember_y'])
    # great scythe, blade arc with edge highlight
    limb(im, (160, 118), (204, 142), 17, 13, C['char2'], rim=C['ash_l'])
    line(im, [(192, 196), (212, 52)], C['scorch'], 9)
    line(im, [(196, 188), (213, 60)], C['copper_d'], 3)
    pts = [(206+56*math.cos(math.radians(a)), 66+56*math.sin(math.radians(a)))
           for a in range(-96, 36, 8)]
    curve(im, pts, C['iron'], 13)
    curve(im, [(x-3, y+4) for x, y in pts], C['bone'], 3.4, 220)
    shape(im, [(256, 92), (230, 84), (238, 108)], C['iron'], rim=C['bone'])
    # skeletal claw arm
    limb(im, (96, 118), (56, 162), 17, 12, C['char2'], rim=C['ash_l'])
    for i, k in enumerate((-18, -6, 6, 18)):
        curve(im, [(56, 162), (34, 178+k), (40, 202+k)], C['bone'], 5)
    # skull hood
    shape(im, [(94, 96), (162, 96), (150, 30), (128, 18), (106, 30)], C['char'],
          rim=C['ash_l'], tex=90, seed=174, light=0.24, dark=0.55)
    ell(im, [102, 40, 154, 100], C['bone'], rim=C['bone'], tex=18, seed=175)
    shape(im, [(112, 92), (144, 92), (138, 108), (118, 108)], C['bone'], tex=30, seed=176)
    slit_eyes(im, 128, 66, 14, C['ember'], w=16, glow_r=18)
    shape(im, [(128, 74), (121, 88), (135, 88)], C['char'], outline=False)
    for i in range(5):
        line(im, [(116+i*6, 96), (116+i*6, 106)], C['char'], 2.2)
    cracks(im, [[(108, 48), (118, 60), (112, 72)]], C['ash_d'], 1.6)
    particles(im, 177, C['ash_l'], 36, (16, 30, 240, 240), rmax=3.4, alpha=150)
    particles(im, 178, C['vein'], 12, (60, 100, 200, 226))

def qalb(im):
    ground_shadow(im, w=104)
    # gnarled branches with ember fruit
    for s in (-1, 1):
        curve(im, [(128+s*16, 92), (128+s*62, 48), (128+s*102, 18)], C['scorch'], 17)
        curve(im, [(128+s*16, 92), (128+s*62, 48), (128+s*102, 18)], C['copper_d'], 6, 170)
        curve(im, [(128+s*52, 58), (128+s*92, 66), (128+s*112, 48)], C['scorch'], 10)
        curve(im, [(128+s*74, 36), (128+s*86, 8)], C['scorch'], 8)
        for x, y in ((128+s*100, 26), (128+s*108, 56), (128+s*84, 14)):
            glow(im, x, y+10, 13, C['ember'], 80)
            line(im, [(x, y), (x, y+8)], C['scorch'], 3)
            ell(im, [x-8, y+6, x+8, y+22], C['ember'], rim=C['ember_y'], tex=24, seed=int(x))
    # massive trunk, bark texture + knots
    shape(im, [(88, 78), (168, 78), (186, 240), (70, 240)], C['scorch'],
          rim=C['copper'], tex=300, seed=181, light=0.3, dark=0.55)
    shape(im, [(88, 78), (128, 78), (120, 240), (70, 240)], C['char2'], outline=False, alpha=110)
    for x in (96, 112, 146, 162):
        curve(im, [(x, 92), (x-8, 160), (x-2, 232)], C['char'], 4, 170)
        curve(im, [(x+4, 92), (x-3, 160), (x+3, 232)], C['copper_d'], 2, 150)
    for x, y in ((100, 120), (158, 104), (104, 204)):
        ell(im, [x-8, y-10, x+8, y+10], C['char2'], rim=C['copper_d'], tex=24, seed=int(x+y))
        ell(im, [x-3, y-4, x+3, y+4], C['char'], outline=False)
    # root arms with claw fingers
    for s in (-1, 1):
        limb(im, (128+s*36, 122), (128+s*88, 168), 24, 16, C['scorch'], tex=90, seed=182+s)
        for k in (-20, 0, 20):
            curve(im, [(128+s*88, 168), (128+s*112, 186+k), (128+s*104, 212+k)],
                  C['copper_d'], 7)
    # glowing heart, veins, cracks
    glow(im, 128, 156, 42, C['ember'], 140)
    shape(im, [(128, 116), (158, 136), (150, 178), (128, 198), (106, 178), (98, 136)],
          C['ember'], rim=C['ember_y'], tex=60, seed=184)
    shape(im, [(128, 130), (144, 144), (128, 182), (112, 144)], C['ember_y'], outline=False, alpha=220)
    ell(im, [120, 142, 136, 162], C['bone'], outline=False, alpha=200)
    cracks(im, [[(128, 116), (116, 96), (122, 82)], [(152, 146), (172, 136), (180, 148)],
                [(104, 160), (84, 172), (78, 190)], [(140, 188), (152, 208), (146, 226)]],
           C['vein'], 2.4)
    # face in bark: knot eyes, hollow mouth
    slit_eyes(im, 128, 96, 16, C['ember_y'], w=15, glow_r=16)
    ell(im, [112, 104, 144, 124], C['char'], rim=C['copper_d'])
    for i in range(4):
        shape(im, [(116+i*8, 106), (120+i*8, 106), (118+i*8, 116)], C['bone'], ow=0.8)
    # spreading roots
    for x, s in ((84, -1), (108, -1), (148, 1), (172, 1)):
        curve(im, [(x, 228), (x+s*26, 240), (x+s*52, 242)], C['scorch'], 13)
        curve(im, [(x, 228), (x+s*26, 240)], C['copper_d'], 4, 170)
    particles(im, 185, C['vein'], 26, (20, 30, 236, 238))
    particles(im, 186, C['ash_l'], 16, (20, 60, 236, 238), alpha=110)

BOSSES = [
    ("haris_aljisr", "حارس الجسر", "Haris al-Jisr", haris),
    ("nassaj_alzill", "نسّاج الظلّ", "Nassaj al-Zill", nassaj),
    ("alghawwas", "الغوّاص", "al-Ghawwas", ghawwas),
    ("almarid", "المارِد", "al-Marid", marid),
    ("albanna", "البنّاء", "al-Banna", banna),
    ("katib_alahd", "كاتب العهد", "Katib al-Ahd", katib),
    ("almalik_alsabi", "الملك السابع", "al-Malik al-Sabi", malik),
    ("almutakabbir", "الملك المتكبّر", "al-Mutakabbir (Tower)", mutakabbir),
    ("qabid_alramad", "قابض الرماد", "Qabid al-Ramad (Tower)", qabid),
    ("qalb_aljidhr", "قلب الجذر", "Qalb al-Jidhr", qalb),
]

def render(fn):
    im = new_canvas()
    fn(im)
    return im.resize((S, S), Image.LANCZOS)

def contact_sheet(sprites):
    cols, rows, cell, lab = 5, 2, 292, 82
    sheet = Image.new("RGB", (cols*cell+24, rows*(cell+lab)+92), hx(C['char'])[:3])
    d = ImageDraw.Draw(sheet)
    # subtle checker + vignette cells
    for r in range(rows):
        for c in range(cols):
            x0, y0 = 12+c*cell, 72+r*(cell+lab)
            for yy in range(0, cell, 24):
                for xx in range(0, cell, 24):
                    if (xx//24+yy//24) % 2 == 0:
                        d.rectangle([x0+xx, y0+yy, x0+xx+23, y0+yy+23], fill=hx(C['char2'])[:3])
            d.rectangle([x0, y0, x0+cell-1, y0+cell-1], outline=hx(C['copper_d'])[:3], width=2)
    try:
        title_f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 30)
        ar_f = ImageFont.truetype("/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf", 30)
        lat_f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 19)
    except OSError:
        title_f = ar_f = lat_f = ImageFont.load_default()
    d.text((18, 16), "Beyond the Veil - Boss Art v03 (256x256, idle)", font=title_f, fill=hx(C['bone'])[:3])
    d.text((18, 48), "gradient shading / rim light / texture / asymmetric silhouettes - palette-locked",
           font=lat_f, fill=hx(C['ash_l'])[:3])
    for i, ((slug, ar, lat, _fn), spr) in enumerate(zip(BOSSES, sprites)):
        r, c = divmod(i, cols)
        x0, y0 = 12+c*cell, 72+r*(cell+lab)
        big = spr.resize((cell-16, cell-16), Image.LANCZOS)
        sheet.paste(big, (x0+8, y0+8), big)
        d = ImageDraw.Draw(sheet)
        d.text((x0+cell//2, y0+cell+2), ar, font=ar_f, fill=hx(C['ember_y'])[:3],
               anchor="ma", direction="rtl", language="ar")
        d.text((x0+cell//2, y0+cell+52), lat, font=lat_f, fill=hx(C['ash_l'])[:3], anchor="ma")
    path = os.path.join(OUT, "btv_preview_boss_v03_contact_sheet.png")
    sheet.save(path)
    return path

def main():
    os.makedirs(OUT, exist_ok=True)
    sprites = []
    for slug, ar, lat, fn in BOSSES:
        spr = render(fn)
        spr.save(os.path.join(OUT, f"btv_boss_{slug}_idle_v03.png"))
        sprites.append(spr)
        print("wrote", slug, spr.size)
    print("contact sheet:", contact_sheet(sprites))

if __name__ == "__main__":
    main()

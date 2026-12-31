#!/usr/bin/env python3
"""Beyond the Veil boss art v02: 128x128 detailed sprites, palette-locked.
7 kings + 2 tower bosses + root heart. Frames: idle/attack/hurt/death/telegraph.
Original procedural pixel art (Pillow), no external assets.
"""
import math, os
from PIL import Image, ImageDraw, ImageEnhance

OUT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
S = 128
# Locked palette (cycle1-style.md) + region accents derived from it
C = dict(char="#1B1E24", char2="#2A2E36", ash_d="#4A4A4F", ash_l="#8A8D93",
         bone="#D8D2C4", copper_d="#8C5A2B", copper="#C47F42", flame="#6FC7E8",
         flame_d="#2E6E9E", ember="#E86A2C", ember_y="#F2B544", rust="#7A2E22",
         red="#C0392B", green="#5E9E4E", iron="#B9C4CC", scorch="#3A2A24",
         vein="#FF7A33", gold="#F2B544", teal="#2E7E7A", sand="#D8B878",
         violet="#5A4A7A", ink="#232838")

def hx(h, a=255):
    h = h.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)

def poly(d, pts, fill, outline=None, w=2):
    d.polygon(pts, fill=hx(fill) if isinstance(fill, str) else fill)
    if outline: d.line(pts + [pts[0]], fill=hx(outline), width=w, joint="curve")

def ell(d, box, fill, outline=None, w=2):
    d.ellipse(box, fill=hx(fill) if isinstance(fill, str) else fill,
              outline=hx(outline) if outline else None, width=w)

def line(d, pts, fill, w=3):
    d.line(pts, fill=hx(fill) if isinstance(fill, str) else fill, width=w, joint="curve")

def glow(im, cx, cy, r, color, a=90):
    ov = Image.new("RGBA", im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(ov)
    for i in range(r, 0, -4):
        d.ellipse([cx-i, cy-i, cx+i, cy+i], fill=hx(color, int(a*(1-i/r)+8)))
    im.alpha_composite(ov)

def eyes(d, x, y, gap, color, pose, r=3):
    for s in (-1, 1):
        ex = x + s*gap
        if pose == "hurt":
            line(d, [(ex-r, y-r), (ex+r, y+r)], color, 2); line(d, [(ex-r, y+r), (ex+r, y-r)], color, 2)
        else:
            ell(d, [ex-r, y-r, ex+r, y+r], color)
            ell(d, [ex-1, y-1, ex+1, y+1], C['bone'])

def shadow(d, cx=64, cy=116, w=44):
    ell(d, [cx-w, cy-6, cx+w, cy+6], (20, 18, 24, 110))

def cracks(d, pts_list, color):
    for pts in pts_list: line(d, pts, color, 2)

def arm(d, sx, sy, ex, ey, wdt, fill, outline=C['char']):
    line(d, [(sx, sy), (ex, ey)], outline, wdt+4); line(d, [(sx, sy), (ex, ey)], fill, wdt)
    ell(d, [ex-6, ey-6, ex+6, ey+6], fill, outline, 2)

# pose: (lean_x, weapon_raise, bob)
POSES = {"idle": (0, 0, 0), "attack": (6, 1, 2), "hurt": (-5, 0, -2),
         "death": (0, 0, 14), "telegraph": (0, 2, -3)}

def haris(d, im, pose, lx, wr, bob):
    y = bob; shadow(d)
    # chain anchors behind
    for s in (-1, 1):
        line(d, [(64+s*30, 70+y), (64+s*52, 108)], C['ash_d'], 4)
        poly(d, [(64+s*52, 100), (64+s*60, 116), (64+s*44, 116)], C['iron'], C['char'])
    # legs / stone body
    poly(d, [(44, 78+y), (58, 78+y), (56, 114), (42, 114)], C['char2'], C['char'])
    poly(d, [(70, 78+y), (84, 78+y), (86, 114), (72, 114)], C['char2'], C['char'])
    poly(d, [(36+lx, 40+y), (92+lx, 40+y), (88+lx, 84+y), (40+lx, 84+y)], C['ash_d'], C['char'], 3)
    poly(d, [(36+lx, 40+y), (64+lx, 40+y), (62+lx, 84+y), (40+lx, 84+y)], C['char2'])
    # ember core + cracks
    glow(im, 64+lx, 62+y, 18, C['ember'], 80)
    poly(d, [(64+lx, 48+y), (74+lx, 62+y), (64+lx, 78+y), (54+lx, 62+y)], C['ember_y'], C['rust'], 2)
    cracks(d, [[(46+lx, 48+y), (54+lx, 58+y), (50+lx, 70+y)], [(82+lx, 50+y), (76+lx, 62+y), (82+lx, 74+y)]], C['vein'])
    # pauldrons + arms, huge hammer right
    ell(d, [22+lx, 34+y, 52+lx, 58+y], C['copper_d'], C['char'], 3)
    ell(d, [76+lx, 34+y, 106+lx, 58+y], C['copper_d'], C['char'], 3)
    arm(d, 34+lx, 54+y, 24+lx, 84+y, 11, C['ash_d'])
    hx_, hy_ = (104, 26) if wr else (100, 62)
    arm(d, 94+lx, 54+y, hx_, hy_+14+y, 11, C['ash_d'])
    line(d, [(hx_, hy_+22+y), (hx_+6, hy_-8+y)], C['scorch'], 6)
    poly(d, [(hx_-6, hy_-22+y), (hx_+22, hy_-22+y), (hx_+22, hy_-4+y), (hx_-6, hy_-4+y)], C['iron'], C['char'], 3)
    line(d, [(hx_-6, hy_-13+y), (hx_+22, hy_-13+y)], C['copper'], 3)
    # horned helm head
    poly(d, [(48+lx, 42+y), (80+lx, 42+y), (76+lx, 16+y), (52+lx, 16+y)], C['char2'], C['char'], 3)
    for s in (-1, 1):
        poly(d, [(64+s*14+lx, 20+y), (64+s*34+lx, 6+y), (64+s*30+lx, 24+y), (64+s*16+lx, 30+y)], C['bone'], C['char'], 2)
    line(d, [(52+lx, 26+y), (76+lx, 26+y)], C['copper'], 4)
    eyes(d, 64+lx, 34+y, 8, C['ember_y'], pose)

def nassaj(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=52)
    # 6 spider legs
    for i, s in enumerate((-1, 1)):
        for j in range(3):
            kx, ky = 64+s*(38+j*6), 62+j*14+y
            line(d, [(64+s*16, 66+y), (kx, ky-16), (64+s*(52-j*4), 112)], C['char'], 7)
            line(d, [(64+s*16, 66+y), (kx, ky-16), (64+s*(52-j*4), 112)], C['violet'], 3)
    # silk threads
    for x in (14, 30, 98, 114):
        line(d, [(x, 0), (64, 44+y)], (216, 210, 196, 90), 1)
    # veiled cloak body
    poly(d, [(64+lx, 12+y), (88+lx, 52+y), (96+lx, 104+y), (78+lx, 92+y), (64+lx, 108+y),
             (50+lx, 92+y), (32+lx, 104+y), (40+lx, 52+y)], C['char'], C['violet'], 3)
    poly(d, [(64+lx, 12+y), (80+lx, 52+y), (64+lx, 96+y), (48+lx, 52+y)], C['char2'])
    # hood face + many eyes
    ell(d, [50+lx, 20+y, 78+lx, 50+y], C['char'], C['violet'], 2)
    eyes(d, 64+lx, 34+y, 7, C['flame'], pose)
    for s in (-1, 1):
        ell(d, [64+s*13-2+lx, 27+y, 64+s*13+2+lx, 31+y], C['flame'])
        ell(d, [64+s*12-2+lx, 41+y, 64+s*12+2+lx, 45+y], C['flame_d'])
    # long arms with needle claws
    for s in (-1, 1):
        ey = 30+y if wr else 78+y
        arm(d, 64+s*18+lx, 56+y, 64+s*44+lx, ey, 7, C['char2'])
        for k in (-6, 0, 6):
            line(d, [(64+s*44+lx, ey), (64+s*54+lx, ey+12+k)], C['iron'], 2)
    # silk orb
    glow(im, 64+lx, 68+y, 14, C['violet'], 70)
    ell(d, [56+lx, 60+y, 72+lx, 76+y], C['bone'], C['ash_l'], 2)
    line(d, [(58+lx, 64+y), (70+lx, 72+y)], C['ash_l'], 1); line(d, [(70+lx, 64+y), (58+lx, 72+y)], C['ash_l'], 1)

def ghawwas(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=48)
    # tentacles
    for i, x in enumerate((34, 50, 78, 94)):
        pts = [(x, 88+y), (x-8+ (i%2)*16, 102), (x+ (6 if i%2 else -6), 116)]
        line(d, pts, C['char'], 11); line(d, pts, C['teal'], 7)
        ell(d, [pts[2][0]-3, 110, pts[2][0]+3, 116], C['bone'])
    # shell armor body
    ell(d, [34+lx, 44+y, 94+lx, 96+y], C['copper_d'], C['char'], 3)
    ell(d, [42+lx, 50+y, 86+lx, 90+y], C['teal'], C['char'], 2)
    for r in (30, 22, 14):
        d.arc([64-r+lx, 70-r+y, 64+r+lx, 70+r+y], 20, 160, fill=hx(C['copper']), width=3)
    # copper diving helm
    glow(im, 64+lx, 34+y, 20, C['flame'], 50)
    ell(d, [42+lx, 10+y, 86+lx, 54+y], C['copper'], C['char'], 3)
    ell(d, [50+lx, 18+y, 78+lx, 46+y], C['flame_d'], C['char'], 3)
    ell(d, [54+lx, 22+y, 74+lx, 42+y], C['char'])
    eyes(d, 64+lx, 32+y, 6, C['flame'], pose)
    for a in range(0, 360, 45):
        x, yy = 64+21*math.cos(math.radians(a))+lx, 32+21*math.sin(math.radians(a))+y
        ell(d, [x-2, yy-2, x+2, yy+2], C['iron'])
    line(d, [(64+lx, 10+y), (64+lx, 2+y)], C['copper_d'], 5)
    ell(d, [60+lx, 0+y, 68+lx, 8+y], C['ember_y'], C['char'], 1)
    # harpoon arm
    hx_, hy_ = (108, 24) if wr else (104, 66)
    arm(d, 88+lx, 62+y, 98+lx, hy_+18+y, 9, C['teal'])
    line(d, [(98+lx, hy_+30+y), (hx_, hy_-16+y)], C['scorch'], 5)
    poly(d, [(hx_, hy_-28+y), (hx_+8, hy_-10+y), (hx_-6, hy_-12+y)], C['iron'], C['char'], 2)
    arm(d, 40+lx, 62+y, 26+lx, 86+y, 9, C['teal'])
    # bubbles
    for x, yy, r in ((24, 30, 5), (102, 44, 4), (110, 28, 6), (18, 52, 3)):
        d.ellipse([x-r, yy-r+y, x+r, yy+r+y], outline=hx(C['flame'], 180), width=2)

def marid(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=40)
    glow(im, 64+lx, 30+y, 26, C['ember_y'], 70)
    # sun disc behind head
    ell(d, [38+lx, 2+y, 90+lx, 54+y], C['ember_y'], C['ember'], 3)
    for a in range(0, 360, 30):
        x1, y1 = 64+27*math.cos(math.radians(a))+lx, 28+27*math.sin(math.radians(a))+y
        x2, y2 = 64+34*math.cos(math.radians(a))+lx, 28+34*math.sin(math.radians(a))+y
        line(d, [(x1, y1), (x2, y2)], C['ember'], 4)
    # sand tornado lower body
    for i, (wdt, yy) in enumerate(((34, 84), (28, 94), (20, 104), (12, 114))):
        ell(d, [64-wdt+lx, yy-7+y, 64+wdt+lx, yy+7+y], C['sand'] if i % 2 else C['copper'], C['copper_d'], 2)
    # muscular torso
    poly(d, [(42+lx, 38+y), (86+lx, 38+y), (78+lx, 86+y), (50+lx, 86+y)], C['copper'], C['char'], 3)
    poly(d, [(42+lx, 38+y), (64+lx, 38+y), (60+lx, 86+y), (50+lx, 86+y)], C['sand'])
    line(d, [(50+lx, 56+y), (78+lx, 56+y)], C['copper_d'], 3)
    poly(d, [(64+lx, 60+y), (72+lx, 70+y), (64+lx, 80+y), (56+lx, 70+y)], C['ember'], C['rust'], 2)
    # huge arms, one raised with sun spear
    arm(d, 44+lx, 46+y, 22+lx, 76+y, 13, C['copper'])
    hx_, hy_ = (106, 18) if wr else (102, 60)
    arm(d, 84+lx, 46+y, hx_-6, hy_+16+y, 13, C['copper'])
    line(d, [(hx_-4, hy_+28+y), (hx_+4, hy_-18+y)], C['scorch'], 5)
    poly(d, [(hx_+4, hy_-32+y), (hx_+12, hy_-12+y), (hx_-4, hy_-14+y)], C['ember_y'], C['ember'], 2)
    # head turban crown beard
    ell(d, [52+lx, 16+y, 76+lx, 44+y], C['copper'], C['char'], 2)
    poly(d, [(50+lx, 22+y), (78+lx, 22+y), (74+lx, 10+y), (54+lx, 10+y)], C['bone'], C['copper_d'], 2)
    ell(d, [60+lx, 12+y, 68+lx, 20+y], C['red'], C['char'], 1)
    poly(d, [(54+lx, 38+y), (74+lx, 38+y), (64+lx, 54+y)], C['char2'])
    eyes(d, 64+lx, 30+y, 6, C['ember_y'], pose)

def banna(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=50)
    # crane beam behind
    line(d, [(18, 116), (18, 14+y), (104, 14+y)], C['copper_d'], 6)
    line(d, [(18, 30+y), (44, 14+y)], C['copper_d'], 4)
    line(d, [(96, 14+y), (96, 34+y)], C['ash_l'], 3)
    poly(d, [(86, 34+y), (106, 34+y), (102, 48+y), (90, 48+y)], C['ash_d'], C['char'], 2)
    # legs pistons
    for s in (-1, 1):
        poly(d, [(64+s*20-9, 80+y), (64+s*20+9, 80+y), (64+s*22+10, 114), (64+s*22-10, 114)], C['char2'], C['char'], 2)
        line(d, [(64+s*20, 88+y), (64+s*21, 106)], C['iron'], 5)
    # iron torso anvil chest
    poly(d, [(34+lx, 36+y), (94+lx, 36+y), (90+lx, 86+y), (38+lx, 86+y)], C['ash_d'], C['char'], 3)
    poly(d, [(34+lx, 36+y), (64+lx, 36+y), (62+lx, 86+y), (38+lx, 86+y)], C['char2'])
    poly(d, [(48+lx, 52+y), (80+lx, 52+y), (74+lx, 62+y), (80+lx, 72+y), (48+lx, 72+y), (54+lx, 62+y)], C['iron'], C['char'], 2)
    for x in (42, 86):
        for yy in (44, 78): ell(d, [x-3+lx, yy-3+y, x+3+lx, yy+3+y], C['copper'])
    # giant iron hands
    arm(d, 38+lx, 48+y, 24+lx, 80+y, 12, C['ash_d'])
    poly(d, [(12+lx, 78+y), (36+lx, 78+y), (34+lx, 98+y), (14+lx, 98+y)], C['iron'], C['char'], 3)
    hx_, hy_ = (104, 30) if wr else (100, 74)
    arm(d, 90+lx, 48+y, hx_, hy_+y, 12, C['ash_d'])
    poly(d, [(hx_-12, hy_-4+y), (hx_+14, hy_-4+y), (hx_+12, hy_+18+y), (hx_-10, hy_+18+y)], C['iron'], C['char'], 3)
    for k in (-7, 0, 7): line(d, [(hx_+k, hy_+2+y), (hx_+k, hy_+14+y)], C['ash_d'], 2)
    # furnace head
    poly(d, [(48+lx, 38+y), (80+lx, 38+y), (78+lx, 14+y), (50+lx, 14+y)], C['char2'], C['char'], 3)
    poly(d, [(54+lx, 14+y), (74+lx, 14+y), (70+lx, 4+y), (58+lx, 4+y)], C['copper_d'], C['char'], 2)
    glow(im, 64+lx, 28+y, 12, C['ember'], 70)
    eyes(d, 64+lx, 26+y, 7, C['ember_y'], pose)
    line(d, [(56+lx, 34+y), (72+lx, 34+y)], C['ember'], 3)

def katib(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=42)
    # scroll wings
    for s in (-1, 1):
        poly(d, [(64+s*14+lx, 44+y), (64+s*56+lx, 22+y), (64+s*52+lx, 66+y), (64+s*18+lx, 76+y)], C['bone'], C['copper_d'], 2)
        for i in range(3):
            line(d, [(64+s*(24+i*8)+lx, 40+i*8+y), (64+s*(46)+lx, 34+i*10+y)], C['ink'], 2)
    # tall thin robe
    poly(d, [(52+lx, 34+y), (76+lx, 34+y), (88+lx, 114), (40+lx, 114)], C['ink'], C['char'], 3)
    poly(d, [(64+lx, 34+y), (76+lx, 34+y), (88+lx, 114), (64+lx, 114)], C['char2'])
    line(d, [(64+lx, 44+y), (64+lx, 110)], C['copper'], 3)
    for yy in (56, 72, 88):
        ell(d, [60+lx, yy+y, 68+lx, yy+8+y], C['flame_d'], C['flame'], 1)
    # contract scroll held left
    arm(d, 54+lx, 52+y, 34+lx, 72+y, 7, C['ink'])
    poly(d, [(20+lx, 58+y), (44+lx, 52+y), (46+lx, 88+y), (22+lx, 94+y)], C['bone'], C['copper_d'], 2)
    for i in range(4): line(d, [(26+lx, 64+i*7+y), (40+lx, 61+i*7+y)], C['ink'], 2)
    ell(d, [30+lx, 84+y, 38+lx, 92+y], C['red'], C['rust'], 1)
    # quill spear right
    hx_, hy_ = (104, 20) if wr else (100, 62)
    arm(d, 74+lx, 52+y, hx_-8, hy_+18+y, 7, C['ink'])
    line(d, [(hx_-6, hy_+32+y), (hx_+2, hy_-10+y)], C['bone'], 5)
    poly(d, [(hx_+2, hy_-30+y), (hx_+16, hy_-6+y), (hx_-2, hy_-2+y)], C['flame'], C['flame_d'], 2)
    # masked head tall hat
    ell(d, [52+lx, 14+y, 76+lx, 40+y], C['bone'], C['char'], 2)
    poly(d, [(50+lx, 20+y), (78+lx, 20+y), (72+lx, 2+y), (56+lx, 2+y)], C['ink'], C['copper'], 2)
    eyes(d, 64+lx, 28+y, 6, C['flame_d'], pose)
    line(d, [(58+lx, 36+y), (70+lx, 36+y)], C['ink'], 2)
    # ink drips
    for x in (48, 80): line(d, [(x+lx, 104), (x+lx, 114)], C['ink'], 3)

def malik(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=48)
    glow(im, 64+lx, 44+y, 34, C['flame_d'], 60)
    # floating veil shards
    for x, yy, s in ((18, 30, 10), (110, 26, 12), (24, 66, 8), (106, 70, 9), (64, 6, 8)):
        poly(d, [(x, yy-s+y), (x+s//2, yy+y), (x, yy+s+y), (x-s//2, yy+y)], C['flame'], C['flame_d'], 2)
    # throne back
    poly(d, [(34+lx, 110), (34+lx, 26+y), (48+lx, 10+y), (64+lx, 24+y), (80+lx, 10+y), (94+lx, 26+y), (94+lx, 110)], C['char'], C['flame_d'], 3)
    poly(d, [(42+lx, 104), (42+lx, 34+y), (86+lx, 34+y), (86+lx, 104)], C['char2'])
    # royal veil cloak
    poly(d, [(64+lx, 30+y), (86+lx, 54+y), (92+lx, 112), (36+lx, 112), (42+lx, 54+y)], C['ink'], C['flame_d'], 3)
    poly(d, [(64+lx, 30+y), (80+lx, 58+y), (64+lx, 104), (48+lx, 58+y)], C['violet'])
    # cold flame core
    glow(im, 64+lx, 66+y, 16, C['flame'], 90)
    poly(d, [(64+lx, 50+y), (73+lx, 66+y), (64+lx, 84+y), (55+lx, 66+y)], C['flame'], C['bone'], 2)
    # arms + scepter
    arm(d, 46+lx, 56+y, 30+lx, 84+y, 9, C['ink'])
    hx_, hy_ = (102, 22) if wr else (98, 64)
    arm(d, 82+lx, 56+y, hx_-6, hy_+16+y, 9, C['ink'])
    line(d, [(hx_-4, hy_+30+y), (hx_+2, hy_-12+y)], C['copper'], 5)
    poly(d, [(hx_+2, hy_-28+y), (hx_+12, hy_-12+y), (hx_+2, hy_+2+y), (hx_-8, hy_-12+y)], C['flame'], C['bone'], 2)
    # crowned masked head
    ell(d, [50+lx, 16+y, 78+lx, 46+y], C['bone'], C['char'], 2)
    for i, x in enumerate((52, 60, 68, 76)):
        h = 16 if i in (1, 2) else 11
        poly(d, [(x-4+lx, 20+y), (x+lx, 20-h+y), (x+4+lx, 20+y)], C['copper'], C['char'], 1)
    eyes(d, 64+lx, 32+y, 7, C['flame'], pose)
    line(d, [(58+lx, 40+y), (70+lx, 40+y)], C['ink'], 2)

def mutakabbir(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=46)
    # peacock-feather cape fan
    for a in range(-70, 71, 20):
        x = 64 + 52*math.sin(math.radians(a)) + lx; yy = 62 - 48*math.cos(math.radians(a)) + y
        line(d, [(64+lx, 70+y), (x, yy)], C['teal'], 7)
        ell(d, [x-7, yy-9, x+7, yy+9], C['flame_d'], C['gold'], 2)
        ell(d, [x-3, yy-4, x+3, yy+4], C['gold'])
    # gold armor body
    poly(d, [(44+lx, 40+y), (84+lx, 40+y), (80+lx, 88+y), (48+lx, 88+y)], C['copper'], C['char'], 3)
    poly(d, [(44+lx, 40+y), (64+lx, 40+y), (62+lx, 88+y), (48+lx, 88+y)], C['gold'])
    poly(d, [(64+lx, 48+y), (74+lx, 62+y), (64+lx, 78+y), (54+lx, 62+y)], C['red'], C['rust'], 2)
    poly(d, [(50+lx, 88+y), (78+lx, 88+y), (84+lx, 114), (44+lx, 114)], C['violet'], C['char'], 2)
    # mirror shield left
    arm(d, 46+lx, 52+y, 32+lx, 70+y, 9, C['copper'])
    ell(d, [12+lx, 48+y, 44+lx, 92+y], C['iron'], C['gold'], 4)
    ell(d, [19+lx, 56+y, 37+lx, 84+y], C['flame'], C['flame_d'], 2)
    line(d, [(22+lx, 82+y), (34+lx, 58+y)], C['bone'], 3)
    # jeweled sword right
    hx_, hy_ = (106, 18) if wr else (102, 60)
    arm(d, 82+lx, 52+y, hx_-6, hy_+16+y, 9, C['copper'])
    line(d, [(hx_-4, hy_+18+y), (hx_+6, hy_-24+y)], C['iron'], 6)
    poly(d, [(hx_+6, hy_-34+y), (hx_+12, hy_-18+y), (hx_+0, hy_-20+y)], C['bone'], C['ash_l'], 1)
    ell(d, [hx_-9, hy_+12+y, hx_-1, hy_+20+y], C['red'], C['char'], 1)
    # tall crown head, chin up
    ell(d, [52+lx, 18+y, 76+lx, 44+y], C['sand'], C['char'], 2)
    for i, x in enumerate((52, 58, 64, 70, 76)):
        h = 22 if i == 2 else 15
        poly(d, [(x-4+lx, 22+y), (x+lx, 22-h+y), (x+4+lx, 22+y)], C['gold'], C['copper_d'], 1)
        ell(d, [x-2+lx, 18-h+y, x+2+lx, 22-h+y], C['red'] if i % 2 else C['flame'])
    eyes(d, 64+lx, 32+y, 6, C['char'], pose)
    line(d, [(58+lx, 39+y), (70+lx, 37+y)], C['rust'], 2)

def qabid(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=50)
    # ash wings
    for s in (-1, 1):
        poly(d, [(64+s*12+lx, 46+y), (64+s*58+lx, 14+y), (64+s*50+lx, 44+y), (64+s*58+lx, 58+y), (64+s*20+lx, 72+y)], C['ash_d'], C['char'], 2)
        for i in range(3):
            line(d, [(64+s*16+lx, 52+i*6+y), (64+s*(48-i*6)+lx, 28+i*14+y)], C['ash_l'], 2)
    # tattered robe
    poly(d, [(64+lx, 22+y), (84+lx, 52+y), (90+lx, 112), (76+lx, 100), (64+lx, 114), (52+lx, 100), (38+lx, 112), (44+lx, 52+y)], C['char'], C['ash_d'], 3)
    poly(d, [(64+lx, 22+y), (78+lx, 56+y), (64+lx, 100), (50+lx, 56+y)], C['char2'])
    # ribcage
    for i, yy in enumerate((58, 68, 78)):
        d.arc([48+lx, yy-8+y, 80+lx, yy+10+y], 15, 165, fill=hx(C['bone']), width=3)
    glow(im, 64+lx, 68+y, 13, C['ember'], 70)
    ell(d, [58+lx, 62+y, 70+lx, 74+y], C['ember_y'], C['rust'], 2)
    # scythe
    hx_, hy_ = (104, 16) if wr else (100, 58)
    arm(d, 80+lx, 56+y, hx_-8, hy_+20+y, 8, C['char2'])
    line(d, [(hx_-10, hy_+44+y), (hx_+2, hy_-18+y)], C['scorch'], 6)
    d.arc([hx_-34, hy_-42+y, hx_+26, hy_+18+y], 300, 80, fill=hx(C['iron']), width=7)
    d.arc([hx_-34, hy_-42+y, hx_+26, hy_+18+y], 300, 80, fill=hx(C['bone']), width=2)
    arm(d, 48+lx, 56+y, 30+lx, 82+y, 8, C['char2'])
    for k in (-5, 0, 5): line(d, [(30+lx, 82+y), (24+lx, 94+k+y)], C['bone'], 2)
    # skull hood
    poly(d, [(46+lx, 44+y), (82+lx, 44+y), (76+lx, 12+y), (52+lx, 12+y)], C['char'], C['ash_d'], 3)
    ell(d, [52+lx, 18+y, 76+lx, 46+y], C['bone'], C['char'], 2)
    eyes(d, 64+lx, 30+y, 7, C['ember'], pose, r=4)
    poly(d, [(64+lx, 34+y), (60+lx, 40+y), (68+lx, 40+y)], C['char'])
    for x in (58, 62, 66, 70): line(d, [(x+lx, 42+y), (x+lx, 46+y)], C['char'], 1)
    # ash particles
    for x, yy in ((22, 90), (106, 96), (34, 108), (94, 112)):
        ell(d, [x-2, yy-2, x+2, yy+2], C['ash_l'])

def qalb(d, im, pose, lx, wr, bob):
    y = bob; shadow(d, w=52)
    # branches
    for s in (-1, 1):
        line(d, [(64+s*10+lx, 44+y), (64+s*44+lx, 16+y), (64+s*56+lx, 4+y)], C['scorch'], 9)
        line(d, [(64+s*30+lx, 28+y), (64+s*52+lx, 34+y)], C['scorch'], 6)
        for x, yy in ((64+s*52, 12), (64+s*44, 30)):
            ell(d, [x-6+lx, yy-6+y, x+6+lx, yy+6+y], C['ember'] if s > 0 else C['ash_d'], C['char'], 1)
    # trunk body
    poly(d, [(46+lx, 36+y), (82+lx, 36+y), (90+lx, 114), (38+lx, 114)], C['scorch'], C['char'], 3)
    poly(d, [(46+lx, 36+y), (64+lx, 36+y), (60+lx, 114), (38+lx, 114)], C['char2'])
    for x in (50, 78): line(d, [(x+lx, 44+y), (x-4+lx, 104)], C['copper_d'], 3)
    # root arms
    for s in (-1, 1):
        ey = 34+y if (wr and s > 0) else 84+y
        arm(d, 64+s*20+lx, 56+y, 64+s*46+lx, ey, 10, C['scorch'])
        for k in (-8, 0, 8): line(d, [(64+s*46+lx, ey), (64+s*56+lx, ey+12+k)], C['copper_d'], 3)
    # glowing heart core
    glow(im, 64+lx, 68+y, 22, C['ember'], 100)
    poly(d, [(64+lx, 50+y), (78+lx, 62+y), (72+lx, 82+y), (64+lx, 90+y), (56+lx, 82+y), (50+lx, 62+y)], C['ember'], C['rust'], 3)
    poly(d, [(64+lx, 58+y), (71+lx, 66+y), (64+lx, 80+y), (57+lx, 66+y)], C['ember_y'])
    cracks(d, [[(64+lx, 50+y), (58+lx, 40+y)], [(72+lx, 66+y), (82+lx, 60+y)], [(56+lx, 72+y), (46+lx, 78+y)]], C['vein'])
    # face in bark
    eyes(d, 64+lx, 38+y, 8, C['ember_y'], pose)
    d.arc([54+lx, 38+y, 74+lx, 54+y], 20, 160, fill=hx(C['char']), width=3)
    # roots feet
    for x in (40, 56, 72, 88):
        line(d, [(x+lx, 108), (x-8+lx, 118)], C['scorch'], 6)

BOSSES = [
    ("haris_aljisr", "حارس الجسر", haris),
    ("nassaj_alzill", "نسّاج الظلّ", nassaj),
    ("alghawwas", "الغوّاص", ghawwas),
    ("almarid", "المارِد", marid),
    ("albanna", "البنّاء", banna),
    ("katib_alahd", "كاتب العهد", katib),
    ("almalik_alsabi", "الملك السابع", malik),
    ("almutakabbir", "الملك المتكبّر (برج)", mutakabbir),
    ("qabid_alramad", "قابض الرماد (برج)", qabid),
    ("qalb_aljidhr", "قلب الجذر", qalb),
]
FRAMES = ["idle", "attack", "hurt", "telegraph", "death"]

def render(fn, pose):
    lx, wr, bob = POSES[pose]
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    if pose == "telegraph":
        glow(im, 64, 108, 46, C['red'], 70); d = ImageDraw.Draw(im)
        d.ellipse([14, 96, 114, 122], outline=hx(C['red']), width=4)
        d.ellipse([26, 101, 102, 117], outline=hx(C['ember_y']), width=2)
    fn(d, im, pose, lx, wr, bob)
    d = ImageDraw.Draw(im)
    if pose == "attack":  # slash arc
        d.arc([52, 6, 128, 92], 300, 55, fill=hx(C['bone'], 220), width=6)
        d.arc([58, 12, 124, 86], 300, 55, fill=hx(C['ember_y'], 200), width=3)
    if pose == "hurt":
        red_im = Image.new("RGBA", im.size, hx(C['red'], 255))
        red_im.putalpha(im.split()[3])
        im = Image.blend(im, red_im, 0.38); d = ImageDraw.Draw(im)
        for x, yy in ((40, 40), (88, 60), (60, 90)):
            line(d, [(x-6, yy-6), (x+6, yy+6)], C['bone'], 3)
    if pose == "death":
        im = ImageEnhance.Color(im).enhance(0.35)
        im = ImageEnhance.Brightness(im).enhance(0.75)
        im = im.rotate(-10, resample=Image.BILINEAR, center=(64, 100))
        d = ImageDraw.Draw(im)
        for x, yy, r in ((30, 70, 3), (96, 60, 4), (50, 40, 2), (82, 96, 3), (64, 26, 2)):
            ell(d, [x-r, yy-r, x+r, yy+r], C['ash_l'])
    return im

def main():
    os.makedirs(OUT, exist_ok=True)
    sheet_w, sheet_h = 5*140+20, len(BOSSES)*150+50
    sheet = Image.new("RGBA", (sheet_w, sheet_h), hx(C['char']))
    sd = ImageDraw.Draw(sheet)
    sd.text((16, 12), "Beyond the Veil - Boss Art v02 (128x128)  idle | attack | hurt | telegraph | death",
            fill=hx(C['bone']))
    for row, (slug, name, fn) in enumerate(BOSSES):
        for col, pose in enumerate(FRAMES):
            im = render(fn, pose)
            im.save(os.path.join(OUT, f"btv_boss_{slug}_{pose}_v02.png"))
            # checker cell
            x0, y0 = 10+col*140, 40+row*150
            for yy in range(0, 128, 16):
                for xx in range(0, 128, 16):
                    if (xx//16+yy//16) % 2 == 0:
                        sd.rectangle([x0+xx, y0+yy, x0+xx+15, y0+yy+15], fill=hx(C['char2']))
            sheet.alpha_composite(im, (x0, y0))
            sd = ImageDraw.Draw(sheet)
        sd.text((14, 40+row*150+130), slug, fill=hx(C['ember_y']))
    sheet.convert("RGB").save(os.path.join(OUT, "btv_preview_boss_v02_contact_sheet.png"))
    print(f"wrote {len(BOSSES)*len(FRAMES)} sprites + contact sheet to {OUT}")

if __name__ == "__main__":
    main()

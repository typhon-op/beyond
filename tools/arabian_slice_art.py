#!/usr/bin/env python3
"""Arabian jinn-world art for the starting slice.

Overwrites existing sprites in game/assets/sprites at their current sizes, so no
scene or code path changes. Run from anywhere, then scripts/pack-assets.sh.
"""
import glob
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SPR = Path(__file__).resolve().parents[1] / "game" / "assets" / "sprites"
S = 4  # supersample

INK = (26, 18, 34, 255)
SAND, SAND_D, SAND_L = (196, 154, 104), (148, 108, 76), (228, 192, 138)
TEAL, TEAL_D, TEAL_L = (40, 142, 146), (24, 90, 104), (96, 200, 190)
CRIMSON, GOLD = (156, 48, 60), (240, 188, 82)
GLOW = (255, 196, 98)


class C:
    """Canvas in target-pixel coordinates, drawn supersampled."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w * S, h * S))
        self.d = ImageDraw.Draw(self.im)

    def _p(self, pts):
        return [(x * S, y * S) for x, y in pts]

    def poly(self, pts, fill, line=INK, width=1.6):
        self.d.polygon(self._p(pts), fill=fill)
        if line:
            self.d.line(self._p(pts + pts[:2]), fill=line, width=int(width * S), joint="curve")

    def rect(self, x0, y0, x1, y1, fill, line=INK, width=1.6):
        self.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], fill, line, width)

    def oval(self, cx, cy, rx, ry, fill, line=INK, width=1.6):
        self.d.ellipse([(cx - rx) * S, (cy - ry) * S, (cx + rx) * S, (cy + ry) * S],
                       fill=fill, outline=line, width=int(width * S) if line else 0)

    def stroke(self, pts, fill, width):
        self.d.line(self._p(pts), fill=fill, width=max(1, int(width * S)), joint="curve")

    def glow(self, cx, cy, r, color, alpha=150):
        g = Image.new("RGBA", self.im.size)
        ImageDraw.Draw(g).ellipse([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S],
                                  fill=color + (alpha,))
        self.im.alpha_composite(g.filter(ImageFilter.GaussianBlur(r * S * 0.45)))
        self.d = ImageDraw.Draw(self.im)

    def out(self):
        return self.im.resize((self.w, self.h), Image.LANCZOS)


def arch(cx, top, half, bottom, n=12):
    """Pointed Arabian arch outline."""
    spring = top + half * 1.15
    left = [(cx - half * math.cos(t * math.pi / 2), spring - (spring - top) * math.sin(t * math.pi / 2) ** 1.25)
            for t in (i / n for i in range(n + 1))]
    right = [(2 * cx - x, y) for x, y in reversed(left[:-1])]
    return [(cx - half, bottom)] + left + right + [(cx + half, bottom)]


def dome(c, cx, base, rx, h, col, hi):
    pts = []
    for i in range(33):
        u = i / 32 * 2 - 1
        bulge = math.sqrt(max(0, 1 - u * u)) * h * 0.82
        tip = max(0, 1 - abs(u) * 3.2) ** 2 * h * 0.18
        pts.append((cx + u * rx * (1 + 0.08 * (1 - u * u)), base - bulge - tip))
    c.poly(pts, col)
    for k in (-0.55, -0.15):
        c.stroke([(cx + k * rx, base - 3), (cx + k * rx * 0.8, base - h * 0.55), (cx + k * rx * 0.2, base - h * 0.86)], hi, 2)
    c.stroke([(cx, base - h), (cx, base - h - 14)], GOLD, 2)
    c.oval(cx, base - h - 8, 3, 3, GOLD, None)
    c.oval(cx, base - h - 16, 2, 2, GOLD, None)


def lamp(c, x, y, s=1.0):
    c.glow(x, y + 6 * s, 17 * s, GLOW, 130)
    c.stroke([(x, y - 9 * s), (x, y - 3 * s)], INK, 1.2)
    c.poly([(x - 5 * s, y), (x, y - 5 * s), (x + 5 * s, y)], GOLD, INK, 1)
    c.poly([(x - 5 * s, y), (x + 5 * s, y), (x + 7 * s, y + 7 * s), (x, y + 14 * s), (x - 7 * s, y + 7 * s)], GLOW, INK, 1.2)
    c.stroke([(x, y), (x, y + 13 * s)], (150, 90, 40), 1)


def zellij(c, x0, x1, y, r, a, b):
    x = x0 + r
    while x <= x1 - r + 0.1:
        c.poly([(x, y - r), (x + r, y), (x, y + r), (x - r, y)], a, None)
        c.oval(x, y, r * 0.35, r * 0.35, b, None)
        x += r * 2


def house(variant):
    c = C(256, 256)
    wall, shade = (SAND, SAND_D) if variant == "a" else ((180, 130, 112), (128, 86, 88))
    cap, cap_hi = (TEAL, TEAL_L) if variant == "a" else ((126, 62, 110), (190, 118, 164))
    dome(c, 128 if variant == "a" else 100, 98, 56, 62, cap, cap_hi)
    # main block with stepped merlons
    c.rect(30, 96, 226, 244, wall)
    c.rect(30, 214, 226, 244, shade)
    for x in range(32, 222, 22):
        c.poly([(x, 96), (x, 86), (x + 5, 86), (x + 5, 80), (x + 12, 80), (x + 12, 86), (x + 17, 86), (x + 17, 96)], wall, INK, 1.2)
    c.rect(30, 104, 226, 118, TEAL_D, INK, 1.2)
    zellij(c, 32, 224, 111, 6, TEAL_L, GOLD)
    if variant == "b":  # side tower
        c.rect(182, 52, 232, 244, shade)
        dome(c, 207, 52, 27, 32, cap, cap_hi)
        c.poly(arch(207, 74, 10, 114), (60, 36, 54, 255), GOLD, 2)
        c.glow(207, 98, 12, GLOW, 160)
    # door
    cx = 128 if variant == "a" else 108
    c.poly(arch(cx, 134, 36, 244), shade)
    c.poly(arch(cx, 144, 27, 244), (58, 34, 40, 255), GOLD, 2.4)
    c.stroke([(cx, 164), (cx, 244)], (108, 70, 52), 2)
    for y in (188, 214, 234):
        for dx in (-16, -7, 7, 16):
            c.oval(cx + dx, y, 1.6, 1.6, GOLD, None)
    # mashrabiya windows
    for wx in ([60, 196] if variant == "a" else [52, 160]):
        c.glow(wx, 164, 24, GLOW, 110)
        c.poly(arch(wx, 134, 17, 190), (255, 190, 92, 255), INK, 2)
        for k in range(-3, 4):
            c.stroke([(wx + k * 6 - 8, 188), (wx + k * 6 + 8, 156)], (96, 54, 44), 1.2)
            c.stroke([(wx + k * 6 + 8, 188), (wx + k * 6 - 8, 156)], (96, 54, 44), 1.2)
        c.stroke(arch(wx, 134, 17, 190), INK, 2.4)
        c.rect(wx - 21, 190, wx + 21, 197, shade, INK, 1.2)
    lamp(c, cx - 45, 142)
    lamp(c, cx + 45, 142)
    return c.out()


def stall():
    c = C(256, 192)
    for x in (34, 222):
        c.rect(x - 5, 58, x + 5, 182, (104, 66, 48))
    c.rect(28, 126, 228, 180, (122, 78, 54))
    # hanging rug
    c.rect(74, 130, 182, 178, CRIMSON, GOLD, 2)
    c.poly([(128, 136), (164, 154), (128, 172), (92, 154)], TEAL_D, GOLD, 1.4)
    c.poly([(128, 144), (146, 154), (128, 164), (110, 154)], GOLD, None)
    # goods: spice cones, copper jars
    for i, col in enumerate([(214, 92, 40), (228, 176, 48), (126, 150, 62), (172, 46, 60)]):
        x = 52 + i * 28
        c.oval(x, 124, 13, 5, (150, 96, 60))
        c.poly([(x - 11, 123), (x, 102), (x + 11, 123)], col, INK, 1.2)
    for x, h in ((174, 34), (200, 24)):
        c.oval(x, 126 - h * 0.35, 10, h * 0.35, (196, 112, 62))
        c.rect(x - 4, 126 - h, x + 4, 126 - h * 0.6, (196, 112, 62), INK, 1.2)
        c.oval(x, 126 - h, 6, 2.5, GOLD, INK, 1)
    # tented awning
    top = [(18, 66), (70, 26), (128, 10), (186, 26), (238, 66)]
    c.poly(top + [(238, 70), (18, 70)], CRIMSON)
    for i in range(1, 10, 2):
        x = 18 + i * 22
        c.poly([(128, 12), (x, 70), (x + 22, 70)], (222, 176, 110), None)
    c.stroke(top, INK, 2)
    for i in range(10):
        x = 18 + i * 22
        col = CRIMSON if i % 2 == 0 else (222, 176, 110)
        c.poly([(x, 70), (x + 22, 70), (x + 11, 88)], col, INK, 1.2)
    lamp(c, 34, 92, 0.9)
    lamp(c, 222, 92, 0.9)
    return c.out()


def lantern_post():
    c = C(64, 128)
    c.glow(36, 46, 26, GLOW, 150)
    c.rect(14, 24, 20, 122, (88, 62, 52))
    c.stroke([(17, 26), (26, 14), (38, 18), (38, 28)], GOLD, 2.4)
    lamp(c, 38, 36, 1.7)
    c.oval(17, 122, 11, 4, (88, 62, 52))
    return c.out()


def well():
    """Tiled courtyard fountain."""
    c = C(128, 128)
    c.oval(64, 100, 54, 22, SAND_D)
    c.oval(64, 90, 54, 22, SAND_L)
    c.oval(64, 90, 43, 16, TEAL_D)
    c.glow(64, 88, 30, TEAL_L, 170)
    zellij(c, 18, 110, 106, 5, TEAL_L, GOLD)
    c.rect(58, 52, 70, 90, SAND)
    c.oval(64, 52, 22, 8, SAND_L)
    c.oval(64, 49, 16, 4.5, TEAL_L, None)
    c.stroke([(64, 48), (64, 24)], (206, 246, 240), 3)
    for s in (-1, 1):
        c.stroke([(64, 26), (64 + s * 12, 24), (64 + s * 20, 46)], (156, 226, 224), 2)
        c.stroke([(64 + s * 20, 54), (64 + s * 30, 86)], (156, 226, 224), 1.6)
    return c.out()


def paving(size=512):
    """Seamless eight-point-star courtyard paving."""
    c = C(size, size)
    base = (74, 58, 86)
    c.d.rectangle([0, 0, size * S, size * S], fill=base + (255,))
    step = 128
    rng = random.Random(7)
    for gy in range(-1, size // step + 2):
        for gx in range(-1, size // step + 2):
            cx, cy = gx * step, gy * step
            for rot in (0, math.pi / 4):
                pts = [(cx + 46 * math.cos(rot + i * math.pi / 2), cy + 46 * math.sin(rot + i * math.pi / 2)) for i in range(4)]
                c.poly(pts, (92, 70, 98), (132, 104, 104), 1.5)
            c.oval(cx, cy, 17, 17, (48, 92, 108), (150, 120, 104), 2)
            c.oval(cx, cy, 5, 5, (168, 128, 92), None)
            mx, my = cx + step / 2, cy + step / 2
            c.poly([(mx, my - 27), (mx + 27, my), (mx, my + 27), (mx - 27, my)], (66, 70, 98), (122, 96, 108), 1.5)
    for _ in range(1400):
        x, y = rng.uniform(4, size - 4), rng.uniform(4, size - 4)
        c.oval(x, y, rng.uniform(0.6, 1.8), rng.uniform(0.6, 1.4), rng.choice([(58, 44, 68), (108, 86, 108)]), None)
    return c.out()


def night_sand(name):
    """Cool violet-blue sand with soft wind ripples; edges stay flat so it tiles."""
    rng = random.Random(name)
    c = C(128, 128)
    c.d.rectangle([0, 0, 128 * S, 128 * S], fill=(68, 56, 82, 255))
    for _ in range(9):
        x, y, w = rng.uniform(10, 80), rng.uniform(12, 116), rng.uniform(18, 40)
        pts = [(x + w * i / 8, y - math.sin(i / 8 * math.pi) * 4) for i in range(9)]
        c.stroke(pts, (92, 76, 100), 1.6)
        c.stroke([(px, py + 2.5) for px, py in pts], (54, 44, 70), 1.4)
    for _ in range(70):
        x, y = rng.uniform(3, 125), rng.uniform(3, 125)
        c.oval(x, y, 0.8, 0.8, rng.choice([(122, 100, 118), (50, 40, 64)]), None)
    return c.out()


# ---------------------------------------------------------------- creatures
# Drawn on a 128 grid; pose = (dx, dy, arm_raise, squash, alpha)
POSES = {"idle": (0, 0, 0.0, 1.0, 1.0), "move_1": (-2, -4, 0.2, 1.0, 1.0), "move_2": (2, 0, -0.1, 0.96, 1.0),
         "telegraph": (0, -2, 1.0, 1.06, 1.0), "attack": (0, 4, -0.3, 0.92, 1.0), "hurt": (6, 0, 0.5, 0.94, 1.0),
         "death_1": (0, 8, -0.3, 0.75, 1.0), "death_2": (0, 14, -0.4, 0.5, 0.75), "death_3": (0, 20, -0.4, 0.28, 0.45),
         "death": (0, 18, -0.4, 0.35, 0.6)}


def ghoul(pose):
    """Gaunt desert ghoul: long arms, ragged shroud, ember eyes."""
    _, _, raise_, _, _ = POSES[pose]
    skin, skin_d, rag = (132, 168, 140), (84, 116, 108), (92, 62, 112)
    c = C(128, 128)
    for s in (-1, 1):
        hand = (64 + s * (46 + 6 * raise_), 96 - 62 * raise_)
        elbow = (64 + s * 40, 70 - 24 * raise_)
        c.stroke([(64 + s * 16, 56), elbow, hand], INK, 11)
        c.stroke([(64 + s * 16, 56), elbow, hand], skin, 7)
        for k in (-1, 0, 1):
            c.stroke([hand, (hand[0] + s * 4 + k * 5, hand[1] + 13)], (236, 224, 190), 2.2)
    c.poly([(44, 52), (84, 52), (96, 108), (84, 96), (76, 118), (66, 100), (56, 116), (48, 98), (32, 110)], rag, INK, 2.4)
    c.stroke([(52, 62), (48, 96)], (130, 92, 148), 3)
    c.poly([(46, 44), (52, 22), (64, 16), (76, 22), (82, 44), (72, 60), (56, 60)], skin, INK, 2.4)
    for s in (-1, 1):
        c.poly([(64 + s * 15, 32), (64 + s * 32, 18), (64 + s * 18, 44)], skin_d, INK, 1.8)
        c.glow(64 + s * 8, 36, 9, (255, 150, 50), 200)
        c.oval(64 + s * 8, 36, 4.5, 3.5, (255, 224, 110), INK, 1.2)
    c.poly([(54, 48), (74, 48), (70, 57), (58, 57)], (46, 18, 34), INK, 1.4)
    for x in (57, 63, 69):
        c.poly([(x, 48), (x + 3, 48), (x + 1.5, 53)], (240, 232, 204), None)
    return c.out()


def nasnas(pose):
    """The nasnas of Arabic folklore: half a being, one arm and one leg, in copper."""
    _, _, raise_, _, _ = POSES[pose]
    skin, copper, copper_l = (170, 112, 108), (190, 108, 56), (240, 170, 96)
    c = C(128, 128)
    hop = 6 if pose.startswith("move_1") else 0
    c.stroke([(60, 82), (50, 100 - hop), (60, 116 - hop)], INK, 17)
    c.stroke([(60, 82), (50, 100 - hop), (60, 116 - hop)], skin, 12)
    c.oval(66, 117 - hop, 14, 6, copper)
    hand = (98 + 4 * raise_, 88 - 60 * raise_)
    c.stroke([(74, 56), (94, 70 - 22 * raise_), hand], INK, 16)
    c.stroke([(74, 56), (94, 70 - 22 * raise_), hand], skin, 11)
    c.oval(hand[0], hand[1], 10, 10, copper)
    c.poly([(hand[0] - 4, hand[1] - 8), (hand[0] + 16, hand[1] - 26), (hand[0] + 8, hand[1] - 2)], (218, 222, 232), INK, 1.8)
    # half torso, flat and glowing along the missing side
    c.poly([(58, 38), (80, 46), (84, 66), (74, 88), (58, 90)], copper, INK, 2.6)
    c.stroke([(64, 52), (78, 58)], copper_l, 3)
    c.stroke([(64, 66), (78, 72)], copper_l, 3)
    c.glow(57, 64, 16, (90, 232, 220), 150)
    c.stroke([(58, 18), (55, 38), (61, 52), (54, 68), (58, 90)], (150, 255, 240), 3.4)
    c.poly([(58, 12), (74, 16), (82, 30), (76, 44), (58, 46)], skin, INK, 2.4)
    c.poly([(58, 10), (76, 13), (86, 28), (58, 24)], copper, INK, 2)
    c.poly([(68, 12), (84, 0), (78, 18)], (236, 224, 190), INK, 1.6)
    c.glow(68, 30, 9, (90, 232, 220), 210)
    c.oval(68, 30, 4.5, 3.5, (210, 255, 244), INK, 1.2)
    c.stroke([(62, 40), (74, 38)], INK, 2)
    return c.out()


def flame(c, cx, base, w, h, col, lean=0.0, line=INK):
    pts = [(cx - w, base - h * 0.25), (cx - w * 0.85, base - h * 0.58), (cx - w * 0.3 + lean, base - h * 0.62),
           (cx + lean * 1.6, base - h), (cx + w * 0.35, base - h * 0.66), (cx + w * 0.9, base - h * 0.72),
           (cx + w, base - h * 0.25), (cx + w * 0.55, base), (cx - w * 0.55, base)]
    c.poly(pts, col, line, 2.2)


def ifrit(pose):
    """Small ifrit: a horned knot of smokeless fire."""
    _, _, raise_, _, _ = POSES[pose]
    lean = {"move_1": -8, "move_2": 8}.get(pose, 0)
    c = C(128, 128)
    c.glow(64, 82, 46, (255, 110, 30), 130)
    flame(c, 64, 116, 34, 88 + 8 * raise_, (214, 62, 34), lean)
    flame(c, 64, 114, 24, 62, (246, 134, 40), lean * 0.6, None)
    flame(c, 64, 110, 14, 38, (255, 214, 92), lean * 0.3, None)
    for s in (-1, 1):
        c.poly([(64 + s * 14, 60), (64 + s * 34, 48), (64 + s * 36, 30), (64 + s * 24, 46), (64 + s * 8, 52)], (58, 30, 44), INK, 1.8)
        hand = (64 + s * 42, 92 - 44 * raise_)
        c.stroke([(64 + s * 24, 86), hand], INK, 10)
        c.stroke([(64 + s * 24, 86), hand], (214, 62, 34), 6)
        c.oval(hand[0], hand[1], 6, 6, (255, 190, 70), INK, 1.4)
        c.poly([(64 + s * 4, 76), (64 + s * 20, 68), (64 + s * 16, 80)], (255, 250, 220), INK, 1.6)
    c.poly([(52, 90), (60, 95), (64, 91), (68, 95), (76, 90), (70, 102), (58, 102)], (70, 16, 24), INK, 1.4)
    return c.out()


def silah(pose):
    """Si'lah: the shape-shifting jinniyah, rising out of her own smoke."""
    _, _, raise_, _, _ = POSES[pose]
    sway = {"move_1": -7, "move_2": 7}.get(pose, 0)
    c = C(128, 128)
    c.glow(64, 66, 44, (150, 92, 210), 120)
    c.poly([(48, 62), (80, 62), (74, 84), (90 + sway, 100), (66 + sway, 108), (80 - sway, 124), (50 - sway, 112),
            (40 + sway, 96), (56, 82)], (112, 82, 160), INK, 2.2)
    c.stroke([(64, 84), (74 + sway, 98), (62, 110), (70 - sway, 120)], (176, 146, 222), 3)
    for s in (-1, 1):
        hand = (64 + s * (34 + 8 * raise_), 82 - 58 * raise_)
        c.stroke([(64 + s * 14, 54), (64 + s * 32, 62 - 18 * raise_), hand], INK, 9)
        c.stroke([(64 + s * 14, 54), (64 + s * 32, 62 - 18 * raise_), hand], (176, 138, 190), 5)
        c.oval(hand[0], hand[1], 4.5, 4.5, (120, 240, 224), INK, 1.2)
    c.poly([(40, 66), (38, 34), (50, 14), (68, 10), (86, 22), (92, 46), (88, 70), (78, 48), (50, 46)], (38, 28, 66), INK, 2.2)
    c.poly([(48, 52), (64, 46), (80, 52), (72, 66), (56, 66)], (112, 82, 160), INK, 2)
    c.oval(64, 33, 14, 17, (190, 150, 190))
    c.poly([(49, 40), (79, 40), (74, 56), (64, 61), (54, 56)], (52, 140, 150), INK, 1.6)
    zellij(c, 50, 78, 41, 3, GOLD, TEAL_D)
    c.oval(64, 20, 3, 3, GOLD, INK, 1)
    for s in (-1, 1):
        c.glow(64 + s * 6, 33, 7, (110, 255, 230), 190)
        c.poly([(64 + s * 2, 34), (64 + s * 7, 30), (64 + s * 12, 31), (64 + s * 7, 36)], (214, 255, 244), INK, 1)
    return c.out()


def marid(pose):
    """Marid: a heavy sea-blue brute in gold bands."""
    _, _, raise_, _, _ = POSES[pose]
    skin, skin_d = (58, 118, 166), (40, 82, 128)
    c = C(128, 128)
    c.glow(64, 100, 44, (80, 170, 230), 100)
    c.poly([(40, 80), (88, 80), (78, 100), (92, 114), (66, 108), (58, 124), (50, 108), (32, 116), (48, 98)], skin_d)
    for s in (-1, 1):
        fist = (64 + s * (48 + 2 * raise_), 92 - 62 * raise_)
        c.stroke([(64 + s * 28, 46), (64 + s * 50, 60 - 22 * raise_), fist], INK, 19)
        c.stroke([(64 + s * 28, 46), (64 + s * 50, 60 - 22 * raise_), fist], skin, 14)
        c.oval(fist[0], fist[1], 12, 12, skin)
        c.stroke([(fist[0] - 10, fist[1] - 7), (fist[0] + 10, fist[1] - 7)], GOLD, 4)
    c.poly([(30, 40), (52, 30), (76, 30), (98, 40), (86, 82), (42, 82)], skin, INK, 2.6)
    c.stroke([(64, 46), (64, 76)], skin_d, 2.4)
    c.stroke([(44, 52), (64, 60), (84, 52)], skin_d, 2.4)
    c.rect(42, 74, 86, 86, CRIMSON, INK, 1.8)
    zellij(c, 44, 84, 80, 4, GOLD, TEAL_L)
    c.oval(64, 26, 17, 18, skin)
    for s in (-1, 1):
        c.poly([(64 + s * 9, 12), (64 + s * 28, 10), (64 + s * 30, -2 + 6), (64 + s * 18, 20)], (236, 224, 190), INK, 1.6)
        c.glow(64 + s * 7, 24, 7, (255, 190, 80), 200)
        c.oval(64 + s * 7, 24, 3.5, 2.5, (255, 236, 150), INK, 1)
    c.poly([(50, 32), (64, 36), (78, 32), (72, 50), (64, 62), (56, 50)], (30, 30, 56), INK, 1.8)
    return c.out()


def posed(draw, pose, size):
    dx, dy, _, squash, alpha = POSES[pose]
    im = draw(pose)
    h = max(1, int(128 * squash))
    im = im.resize((128, h), Image.LANCZOS)
    out = Image.new("RGBA", (128, 128))
    out.paste(im, (dx, 128 - h + min(dy, 8) if pose.startswith("death") else 128 - h + dy), im)
    if alpha < 1:
        out.putalpha(out.getchannel("A").point(lambda a: int(a * alpha)))
    return out.resize((size, size), Image.LANCZOS)


def save_over(name, art):
    """Write art over every existing version of a sprite, at that file's size."""
    n = 0
    for f in glob.glob(str(SPR / f"{name}_v*.png")):
        size = Image.open(f).size
        (art if art.size == size else art.resize(size, Image.LANCZOS)).save(f)
        n += 1
    return n


def main():
    total = 0
    total += save_over("btv_prop_hub_house_a", house("a"))
    total += save_over("btv_prop_hub_house_b", house("b"))
    total += save_over("btv_prop_merchant_stall", stall())
    total += save_over("btv_prop_lantern_post", lantern_post())
    total += save_over("btv_prop_well", well())
    total += save_over("btv_tile_hub_wash", paving())
    for f in sorted(glob.glob(str(SPR / "btv_tile_ash_ground*.png"))):
        night_sand(Path(f).stem).resize(Image.open(f).size, Image.LANCZOS).save(f)
        total += 1
    for mon, draw in (("ayn_alzill", ghoul), ("saratan_alnuhas", nasnas),
                      ("jamra_zahifa", ifrit), ("raqis_aldukhan", silah), ("nafikh_aljamr", marid)):
        for pose in POSES:
            for f in glob.glob(str(SPR / f"btv_mon_{mon}_{pose}_v*.png")):
                posed(draw, pose, Image.open(f).size[0]).save(f)
                total += 1
    print("wrote", total, "sprites")


if __name__ == "__main__":
    main()

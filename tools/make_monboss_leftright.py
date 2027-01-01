#!/usr/bin/env python3
"""Beyond the Veil — monster+boss left/right directional sprites (Omar lead).

For every btv_mon_* (30) and btv_boss_* (18 incl. wardens) with
_idle/_move_1/_move_2 _v04 sprites, create
  <entity>_<state>_right_v04.png  facing right: painted variation of current
  <entity>_<state>_left_v04.png   facing left: geometry mirrored, then a
                                  subtle cool glaze / leading-edge rim /
                                  seeded scumble so it is not a plain flip
Originals and _up/_down files are never modified. Canvas size and anchor
(canvas centre) are preserved; right alpha == original alpha verbatim,
left alpha == horizontally mirrored original alpha verbatim.

Method (deterministic, PIL + stdlib only, seeded per filename):
  right: warm directional glaze (lit toward the facing/right side),
         seeded brush scumble in the sprite's own palette, warm ember rim
         on the top/right (leading) edge, ink contour elsewhere, ash grain.
  left:  mirror, then cool teal-copper glaze toward the facing/left side,
         differently-seeded scumble, cool rim on top/left leading edge,
         ink contour elsewhere, ash grain.
Honest limit: code-painted derivation (hand-painted-looking v04 material),
not newly drawn side-profile anatomy; front-facing entities stay front-ish
in both, only mirrored/glazed. Silhouette/pose/legs keep the source.
"""
import colorsys
import hashlib
import math
import os
import random
import re
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
SHOTS = os.path.join(ROOT, "shots-updown")
STATES = ("idle", "move_1", "move_2")
PAT = re.compile(r"^(btv_(?:mon|boss)_.+?)_(idle|move_1|move_2)_v04\.png$")


def seed_for(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:12], 16)


def clamp(v):
    return max(0, min(255, int(round(v))))


def palette(im, count=14):
    px = im.load()
    cols = []
    step = 2 if im.width > 128 else 1
    for y in range(0, im.height, step):
        for x in range(0, im.width, step):
            r, g, b, a = px[x, y]
            if a > 160:
                cols.append((0.299 * r + 0.587 * g + 0.114 * b, (r, g, b)))
    cols.sort()
    if not cols:
        return [(90, 80, 70)]
    return [cols[min(len(cols) - 1, int((0.15 + 0.55 * i / max(1, count - 1))
                                         * len(cols)))][1]
            for i in range(count)]


def interior_points(a, rng, want):
    px = a.load()
    w, h = a.size
    bb = a.getbbox()
    pts, tries = [], 0
    while len(pts) < want and tries < want * 40:
        tries += 1
        x = rng.randint(bb[0], bb[2] - 1)
        y = rng.randint(bb[1], bb[3] - 1)
        if px[x, y] < 200 or x < 3 or y < 3 or x >= w - 3 or y >= h - 3:
            continue
        if min(px[x - 3, y], px[x + 3, y], px[x, y - 3], px[x, y + 3]) < 160:
            continue
        pts.append((x, y))
    return pts


def brush_scumble(base, a, rng, pal, n):
    """Seeded directional strokes following the body's major axis."""
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    bb = a.getbbox()
    wide = (bb[2] - bb[0]) >= (bb[3] - bb[1]) * 0.95
    scale = base.width / 128.0
    for (x, y) in interior_points(a, rng, n):
        ang = (0.0 if wide else math.pi / 2) \
            + 0.35 * math.sin((x + y) / (22.0 * scale)) \
            + rng.uniform(-0.28, 0.28)
        ln = rng.uniform(6, 15) * scale
        dx, dy = math.cos(ang) * ln / 2, math.sin(ang) * ln / 2
        col = pal[rng.randrange(len(pal))]
        dr.line([(x - dx, y - dy), (x + dx, y + dy)],
                fill=col + (rng.randint(22, 52),),
                width=max(1, int(round(rng.randint(2, 4) * scale))))
    overlay.putalpha(Image.composite(overlay.split()[3],
                                     Image.new("L", base.size, 0), a))
    return Image.alpha_composite(base, overlay)


def rim_and_ink(im, a, side, rim_col, strength):
    """Rim light on top + leading (facing) edge; ink contour elsewhere."""
    px, ap = im.load(), a.load()
    w, h = im.size
    out = im.copy()
    op = out.load()
    for y in range(h):
        for x in range(w):
            if ap[x, y] < 40:
                continue
            lead = (x == w - 1 or ap[x + 1, y] < 40) if side == "right" \
                else (x == 0 or ap[x - 1, y] < 40)
            top = (y == 0 or ap[x, y - 1] < 40)
            other = (x == 0 or ap[x - 1, y] < 40) or \
                    (x == w - 1 or ap[x + 1, y] < 40) or \
                    (y == h - 1 or ap[x, y + 1] < 40)
            r, g, b, al = px[x, y]
            if lead or top:
                s = strength if lead else strength * 0.7
                op[x, y] = (clamp(r + (rim_col[0] - r) * s),
                            clamp(g + (rim_col[1] - g) * s),
                            clamp(b + (rim_col[2] - b) * s), al)
            elif other:
                op[x, y] = (clamp(r * 0.58), clamp(g * 0.55),
                            clamp(b * 0.58), al)
    return out


def grain(im, a, rng, amp=6):
    px, ap = im.load(), a.load()
    out = im.copy()
    op = out.load()
    for y in range(im.height):
        for x in range(im.width):
            if ap[x, y] == 0:
                continue
            n = rng.randint(-amp, amp)
            r, g, b, al = px[x, y]
            op[x, y] = (clamp(r + n), clamp(g + n), clamp(b + n), al)
    return out


def glaze(src, side):
    """Directional glaze: right=warm lit facing side; left=cool facing side."""
    a = src.split()[3]
    bb = a.getbbox()
    px = src.load()
    base = Image.new("RGBA", src.size)
    bp = base.load()
    for y in range(src.height):
        ty = (y - bb[1]) / max(1, bb[3] - bb[1])       # 0 top .. 1 base
        for x in range(src.width):
            r, g, b, al = px[x, y]
            if al == 0:
                bp[x, y] = (0, 0, 0, 0)
                continue
            tx = (x - bb[0]) / max(1, bb[2] - bb[0])   # 0 left .. 1 right
            face = tx if side == "right" else 1.0 - tx  # 1 at facing edge
            h_, s_, v_ = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if side == "right":
                s_ = min(1.0, s_ * 1.06)
                v_ = min(1.0, v_ * (0.99 + 0.07 * face - 0.08 * ty))
                rr, gg, bv = colorsys.hsv_to_rgb(h_, s_, v_)
                bp[x, y] = (clamp(rr * 255 + 5 * face), clamp(gg * 255 + 1),
                            clamp(bv * 255 - 3 * face), al)
            else:
                s_ = min(1.0, s_ * 1.02)
                v_ = min(1.0, v_ * (0.98 + 0.05 * face - 0.08 * ty))
                rr, gg, bv = colorsys.hsv_to_rgb(h_, s_, v_)
                bp[x, y] = (clamp(rr * 255 - 3 * face), clamp(gg * 255 + 2 * face),
                            clamp(bv * 255 + 5 * face), al)
    return base


def make_side(src, name, side):
    if side == "left":
        src = src.transpose(Image.FLIP_LEFT_RIGHT)  # geometry mirrored
    rng = random.Random(seed_for(name + ":" + side))
    a = src.split()[3]
    base = glaze(src, side)
    pal = palette(src)
    n = int(380 * (src.width / 128.0) ** 2)
    base = brush_scumble(base, a, rng, pal, n=n)
    rim = (255, 176, 96) if side == "right" else (110, 220, 205)
    base = rim_and_ink(base, a, side, rim,
                       strength=0.36 if side == "right" else 0.30)
    base = grain(base, a, rng, amp=6)
    base.putalpha(a)
    return base


def inventory():
    ents = {}
    for f in sorted(os.listdir(SPRITES)):
        m = PAT.match(f)
        if m:
            ents.setdefault(m.group(1), set()).add(m.group(2))
    return ents


def _cell(sheet, path, x, y, cell):
    im = Image.open(path).convert("RGBA")
    if im.width != cell:
        im = im.resize((cell, cell), Image.LANCZOS)
    sheet.paste(im, (x, y), im)


def contact_sheets(ents):
    os.makedirs(SHOTS, exist_ok=True)
    mons = sorted(e for e in ents if e.startswith("btv_mon_"))
    bosses = sorted(e for e in ents if e.startswith("btv_boss_"))
    made = []
    # idle ORIG / RIGHT / LEFT triples (cell 128; bosses shown at 128)
    for label, names, per in (("monsters", mons, 10), ("bosses", bosses, 9)):
        for part in range(math.ceil(len(names) / per)):
            sub = names[part * per:(part + 1) * per]
            sheet = Image.new("RGB", (3 * 130 + 170, len(sub) * 132 + 16),
                              (28, 24, 32))
            dr = ImageDraw.Draw(sheet)
            for col, lab in enumerate(("ORIG", "RIGHT", "LEFT")):
                dr.text((170 + col * 130 + 4, 2), lab, fill=(160, 220, 255))
            for row, sp in enumerate(sub):
                y = 16 + row * 132
                dr.text((4, y + 58), sp.replace("btv_mon_", "")
                        .replace("btv_boss_", ""), fill=(255, 220, 160))
                for col, suffix in enumerate(("_idle_v04", "_idle_right_v04",
                                              "_idle_left_v04")):
                    _cell(sheet, os.path.join(SPRITES, sp + suffix + ".png"),
                          170 + col * 130 + 1, y + 1, 128)
            path = os.path.join(SHOTS, f"leftright-{label}-{part + 1}.jpg")
            sheet.save(path, quality=88)
            made.append(path)
    # move-frame grids: all entities, right then left (face/pose check)
    for state in ("move_1", "move_2"):
        for side in ("right", "left"):
            names = mons + bosses
            cols = 8
            rows = math.ceil(len(names) / cols)
            sheet = Image.new("RGB", (cols * 130, rows * 132), (28, 24, 32))
            dr = ImageDraw.Draw(sheet)
            for i, sp in enumerate(names):
                x, y = (i % cols) * 130, (i // cols) * 132
                _cell(sheet, os.path.join(
                    SPRITES, f"{sp}_{state}_{side}_v04.png"), x + 1, y + 1, 128)
                dr.text((x + 3, y + 118),
                        sp.replace("btv_mon_", "").replace("btv_boss_", "B:")[:18],
                        fill=(255, 220, 160))
            path = os.path.join(SHOTS, f"leftright-{state}-{side}.jpg")
            sheet.save(path, quality=88)
            made.append(path)
    return made


def main():
    ents = inventory()
    mons = [e for e in ents if e.startswith("btv_mon_")]
    bosses = [e for e in ents if e.startswith("btv_boss_")]
    missing, made = [], 0
    for sp in sorted(ents):
        for state in STATES:
            if state not in ents[sp]:
                missing.append(f"{sp}_{state}_v04.png")
                continue
            src = Image.open(os.path.join(
                SPRITES, f"{sp}_{state}_v04.png")).convert("RGBA")
            plain_flip = src.transpose(Image.FLIP_LEFT_RIGHT)
            for side in ("right", "left"):
                out = make_side(src, f"{sp}_{state}", side)
                assert out.size == src.size, (sp, state, side)
                want_alpha = src.split()[3] if side == "right" \
                    else plain_flip.split()[3]
                assert out.split()[3].tobytes() == want_alpha.tobytes(), \
                    (sp, state, side, "alpha")
                assert out.tobytes() != src.tobytes(), (sp, state, side)
                assert out.tobytes() != plain_flip.tobytes(), (sp, state, side)
                out.save(os.path.join(
                    SPRITES, f"{sp}_{state}_{side}_v04.png"))
                made += 1
    sheets = contact_sheets(ents)
    print(f"monsters={len(mons)} bosses={len(bosses)} entities={len(ents)} "
          f"made={made} expected={len(ents) * 3 * 2} missing={missing}")
    for s in sheets:
        print("sheet", s)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())

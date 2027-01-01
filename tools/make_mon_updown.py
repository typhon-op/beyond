#!/usr/bin/env python3
"""Beyond the Veil — monster up/down directional sprites (Yasmina+Omar).

For every btv_mon_* species with _idle/_move_1/_move_2 _v04 sprites, create
  <species>_<state>_down_v04.png   front view (facing camera)
  <species>_<state>_up_v04.png     back view (facing away, no face/eyes)
Originals are never modified. Canvas size, alpha channel, footprint and
anchor are preserved exactly (the original alpha is re-applied verbatim).

Method (deterministic, PIL + stdlib only, seeded per filename):
  down: the v04 art is already front-ish, so it gets a real painted
        variation pass — warm glaze, seeded directional brush scumble in the
        species' own palette, warm rim light on the lit edge, ground
        occlusion at the base, ash grain. Never a byte-identical copy.
  up:   a dorsal repaint inside the same silhouette — base darkened and
        desaturated, bright facial features (glowing eyes, teeth, eye
        whites, lit muzzles) detected by luminance/saturation and painted
        over with local dorsal tone, then a heavy coherent brush-scumble
        layer in darkened palette colours (fur/scale/shell back texture),
        a spine ridge along the body's major axis, warm rim light, ink
        contour kept on the unlit edge, ash grain.
Honest limit: this is code-painted derivation from the front/side art, not
newly drawn back-view anatomy; silhouette/legs keep the source pose.
"""
import colorsys
import hashlib
import os
import random
import re
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
SHOTS = os.path.join(ROOT, "shots-updown")
STATES = ("idle", "move_1", "move_2")
PAT = re.compile(r"^(btv_mon_.+?)_(idle|move_1|move_2)_v04\.png$")


def seed_for(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:12], 16)


def clamp(v):
    return max(0, min(255, int(round(v))))


def desat_darken(rgb, desat, mul, warm=0.0):
    r, g, b = rgb
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    r = (r + (lum - r) * desat) * mul
    g = (g + (lum - g) * desat) * mul
    b = (b + (lum - b) * desat) * mul
    if warm:
        r += warm * 14
        b -= warm * 10
    return (clamp(r), clamp(g), clamp(b))


def palette(im, lo=0.15, hi=0.7, count=14):
    px = im.load()
    cols = []
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a > 160:
                cols.append((0.299 * r + 0.587 * g + 0.114 * b, (r, g, b)))
    cols.sort()
    if not cols:
        return [(90, 80, 70)]
    picks = []
    for i in range(count):
        t = lo + (hi - lo) * (i / max(1, count - 1))
        picks.append(cols[min(len(cols) - 1, int(t * len(cols)))][1])
    return picks


def alpha_bbox(a):
    return a.getbbox()


def interior_points(a, rng, want):
    """Random points at least ~3px inside the alpha footprint."""
    px = a.load()
    w, h = a.size
    bb = alpha_bbox(a)
    pts, tries = [], 0
    while len(pts) < want and tries < want * 30:
        tries += 1
        x = rng.randint(bb[0], bb[2] - 1)
        y = rng.randint(bb[1], bb[3] - 1)
        if px[x, y] < 200:
            continue
        if x < 3 or y < 3 or x >= w - 3 or y >= h - 3:
            continue
        if min(px[x - 3, y], px[x + 3, y], px[x, y - 3], px[x, y + 3]) < 160:
            continue
        pts.append((x, y))
    return pts


def flow_angle(bb, rng, x, y):
    """Coherent brush direction: along the body's major axis, slight wave."""
    import math
    wide = (bb[2] - bb[0]) >= (bb[3] - bb[1]) * 0.95
    base = 0.0 if wide else math.pi / 2
    wave = 0.35 * math.sin((x + y) / 22.0)
    return base + wave + rng.uniform(-0.28, 0.28)


def brush_scumble(base, a, rng, pal, n, alpha_lo, alpha_hi, len_lo, len_hi,
                  wid_lo, wid_hi):
    import math
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    bb = alpha_bbox(a)
    for (x, y) in interior_points(a, rng, n):
        ang = flow_angle(bb, rng, x, y)
        ln = rng.uniform(len_lo, len_hi)
        dx, dy = math.cos(ang) * ln / 2, math.sin(ang) * ln / 2
        col = pal[rng.randrange(len(pal))]
        al = rng.randint(alpha_lo, alpha_hi)
        dr.line([(x - dx, y - dy), (x + dx, y + dy)],
                fill=col + (al,), width=rng.randint(wid_lo, wid_hi))
    # clip paint to the original footprint
    overlay.putalpha(Image.composite(overlay.split()[3],
                                     Image.new("L", base.size, 0), a))
    return Image.alpha_composite(base, overlay)


def rim_and_ink(im, a, rim_strength):
    """Warm rim on top/left lit edge; dark ink contour elsewhere."""
    px, ap = im.load(), a.load()
    w, h = im.size
    out = im.copy()
    op = out.load()
    warm = (255, 176, 96)
    for y in range(h):
        for x in range(w):
            if ap[x, y] < 40:
                continue
            edge_lit = (x == 0 or ap[x - 1, y] < 40) or (y == 0 or ap[x, y - 1] < 40)
            edge_any = edge_lit or (x == w - 1 or ap[x + 1, y] < 40) or \
                       (y == h - 1 or ap[x, y + 1] < 40)
            r, g, b, al = px[x, y]
            if edge_lit:
                s = rim_strength
                op[x, y] = (clamp(r + (warm[0] - r) * s),
                            clamp(g + (warm[1] - g) * s),
                            clamp(b + (warm[2] - b) * s), al)
            elif edge_any:
                op[x, y] = (clamp(r * 0.55), clamp(g * 0.52), clamp(b * 0.55), al)
    return out


def grain(im, a, rng, amp):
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


def make_down(src, name):
    rng = random.Random(seed_for(name + ":down"))
    a = src.split()[3]
    # warm glaze + slight saturation lift (front view, lit toward camera)
    px = src.load()
    base = Image.new("RGBA", src.size)
    bp = base.load()
    bb = alpha_bbox(a)
    for y in range(src.height):
        t = (y - bb[1]) / max(1, (bb[3] - bb[1]))  # 0 top .. 1 base
        for x in range(src.width):
            r, g, b, al = px[x, y]
            if al == 0:
                bp[x, y] = (0, 0, 0, 0)
                continue
            h_, s_, v_ = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            s_ = min(1.0, s_ * 1.07)
            v_ = min(1.0, v_ * (1.06 - 0.13 * t))  # lit face, occluded base
            rr, gg, bbv = colorsys.hsv_to_rgb(h_, s_, v_)
            bp[x, y] = (clamp(rr * 255 + 4), clamp(gg * 255 + 1),
                        clamp(bbv * 255 - 3), al)
    pal = [desat_darken(c, 0.08, 1.02, warm=0.4) for c in palette(src)]
    base = brush_scumble(base, a, rng, pal, n=650, alpha_lo=34, alpha_hi=76,
                         len_lo=6, len_hi=15, wid_lo=2, wid_hi=4)
    base = rim_and_ink(base, a, rim_strength=0.28)
    base = grain(base, a, rng, amp=6)
    base.putalpha(a)
    return base


def make_up(src, name):
    rng = random.Random(seed_for(name + ":up"))
    a = src.split()[3]
    px = src.load()
    bb = alpha_bbox(a)
    # 1) dorsal base: darker, desaturated, luminance clamped so no facial
    #    highlight (eye glow, teeth, eye-white) survives at face brightness
    base = Image.new("RGBA", src.size)
    bp = base.load()
    for y in range(src.height):
        t = (y - bb[1]) / max(1, (bb[3] - bb[1]))
        for x in range(src.width):
            r, g, b, al = px[x, y]
            if al == 0:
                bp[x, y] = (0, 0, 0, 0)
                continue
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            mul = 0.80 - 0.10 * t
            if lum > 140:
                mul *= 140.0 / lum  # clamp bright features to dorsal value
            rr, gg, bbv = desat_darken((r, g, b), 0.58, mul, warm=0.25)
            bp[x, y] = (rr, gg, bbv, al)
    # 2) paint over detected facial features with local dorsal tone:
    #    bright or saturated-lit pixels (eyes, teeth, glowing mouths, muzzles)
    overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    for y in range(0, src.height, 3):
        for x in range(0, src.width, 3):
            r, g, b, al = px[x, y]
            if al < 160:
                continue
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            sat = max(r, g, b) - min(r, g, b)
            if lum > 132 or (sat > 58 and lum > 68):
                col = desat_darken((r, g, b), 0.72, 0.5, warm=0.3)
                rad = rng.randint(6, 9)
                dr.ellipse([x - rad, y - rad, x + rad, y + rad],
                           fill=col + (228,))
    overlay.putalpha(Image.composite(overlay.split()[3],
                                     Image.new("L", src.size, 0), a))
    base = Image.alpha_composite(base, overlay)
    # 3) heavy coherent dorsal scumble (fur / scale / shell back texture)
    pal = [desat_darken(c, 0.55, m, warm=0.3)
           for c in palette(src, lo=0.15, hi=0.78)
           for m in (0.62, 0.82, 1.02)]
    base = brush_scumble(base, a, rng, pal, n=1500, alpha_lo=95,
                         alpha_hi=170, len_lo=8, len_hi=19, wid_lo=3, wid_hi=5)
    # 4) spine ridge along the major axis + warm offset highlight
    overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    cx, cy = (bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2
    wide = (bb[2] - bb[0]) >= (bb[3] - bb[1]) * 0.95
    dark = desat_darken(palette(src, lo=0.05, hi=0.2, count=2)[0], 0.5, 0.6)
    import math
    steps = 26
    for i in range(steps):
        if i % 3 == 2:
            continue  # broken painted ridge, never a ruled stripe
        t0, t1 = i / steps, (i + 1) / steps
        if wide:
            y0 = bb[1] + (bb[3] - bb[1]) * 0.38
            x0 = bb[0] + 8 + (bb[2] - bb[0] - 16) * t0
            x1 = bb[0] + 8 + (bb[2] - bb[0] - 16) * t1
            arc = 3 * math.sin(t0 * math.pi)
            dr.line([(x0, y0 - arc), (x1, y0 - arc)], fill=dark + (78,), width=6)
            dr.line([(x0, y0 - arc - 5), (x1, y0 - arc - 5)],
                    fill=(255, 176, 96, 42), width=2)
        else:
            y0 = bb[1] + 8 + (bb[3] - bb[1] - 16) * t0
            y1 = bb[1] + 8 + (bb[3] - bb[1] - 16) * t1
            sway = 2.5 * math.sin(t0 * math.pi * 2)
            dr.line([(cx + sway, y0), (cx + sway, y1)], fill=dark + (78,), width=6)
            dr.line([(cx + sway - 5, y0), (cx + sway - 5, y1)],
                    fill=(255, 176, 96, 42), width=2)
    overlay.putalpha(Image.composite(overlay.split()[3],
                                     Image.new("L", src.size, 0), a))
    base = Image.alpha_composite(base, overlay)
    # 5) second lighter scumble to break the ridge into painted marks
    base = brush_scumble(base, a, rng, pal, n=500, alpha_lo=60, alpha_hi=120,
                         len_lo=6, len_hi=14, wid_lo=2, wid_hi=4)
    # 6) tall/square species carry their face centre-frame (eye-creatures,
    #    humanoids): extra opaque dorsal dabs over that zone so no eye-ring
    #    ghost survives; wide quadrupeds keep their side head as back-of-head
    if (bb[2] - bb[0]) < (bb[3] - bb[1]) * 1.25:
        overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
        dr = ImageDraw.Draw(overlay)
        for _ in range(520):
            x = rng.gauss(cx, (bb[2] - bb[0]) * 0.20)
            y = rng.gauss(bb[1] + (bb[3] - bb[1]) * 0.36,
                          (bb[3] - bb[1]) * 0.20)
            rad = rng.randint(4, 7)
            col = pal[rng.randrange(len(pal))]
            dr.ellipse([x - rad, y - rad, x + rad, y + rad],
                       fill=col + (rng.randint(130, 205),))
        overlay.putalpha(Image.composite(overlay.split()[3],
                                         Image.new("L", src.size, 0), a))
        base = Image.alpha_composite(base, overlay)
        base = brush_scumble(base, a, rng, pal, n=350, alpha_lo=55,
                             alpha_hi=110, len_lo=6, len_hi=13,
                             wid_lo=2, wid_hi=4)
    base = rim_and_ink(base, a, rim_strength=0.34)
    base = grain(base, a, rng, amp=8)
    base.putalpha(a)
    return base


def inventory():
    species = {}
    for f in sorted(os.listdir(SPRITES)):
        m = PAT.match(f)
        if m:
            species.setdefault(m.group(1), set()).add(m.group(2))
    return species


def contact_sheets(species):
    os.makedirs(SHOTS, exist_ok=True)
    names = sorted(species)
    # idle before/after triples, 10 species per sheet
    for part in range(3):
        sub = names[part * 10:(part + 1) * 10]
        sheet = Image.new("RGB", (3 * 130 + 150, len(sub) * 132), (28, 24, 32))
        dr = ImageDraw.Draw(sheet)
        for row, sp in enumerate(sub):
            dr.text((4, row * 132 + 58), sp.replace("btv_mon_", ""),
                    fill=(255, 220, 160))
            for col, suffix in enumerate(("_idle_v04", "_idle_down_v04",
                                          "_idle_up_v04")):
                im = Image.open(os.path.join(SPRITES, sp + suffix + ".png"))
                sheet.paste(im, (150 + col * 130 + 1, row * 132 + 2), im)
        for col, lab in enumerate(("ORIG", "DOWN", "UP (back)")):
            dr.text((150 + col * 130 + 4, 2), lab, fill=(160, 220, 255))
        sheet.save(os.path.join(SHOTS, f"monsters-{part + 1}.jpg"), quality=88)
    # move frames: all 30 up, all 30 down (face-check grids)
    for state in ("move_1", "move_2"):
        for direction in ("up", "down"):
            sheet = Image.new("RGB", (6 * 130, 5 * 132), (28, 24, 32))
            dr = ImageDraw.Draw(sheet)
            for i, sp in enumerate(names):
                im = Image.open(os.path.join(
                    SPRITES, f"{sp}_{state}_{direction}_v04.png"))
                x, y = (i % 6) * 130, (i // 6) * 132
                sheet.paste(im, (x + 1, y + 1), im)
                dr.text((x + 3, y + 118), sp.replace("btv_mon_", "")[:18],
                        fill=(255, 220, 160))
            sheet.save(os.path.join(
                SHOTS, f"monsters-{state}-{direction}.jpg"), quality=88)


def main():
    species = inventory()
    missing, made = [], 0
    for sp in sorted(species):
        for state in STATES:
            if state not in species[sp]:
                missing.append(f"{sp}_{state}_v04.png")
                continue
            src = Image.open(os.path.join(
                SPRITES, f"{sp}_{state}_v04.png")).convert("RGBA")
            for direction, fn in (("down", make_down), ("up", make_up)):
                out = fn(src, f"{sp}_{state}")
                assert out.size == src.size
                assert out.split()[3].tobytes() == src.split()[3].tobytes()
                out.save(os.path.join(
                    SPRITES, f"{sp}_{state}_{direction}_v04.png"))
                made += 1
    contact_sheets(species)
    print(f"species={len(species)} made={made} missing={missing}")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())

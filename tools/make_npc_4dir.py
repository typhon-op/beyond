#!/usr/bin/env python3
"""Beyond the Veil — NPC 4-orientation sprites (Zineb lead, NPC art team).

Lucas expansion: every NPC gets up/down/left/right. For every existing
btv_npc_*_<state>_v04.png with state in idle/move_1/move_2 (inventory at
run time: 48 NPCs, idle only — no move_1/move_2 files exist; idle_2/idle_3
are extra front frames outside this pass), create
  <npc>_<state>_down_v04.png   front, facing camera (painted variation)
  <npc>_<state>_up_v04.png     BACK view, facing away (no face/eyes)
  <npc>_<state>_right_v04.png  side profile-ish, facing right
  <npc>_<state>_left_v04.png   side profile-ish, facing left
Originals are never modified. Same canvas (128x192) and feet anchor.
Down/up keep the original alpha footprint verbatim; right/left are a
narrower profile silhouette (mirrored pair), same baseline/centre anchor.

Method (deterministic, PIL + stdlib only, seeded per filename; house
hand-painted-looking material: layered glazes, directional scumble,
ink contour, warm rim, ash grain — see generative-painting skill):
  down:  v04 art is already front-ish; warm glaze, seeded vertical brush
         scumble in the NPC's own palette, warm rim, base occlusion,
         grain. Never byte-identical to the source.
  up:    dorsal repaint inside the same silhouette — base darkened and
         desaturated with luminance clamped (no eye-glow/skin highlight
         survives), head zone repainted as back-of-head/hood (dark
         palette, centre seam, vertical fold strokes), a translucent
         cloak panel over the torso front (covers beard/buttons/emblem),
         bright/saturated facial features painted over, heavy vertical
         scumble, warm rim on top/lit edge, ink contour, grain.
  right: profile warp — horizontal compression about the figure centre
         with a forward shift that peaks at head/chest (face/chest lead,
         cloak trails), trailing half shaded darker, leading edge warm
         rim, head split into dark back-of-head + lit face sliver with a
         single subtle eye, scumble + grain in own palette.
  left:  mirrored right geometry with its own seeded cooler glaze and
         scumble (not a plain flip file-copy).
Honest limit: code-painted derivation from the front art, not newly
drawn anatomy; weapons/props keep the source pose, squeezed in profile.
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
PAT = re.compile(r"^(btv_npc_.+?)_(idle|move_1|move_2)_v04\.png$")
WARM = (255, 176, 96)


def seed_for(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:12], 16)


def clamp(v):
    return max(0, min(255, int(round(v))))


def lum(rgb):
    return 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2]


def desat_darken(rgb, desat, mul, warm=0.0):
    r, g, b = rgb
    l = lum(rgb)
    r = (r + (l - r) * desat) * mul
    g = (g + (l - g) * desat) * mul
    b = (b + (l - b) * desat) * mul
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
                cols.append((lum((r, g, b)), (r, g, b)))
    cols.sort()
    if not cols:
        return [(90, 80, 70)]
    return [cols[min(len(cols) - 1,
                      int((lo + (hi - lo) * i / max(1, count - 1))
                          * len(cols)))][1]
            for i in range(count)]


def clip_overlay(base, overlay, a):
    overlay.putalpha(Image.composite(overlay.split()[3],
                                     Image.new("L", base.size, 0), a))
    return Image.alpha_composite(base, overlay)


def interior_points(a, rng, want):
    px = a.load()
    w, h = a.size
    bb = a.getbbox()
    pts, tries = [], 0
    while len(pts) < want and tries < want * 30:
        tries += 1
        x = rng.randint(bb[0], bb[2] - 1)
        y = rng.randint(bb[1], bb[3] - 1)
        if px[x, y] < 200 or x < 3 or y < 3 or x >= w - 3 or y >= h - 3:
            continue
        if min(px[x - 3, y], px[x + 3, y], px[x, y - 3], px[x, y + 3]) < 160:
            continue
        pts.append((x, y))
    return pts


def scumble(base, a, rng, pal, n, alpha_lo, alpha_hi, len_lo, len_hi,
            wid_lo, wid_hi, lean=0.0):
    """Vertical-ish directional brush marks (cloak/hair/cloth fall)."""
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    for (x, y) in interior_points(a, rng, n):
        ang = math.pi / 2 + lean + 0.3 * math.sin((x + y) / 24.0) \
            + rng.uniform(-0.26, 0.26)
        ln = rng.uniform(len_lo, len_hi)
        dx, dy = math.cos(ang) * ln / 2, math.sin(ang) * ln / 2
        dr.line([(x - dx, y - dy), (x + dx, y + dy)],
                fill=pal[rng.randrange(len(pal))]
                + (rng.randint(alpha_lo, alpha_hi),),
                width=rng.randint(wid_lo, wid_hi))
    return clip_overlay(base, overlay, a)


def rim_and_ink(im, a, rim_strength, lit="left"):
    px, ap = im.load(), a.load()
    w, h = im.size
    out = im.copy()
    op = out.load()
    for y in range(h):
        for x in range(w):
            if ap[x, y] < 40:
                continue
            top = y == 0 or ap[x, y - 1] < 40
            side = (x == 0 or ap[x - 1, y] < 40) if lit == "left" \
                else (x == w - 1 or ap[x + 1, y] < 40)
            edge_any = top or side or (x == 0 or ap[x - 1, y] < 40) or \
                (x == w - 1 or ap[x + 1, y] < 40) or \
                (y == h - 1 or ap[x, y + 1] < 40)
            r, g, b, al = px[x, y]
            if top or side:
                s = rim_strength
                op[x, y] = (clamp(r + (WARM[0] - r) * s),
                            clamp(g + (WARM[1] - g) * s),
                            clamp(b + (WARM[2] - b) * s), al)
            elif edge_any:
                op[x, y] = (clamp(r * 0.55), clamp(g * 0.52),
                            clamp(b * 0.55), al)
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
    px = src.load()
    bb = a.getbbox()
    base = Image.new("RGBA", src.size)
    bp = base.load()
    for y in range(src.height):
        t = (y - bb[1]) / max(1, bb[3] - bb[1])
        for x in range(src.width):
            r, g, b, al = px[x, y]
            if al == 0:
                bp[x, y] = (0, 0, 0, 0)
                continue
            h_, s_, v_ = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            s_ = min(1.0, s_ * 1.07)
            v_ = min(1.0, v_ * (1.06 - 0.13 * t))
            rr, gg, bv = colorsys.hsv_to_rgb(h_, s_, v_)
            bp[x, y] = (clamp(rr * 255 + 4), clamp(gg * 255 + 1),
                        clamp(bv * 255 - 3), al)
    pal = [desat_darken(c, 0.08, 1.02, warm=0.4) for c in palette(src)]
    base = scumble(base, a, rng, pal, 420, 26, 58, 6, 15, 2, 4)
    base = rim_and_ink(base, a, 0.38)
    base = grain(base, a, rng, 6)
    base.putalpha(a)
    return base


def make_up(src, name):
    rng = random.Random(seed_for(name + ":up"))
    a = src.split()[3]
    px = src.load()
    bb = a.getbbox()
    bh = bb[3] - bb[1]
    cx = (bb[0] + bb[2]) / 2
    # 1) dorsal base: darker, desaturated, luminance clamped
    base = Image.new("RGBA", src.size)
    bp = base.load()
    for y in range(src.height):
        t = (y - bb[1]) / max(1, bh)
        for x in range(src.width):
            r, g, b, al = px[x, y]
            if al == 0:
                bp[x, y] = (0, 0, 0, 0)
                continue
            mul = 0.82 - 0.08 * t
            l = lum((r, g, b))
            if l > 150:
                mul *= 150.0 / l
            rr, gg, bv = desat_darken((r, g, b), 0.55, mul, warm=0.25)
            bp[x, y] = (rr, gg, bv, al)
    pal_dark = [desat_darken(c, 0.55, m, warm=0.3)
                for c in palette(src, lo=0.12, hi=0.62)
                for m in (0.72, 0.92, 1.12)]
    # 2) paint over bright/saturated facial features anywhere (eye glow,
    #    teeth, lit skin, chest emblem highlights)
    overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    for y in range(0, src.height, 3):
        for x in range(0, src.width, 3):
            r, g, b, al = px[x, y]
            if al < 160:
                continue
            l = lum((r, g, b))
            sat = max(r, g, b) - min(r, g, b)
            if l > 145 or (sat > 95 and l > 100):
                col = desat_darken((r, g, b), 0.72, 0.5, warm=0.3)
                rad = rng.randint(5, 8)
                dr.ellipse([x - rad, y - rad, x + rad, y + rad],
                           fill=col + (232,))
    base = clip_overlay(base, overlay, a)
    # 3) back-of-head / hood repaint: head zone gets near-opaque dark
    #    palette wash + centre seam + vertical hair/cloak folds, so no
    #    face, eyes, beard or veil front can read through
    head_bot = bb[1] + bh * 0.30
    overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    hood = desat_darken(palette(src, lo=0.2, hi=0.45, count=3)[1],
                        0.5, 0.80, warm=0.2)
    dr.ellipse([cx - (bb[2] - bb[0]) * 0.34, bb[1] - 4,
                cx + (bb[2] - bb[0]) * 0.34, head_bot + bh * 0.06],
               fill=hood + (228,))
    base = clip_overlay(base, overlay, a)
    # 4) cloak panel over torso front (beard/buttons/emblem/sash front)
    overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    cloak = desat_darken(palette(src, lo=0.25, hi=0.5, count=3)[1],
                         0.5, 0.88, warm=0.25)
    tw = (bb[2] - bb[0]) * 0.30
    dr.polygon([(cx - tw * 0.8, head_bot - bh * 0.04),
                (cx + tw * 0.8, head_bot - bh * 0.04),
                (cx + tw, bb[3] - bh * 0.10),
                (cx - tw, bb[3] - bh * 0.10)], fill=cloak + (132,))
    base = clip_overlay(base, overlay, a)
    # 5) heavy coherent dorsal scumble (cloak/hair back texture)
    base = scumble(base, a, rng, pal_dark, 1500, 105, 185, 8, 19, 3, 5)
    # 6) centre back seam + fold lines, broken by a lighter scumble
    overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    dark = desat_darken(palette(src, lo=0.05, hi=0.2, count=2)[0], 0.5, 0.6)
    dr.line([(cx, bb[1] + 6), (cx, bb[3] - bh * 0.08)],
            fill=dark + (92,), width=7)
    for fx in (-0.18, 0.18):
        x = cx + fx * (bb[2] - bb[0])
        dr.line([(x, head_bot), (x + fx * 14, bb[3] - bh * 0.10)],
                fill=dark + (90,), width=4)
    base = clip_overlay(base, overlay, a)
    base = scumble(base, a, rng, pal_dark, 500, 60, 120, 6, 14, 2, 4)
    base = rim_and_ink(base, a, 0.55)
    base = grain(base, a, rng, 8)
    base.putalpha(a)
    return base


def profile_warp(src):
    """Compress horizontally about centre; head/chest lead forward (+x),
    hem trails. Inverse-mapped with bilinear sampling, alpha included."""
    a = src.split()[3]
    bb = a.getbbox()
    bh = bb[3] - bb[1]
    cx = (bb[0] + bb[2]) / 2
    squeeze = 0.68
    px = src.load()
    out = Image.new("RGBA", src.size, (0, 0, 0, 0))
    op = out.load()

    def forward(y):
        t = (y - bb[1]) / max(1, bh)  # 0 head .. 1 hem
        # peak at head/chest, taper to slight trail at hem
        return 9.0 * math.exp(-((t - 0.16) / 0.20) ** 2) \
            + 3.0 * math.exp(-((t - 0.45) / 0.22) ** 2) - 2.0 * t

    for y in range(src.height):
        fwd = forward(y)
        for x in range(src.width):
            sx = cx + (x - cx - fwd) / squeeze
            if sx < 0 or sx > src.width - 1:
                continue
            x0 = int(math.floor(sx))
            x1 = min(src.width - 1, x0 + 1)
            fr = sx - x0
            c0, c1 = px[x0, y], px[x1, y]
            # premultiply-ish: weight colour by alpha to avoid fringe
            a0, a1 = c0[3] * (1 - fr), c1[3] * fr
            at = a0 + a1
            if at < 1:
                continue
            op[x, y] = tuple(
                clamp((c0[i] * a0 + c1[i] * a1) / at) for i in range(3)) \
                + (clamp(at),)
    return out


def make_right(src, name):
    rng = random.Random(seed_for(name + ":right"))
    warped = profile_warp(src)
    a = warped.split()[3]
    bb = a.getbbox()
    bh = bb[3] - bb[1]
    cx = (bb[0] + bb[2]) / 2
    px = warped.load()
    base = Image.new("RGBA", src.size)
    bp = base.load()
    head_bot = bb[1] + bh * 0.30
    for y in range(src.height):
        t = (y - bb[1]) / max(1, bh)
        for x in range(src.width):
            r, g, b, al = px[x, y]
            if al == 0:
                bp[x, y] = (0, 0, 0, 0)
                continue
            # trailing (left/back) side darker, leading side lit
            side = (x - bb[0]) / max(1, bb[2] - bb[0])  # 0 back .. 1 front
            mul = (0.72 + 0.38 * side) * (1.04 - 0.10 * t)
            desat = 0.35 * (1 - side)
            rr, gg, bv = desat_darken((r, g, b), desat, mul, warm=0.2 * side)
            # head: dark back-of-head, lit face sliver at the front
            if y < head_bot:
                if side < 0.55:
                    rr, gg, bv = desat_darken((rr, gg, bv), 0.45, 0.62,
                                              warm=0.15)
                else:
                    rr, gg, bv = desat_darken((rr, gg, bv), 0.05, 1.12,
                                              warm=0.35)
            bp[x, y] = (rr, gg, bv, al)
    pal = [desat_darken(c, 0.2, m, warm=0.25)
           for c in palette(src) for m in (0.7, 0.95)]
    base = scumble(base, a, rng, pal, 700, 45, 95, 6, 15, 2, 4, lean=0.18)
    # single subtle eye + brow on the lit face sliver (profile read)
    overlay = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(overlay)
    ex = cx + (bb[2] - bb[0]) * 0.20
    ey = bb[1] + bh * 0.135
    if a.load()[clamp(ex), clamp(ey)] > 160:
        dr.ellipse([ex - 2.2, ey - 2.2, ex + 2.2, ey + 2.2],
                   fill=(28, 18, 14, 235))
        dr.ellipse([ex - 0.9, ey - 0.9, ex + 0.9, ey + 0.9],
                   fill=(255, 190, 110, 235))
        dr.line([(ex - 4, ey - 5), (ex + 4, ey - 6)],
                fill=(30, 20, 16, 200), width=2)
    base = clip_overlay(base, overlay, a)
    base = rim_and_ink(base, a, 0.5, lit="right")
    base = grain(base, a, rng, 7)
    base.putalpha(a)
    return base


def make_left(right, src, name):
    """Mirrored right geometry + own seeded cooler glaze/scumble."""
    rng = random.Random(seed_for(name + ":left"))
    mirrored = right.transpose(Image.FLIP_LEFT_RIGHT)
    a = mirrored.split()[3]
    px = mirrored.load()
    base = Image.new("RGBA", right.size)
    bp = base.load()
    for y in range(right.height):
        for x in range(right.width):
            r, g, b, al = px[x, y]
            if al == 0:
                bp[x, y] = (0, 0, 0, 0)
                continue
            bp[x, y] = (clamp(r * 0.97 - 2), clamp(g * 0.99),
                        clamp(b * 1.04 + 4), al)
    pal = [desat_darken(c, 0.22, m, warm=0.05)
           for c in palette(src) for m in (0.7, 0.95)]
    base = scumble(base, a, rng, pal, 380, 34, 72, 6, 15, 2, 4, lean=-0.18)
    base = grain(base, a, rng, 7)
    base.putalpha(a)
    return base


def inventory():
    npcs = {}
    for f in sorted(os.listdir(SPRITES)):
        m = PAT.match(f)
        if m:
            npcs.setdefault(m.group(1), set()).add(m.group(2))
    return npcs


def contact_sheets(npcs):
    os.makedirs(SHOTS, exist_ok=True)
    names = sorted(npcs)
    cols = [("_idle_v04", "ORIG"), ("_idle_down_v04", "DOWN"),
            ("_idle_up_v04", "UP back"), ("_idle_right_v04", "RIGHT"),
            ("_idle_left_v04", "LEFT")]
    per = 8
    for part in range(math.ceil(len(names) / per)):
        sub = names[part * per:(part + 1) * per]
        sheet = Image.new("RGB", (190 + len(cols) * 130, len(sub) * 196),
                          (28, 24, 32))
        dr = ImageDraw.Draw(sheet)
        for row, npc in enumerate(sub):
            dr.text((4, row * 196 + 88), npc.replace("btv_npc_", ""),
                    fill=(255, 220, 160))
            for col, (suffix, _lab) in enumerate(cols):
                im = Image.open(os.path.join(SPRITES, npc + suffix + ".png"))
                sheet.paste(im, (190 + col * 130 + 1, row * 196 + 2), im)
        for col, (_suffix, lab) in enumerate(cols):
            dr.text((190 + col * 130 + 4, 2), lab, fill=(160, 220, 255))
        sheet.save(os.path.join(SHOTS, f"npc-{part + 1}.jpg"), quality=88)


def main():
    npcs = inventory()
    missing, made = [], 0
    for npc in sorted(npcs):
        for state in STATES:
            if state not in npcs[npc]:
                missing.append(f"{npc}_{state}_v04.png")
                continue
            src = Image.open(os.path.join(
                SPRITES, f"{npc}_{state}_v04.png")).convert("RGBA")
            down = make_down(src, f"{npc}_{state}")
            up = make_up(src, f"{npc}_{state}")
            right = make_right(src, f"{npc}_{state}")
            left = make_left(right, src, f"{npc}_{state}")
            for direction, out in (("down", down), ("up", up),
                                   ("right", right), ("left", left)):
                assert out.size == src.size, (npc, direction)
                if direction in ("down", "up"):
                    assert out.split()[3].tobytes() == \
                        src.split()[3].tobytes(), (npc, direction)
            assert left.split()[3].tobytes() == right.transpose(
                Image.FLIP_LEFT_RIGHT).split()[3].tobytes(), npc
            for direction, out in (("down", down), ("up", up),
                                   ("right", right), ("left", left)):
                out.save(os.path.join(
                    SPRITES, f"{npc}_{state}_{direction}_v04.png"))
                made += 1
    contact_sheets(npcs)
    print(f"npcs={len(npcs)} made={made} missing_states={len(missing)}")
    for m in missing:
        print("missing:", m)
    return 0


if __name__ == "__main__":
    sys.exit(main())

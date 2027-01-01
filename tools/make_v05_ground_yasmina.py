#!/usr/bin/env python3
"""V05 valley ground repaint (Yasmina, GROUND only).

Repaints in place, same filename / same 32x32 size:
  game/assets/sprites/btv_tile_scorched_ground_a_v01.png
  game/assets/sprites/btv_tile_scorched_ground_b_v01.png
  game/assets/sprites/btv_tile_ruined_stone_v01.png

Why: the old tiles are flat reddish pixel noise beside the painted hero.
New read per JINN-WORLD-GUIDE-REF.md: perpetual dusk, ash + black sand,
basalt plates, copper dust, ember flecks in the cracks, cold blue-grey
shadow against warm light. No medieval grey-castle stone.

Method (PIL only, deterministic seeds): paint at 256x256 with tileable
value-noise fbm (wrapped grids), toroidal Voronoi plates for the cracked
earth / flagstone joints, wrapped soft brush dabs (ash drifts, wind
streaks, copper dust, cold shadow), basalt shards, ember flecks with
halos -- then downscale LANCZOS to 32x32. Supersampling is what makes
it painterly instead of pixelly at final size: soft gradients, anti-
aliased cracks, no single-pixel speckle. Everything is periodic /
drawn at 9 wrapped offsets, so tiles repeat seamless-ish. A and B are
mean-luminance matched so the in-game A/B checkerboard does not read
as a checkerboard.

Originals are backed up once to shots-v05/before/ (never overwritten on
rerun, so the true originals survive). Contact sheet:
shots-v05/yasmina-sheet.png (before / after / tiled field).

No code edits. Rerunnable: python3 tools/make_v05_ground_yasmina.py
"""
import math
import os
import random
import shutil

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
SHOTS = os.path.join(ROOT, "shots-v05")
BEFORE = os.path.join(SHOTS, "before")

SS = 256          # supersample canvas
FINAL = 32        # in-place size, unchanged
TILES = [
    "btv_tile_scorched_ground_a_v01.png",
    "btv_tile_scorched_ground_b_v01.png",
    "btv_tile_ruined_stone_v01.png",
]

# ---------------------------------------------------------------- noise

def make_grid(rng, nx, ny):
    return [[rng.random() for _ in range(nx)] for _ in range(ny)]


def sample(grid, u, v):
    """Tileable smooth value noise; u, v in [0, 1)."""
    ny = len(grid)
    nx = len(grid[0])
    x = (u % 1.0) * nx
    y = (v % 1.0) * ny
    xi, yi = int(x), int(y)
    xf, yf = x - xi, y - yi
    sx = xf * xf * (3 - 2 * xf)
    sy = yf * yf * (3 - 2 * yf)
    x0, x1 = xi % nx, (xi + 1) % nx
    y0, y1 = yi % ny, (yi + 1) % ny
    top = grid[y0][x0] * (1 - sx) + grid[y0][x1] * sx
    bot = grid[y1][x0] * (1 - sx) + grid[y1][x1] * sx
    return top * (1 - sy) + bot * sy


def fbm(grids_weights, u, v):
    total = 0.0
    wsum = 0.0
    for grid, w in grids_weights:
        total += sample(grid, u, v) * w
        wsum += w
    return total / wsum


def ramp(stops, t):
    t = max(0.0, min(1.0, t))
    for i in range(len(stops) - 1):
        t0, c0 = stops[i]
        t1, c1 = stops[i + 1]
        if t <= t1:
            f = 0.0 if t1 == t0 else (t - t0) / (t1 - t0)
            return tuple(c0[k] + (c1[k] - c0[k]) * f for k in range(3))
    return tuple(float(c) for c in stops[-1][1])


def smoothstep(a, b, x):
    f = max(0.0, min(1.0, (x - a) / (b - a)))
    return f * f * (3 - 2 * f)


# ------------------------------------------------------------- voronoi

def voronoi_points(rng, n, jitter=0.38):
    pts = []
    cell = SS / n
    for gy in range(n):
        for gx in range(n):
            pts.append(((gx + 0.5 + rng.uniform(-jitter, jitter)) * cell,
                        (gy + 0.5 + rng.uniform(-jitter, jitter)) * cell))
    return pts


def voronoi_dists(pts, x, y):
    """Toroidal nearest / second-nearest distance (tileable plates)."""
    d1 = d2 = 1e18
    for px, py in pts:
        dx = abs(x - px)
        dy = abs(y - py)
        if dx > SS / 2:
            dx = SS - dx
        if dy > SS / 2:
            dy = SS - dy
        d = dx * dx + dy * dy
        if d < d1:
            d1, d2 = d, d1
        elif d < d2:
            d2 = d
    return math.sqrt(d1), math.sqrt(d2)


# ------------------------------------------------------------ palettes
# Perpetual dusk: cold plum-charcoal shadow, black sand, basalt brown,
# copper-dusted ash, pale ash highlights. Warm light, cold shadow.

SCORCH_RAMP = [
    (0.00, (23, 19, 27)),    # cold black-plum shadow
    (0.30, (40, 35, 38)),    # black sand
    (0.52, (60, 52, 48)),    # basalt brown-grey
    (0.72, (84, 72, 62)),    # copper-dusted ash
    (0.90, (108, 96, 86)),   # pale ash
    (1.00, (124, 110, 98)),
]
SCORCH_B_RAMP = [            # B: ash-drift variant, a touch cooler/paler
    (0.00, (25, 21, 29)),
    (0.30, (43, 38, 41)),
    (0.52, (63, 56, 52)),
    (0.72, (87, 77, 68)),
    (0.90, (111, 101, 92)),
    (1.00, (127, 114, 104)),
]
RUIN_RAMP = [                # basalt flagstone, cooler than scorched
    (0.00, (29, 29, 37)),
    (0.32, (50, 48, 55)),
    (0.58, (72, 68, 71)),
    (0.82, (97, 90, 85)),
    (1.00, (121, 110, 98)),  # ash + copper dust on worn stone
]
COLD_SHADOW = (36, 41, 58)   # dusk blue-grey
EMBER = (255, 116, 36)
EMBER_HOT = (255, 196, 96)


# -------------------------------------------------------------- painting

def paint_base(seed, stops, plate_n, crack_w, ember_in_cracks,
               cold_amount, streak_amount):
    """Tileable fbm base + Voronoi plate cracks at supersample size."""
    rng = random.Random(seed)
    drift = [(make_grid(rng, 2, 2), 1.0), (make_grid(rng, 4, 4), 0.55),
             (make_grid(rng, 8, 8), 0.28)]
    mottle = [(make_grid(rng, 8, 8), 1.0), (make_grid(rng, 16, 16), 0.5),
              (make_grid(rng, 32, 32), 0.22)]
    # wind streaks: slow across x, fast down y -> horizontal ash drift
    streak = [(make_grid(rng, 3, 14), 1.0), (make_grid(rng, 6, 28), 0.45)]
    cold = [(make_grid(rng, 2, 2), 1.0), (make_grid(rng, 4, 4), 0.5)]
    ember_n = [(make_grid(rng, 3, 3), 1.0), (make_grid(rng, 6, 6), 0.5)]
    pts = voronoi_points(rng, plate_n)

    img = Image.new("RGB", (SS, SS))
    px = img.load()
    for y in range(SS):
        v = y / SS
        for x in range(SS):
            u = x / SS
            t = (fbm(drift, u, v) * 0.62
                 + fbm(mottle, u, v) * 0.38)
            t += (fbm(streak, u, v) - 0.5) * streak_amount
            t = 0.5 + (t - 0.5) * 1.22          # widen the value range
            r, g, b = ramp(stops, t)

            # cold dusk shadow pools where the cold field is low
            cf = smoothstep(0.55, 0.25, fbm(cold, u, v)) * cold_amount
            r += (COLD_SHADOW[0] - r) * cf
            g += (COLD_SHADOW[1] - g) * cf
            b += (COLD_SHADOW[2] - b) * cf

            # plates: domed (lighter centre), dark crack at the joint
            d1, d2 = voronoi_dists(pts, x, y)
            edge = d2 - d1
            dome = 0.93 + 0.10 * smoothstep(SS / plate_n * 0.55, 0.0, d1)
            r, g, b = r * dome, g * dome, b * dome
            crack = smoothstep(crack_w, crack_w * 0.25, edge)
            if crack > 0:
                # ember glow breathing inside some crack stretches
                glow = 0.0
                if ember_in_cracks:
                    glow = smoothstep(0.68, 0.86, fbm(ember_n, u, v))
                cr = 17 + EMBER[0] * 0.34 * glow
                cg = 14 + EMBER[1] * 0.26 * glow
                cb = 17 + EMBER[2] * 0.18 * glow
                f = crack * 0.74
                r += (cr - r) * f
                g += (cg - g) * f
                b += (cb - b) * f
                # warm spill just outside glowing cracks
                spill = smoothstep(crack_w * 3.2, crack_w, edge) * glow
                r += EMBER[0] * 0.08 * spill
                g += EMBER[1] * 0.05 * spill
            px[x, y] = (int(max(0, min(255, r))),
                        int(max(0, min(255, g))),
                        int(max(0, min(255, b))))
    return img


def wrapped(draw_fn):
    """Run a draw callback at 9 toroidal offsets (seamless repeats)."""
    for oy in (-SS, 0, SS):
        for ox in (-SS, 0, SS):
            draw_fn(ox, oy)


def brush_dabs(img, seed, dabs):
    """Soft painterly dabs: ash drifts, copper dust, cold shadow."""
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for _ in range(dabs):
        kind = rng.random()
        if kind < 0.45:
            col = (138, 124, 108)      # pale ash drift
        elif kind < 0.72:
            col = (138, 82, 46)        # copper dust
        elif kind < 0.88:
            col = (52, 58, 80)         # cold dusk shadow
        else:
            col = (16, 13, 18)         # soot / scorch pool
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        rx = rng.uniform(22, 64)
        ry = rx * rng.uniform(0.28, 0.55)   # wind-flattened
        alpha = rng.randint(10, 27)
        wrapped(lambda ox, oy, cx=cx, cy=cy, rx=rx, ry=ry,
                col=col, alpha=alpha:
                d.ellipse([cx - rx + ox, cy - ry + oy,
                           cx + rx + ox, cy + ry + oy],
                          fill=col + (alpha,)))
    overlay = overlay.filter(ImageFilter.GaussianBlur(7))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def basalt_shards(img, seed, count, pale_joints=False):
    """Angular basalt shards / pebbles with a lit top edge + soft shadow."""
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for _ in range(count):
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        r = rng.uniform(7, 17)
        n = rng.randint(5, 7)
        ang0 = rng.uniform(0, math.tau)
        poly = []
        for i in range(n):
            a = ang0 + i * math.tau / n + rng.uniform(-0.25, 0.25)
            rr = r * rng.uniform(0.65, 1.05)
            poly.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr * 0.78))
        tone = rng.randint(66, 96)
        fill = (tone, tone - 6, tone - 12, 235)
        if pale_joints:
            fill = (tone, tone - 3, tone - 2, 235)
        def draw_one(ox, oy, poly=poly, fill=fill, cx=cx, cy=cy, r=r):
            d.ellipse([cx - r + ox, cy - r * 0.5 + 4 + oy,
                       cx + r + ox, cy + r * 0.62 + 4 + oy],
                      fill=(8, 6, 10, 110))                     # contact shadow
            d.polygon([(x + ox, y + oy) for x, y in poly], fill=fill)
            top = sorted(poly, key=lambda p: p[1])[:3]           # lit top edge
            d.line([(x + ox, y + oy) for x, y in
                    sorted(top, key=lambda p: p[0])],
                   fill=(196, 168, 132, 105), width=3)
            d.ellipse([cx - r * 0.4 + ox, cy - r * 0.42 + oy,
                       cx + r * 0.25 + ox, cy - r * 0.05 + oy],
                      fill=(235, 220, 196, 46))                  # ash sheen
        wrapped(draw_one)
    overlay = overlay.filter(ImageFilter.GaussianBlur(1.4))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def ember_flecks(img, seed, count):
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for _ in range(count):
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        r = rng.uniform(1.8, 3.2)
        def draw_one(ox, oy, cx=cx, cy=cy, r=r):
            d.ellipse([cx - r * 3.4 + ox, cy - r * 3.4 + oy,
                       cx + r * 3.4 + ox, cy + r * 3.4 + oy],
                      fill=EMBER + (36,))                        # halo
            d.ellipse([cx - r + ox, cy - r + oy,
                       cx + r + ox, cy + r + oy],
                      fill=EMBER + (225,))                       # body
            d.ellipse([cx - r * 0.42 + ox, cy - r * 0.42 + oy,
                       cx + r * 0.42 + ox, cy + r * 0.42 + oy],
                      fill=EMBER_HOT + (255,))                   # hot core
        wrapped(draw_one)
    overlay = overlay.filter(ImageFilter.GaussianBlur(1.1))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def ash_settle(img, seed):
    """Pale ash settled in joints + a faint worn sheen (ruined stone)."""
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for _ in range(26):
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        rx, ry = rng.uniform(14, 40), rng.uniform(4, 10)
        wrapped(lambda ox, oy, cx=cx, cy=cy, rx=rx, ry=ry:
                d.ellipse([cx - rx + ox, cy - ry + oy,
                           cx + rx + ox, cy + ry + oy],
                          fill=(168, 152, 130, rng.randint(12, 30))))
    overlay = overlay.filter(ImageFilter.GaussianBlur(5))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def finish(img, target_lum):
    """Downscale to 32, gentle sharpen, match mean luminance exactly.

    Matching A/B means is what stops the alternating ground reading as
    a checkerboard; the target keeps the ground readable at dusk
    without competing with the hero.
    """
    small = img.resize((FINAL, FINAL), Image.LANCZOS)
    small = small.filter(ImageFilter.UnsharpMask(radius=1, percent=42,
                                                 threshold=2))
    px = list(small.getdata())
    mean = sum(0.2126 * r + 0.7152 * g + 0.0722 * b for r, g, b in px) / len(px)
    f = target_lum / mean
    small.putdata([tuple(max(0, min(255, int(round(c * f))))
                         for c in pixel) for pixel in px])
    return small.convert("RGBA")


def make_tiles():
    # A: black-sand plates, ember breathing in the cracks
    a = paint_base(seed=5101, stops=SCORCH_RAMP, plate_n=3, crack_w=5.5,
                   ember_in_cracks=True, cold_amount=0.34, streak_amount=0.20)
    a = brush_dabs(a, seed=5102, dabs=64)
    a = basalt_shards(a, seed=5103, count=5)
    a = ember_flecks(a, seed=5104, count=5)

    # B: ash-drift variant -- more wind streaks, fewer embers, same value
    b = paint_base(seed=5201, stops=SCORCH_B_RAMP, plate_n=3, crack_w=5.0,
                   ember_in_cracks=True, cold_amount=0.28, streak_amount=0.34)
    b = brush_dabs(b, seed=5202, dabs=78)
    b = basalt_shards(b, seed=5203, count=4)
    b = ember_flecks(b, seed=5204, count=3)

    # Ruined stone: larger basalt flagstones, ash in the joints, copper
    # dust, almost no ember (it is a path / ruin floor, not lava).
    r = paint_base(seed=5301, stops=RUIN_RAMP, plate_n=2, crack_w=7.5,
                   ember_in_cracks=False, cold_amount=0.22, streak_amount=0.08)
    r = brush_dabs(r, seed=5302, dabs=44)
    r = ash_settle(r, seed=5303)
    r = basalt_shards(r, seed=5304, count=4, pale_joints=True)
    r = ember_flecks(r, seed=5305, count=1)

    return {
        TILES[0]: finish(a, target_lum=50.0),
        TILES[1]: finish(b, target_lum=50.0),
        TILES[2]: finish(r, target_lum=58.0),
    }


# ----------------------------------------------------------- contact sheet

def load_font(size):
    for path in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
                 "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def contact_sheet(new_tiles):
    """Before / after at x8 (nearest = true pixels) + tiled field."""
    labels = ["scorched A", "scorched B", "ruined stone"]
    cell = 256
    pad = 16
    head = 34
    field_h = 384
    W = pad + 3 * (cell + pad)
    H = head + 2 * (cell + head) + head + field_h + pad
    sheet = Image.new("RGB", (W, H), (18, 16, 22))
    d = ImageDraw.Draw(sheet)
    font = load_font(20)
    small_font = load_font(15)

    def row(y, title, imgs):
        d.text((pad, y), title, fill=(232, 214, 180), font=font)
        y += head
        for i, (im, lab) in enumerate(zip(imgs, labels)):
            x = pad + i * (cell + pad)
            sheet.paste(im.convert("RGB").resize((cell, cell),
                                                 Image.NEAREST), (x, y))
            d.rectangle([x, y, x + cell - 1, y + cell - 1],
                        outline=(90, 80, 70))
            d.text((x + 4, y + cell - 22), lab, fill=(255, 240, 214),
                   font=small_font)
        return y + cell + pad

    before = [Image.open(os.path.join(BEFORE, name)) for name in TILES]
    after = [new_tiles[name] for name in TILES]
    y = row(pad, "BEFORE  (32x32, shown x8 nearest)", before)
    y = row(y, "AFTER  Yasmina V05 ground  (32x32, shown x8 nearest)", after)

    # Tiled field at in-game footprint: A/B checker 64px tiles, ruined
    # stone path row across, linear filtering like the ground sprites.
    d.text((pad, y), "TILED FIELD  A/B checker + ruined-stone path (game scale x2)",
           fill=(232, 214, 180), font=font)
    y += head
    field = Image.new("RGB", (W - 2 * pad, field_h), (0, 0, 0))
    a64 = after[0].convert("RGB").resize((64, 64), Image.BILINEAR)
    b64 = after[1].convert("RGB").resize((64, 64), Image.BILINEAR)
    r64 = after[2].convert("RGB").resize((64, 64), Image.BILINEAR)
    for ty in range(0, field_h, 64):
        for tx in range(0, field.width, 64):
            tile = a64 if ((tx // 64 + ty // 64) % 2 == 0) else b64
            field.paste(tile, (tx, ty))
    for tx in range(0, field.width, 64):   # path row, as in V02 valley
        field.paste(r64, (tx, 64 * 2))
    sheet.paste(field, (pad, y))
    d.rectangle([pad, y, pad + field.width - 1, y + field_h - 1],
                outline=(90, 80, 70))
    out = os.path.join(SHOTS, "yasmina-sheet.png")
    sheet.save(out)
    return out


def main():
    os.makedirs(BEFORE, exist_ok=True)
    for name in TILES:
        src = os.path.join(SPRITES, name)
        dst = os.path.join(BEFORE, name)
        if not os.path.exists(dst):        # keep the true original forever
            shutil.copy2(src, dst)
            print("backup:", dst)
        else:
            print("backup exists, kept:", dst)

    tiles = make_tiles()
    for name, img in tiles.items():
        assert img.size == (FINAL, FINAL), (name, img.size)
        img.save(os.path.join(SPRITES, name))
        px = list(img.convert("RGB").getdata())
        mean = tuple(round(sum(c[i] for c in px) / len(px), 1)
                     for i in range(3))
        lum = round(sum(0.2126 * r + 0.7152 * g + 0.0722 * b
                        for r, g, b in px) / len(px), 1)
        print(f"wrote {name} {img.size} meanRGB={mean} lum={lum}")

    print("sheet:", contact_sheet(tiles))


if __name__ == "__main__":
    main()

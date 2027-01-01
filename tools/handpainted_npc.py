#!/usr/bin/env python3
"""Hand-painted-looking repaint for Beyond the Veil NPC + mount sprites.

Slice ONLY: game/assets/sprites/btv_npc_*.png and btv_mount_*.png
Method (generative-painting skill, dark-fantasy gouache):
  geometry preserved exactly (dimensions + alpha byte-for-byte, anchors);
  only the material layer is repainted:
  - dusk value lift + saturation so figures separate from dark ground
  - 3-5 translucent glazes: warm light glaze (upper right), cool shadow
    glaze (lower left), irregular blotch fields (bleed, not vector edges)
  - directional brush strokes following form (vertical cloak folds for
    NPCs, horizontal for mounts), shadow hatching, dry-brush on lit edge
  - thick-thin wobbling ink contour inside the silhouette, broken where
    light hits hardest; per-file seed = line boil between idle frames
  - rim light inside the lit edge: ember/copper, or the sprite's own
    flame-class aura colour where a saturated class hint is present
  - flame-class hints (flat saturated bar/shield/arc overlays on town
    NPCs) keep their hue but gain glaze variation, dabs and an ink edge
    so they read as painted seals, not flat UI shapes
  - fine ash grain + sparse pointillist ember/ash dabs
  - ground-contact occlusion at the feet
Deterministic: seed from filename. Always repaints FROM the backup in
backups/pre-handpainted-20270101/npc/ so re-runs never compound.
"""
import argparse, glob, hashlib, math, os, shutil, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game/assets/sprites")
BACKUP = os.path.join(ROOT, "backups/pre-handpainted-20270101/npc")
SHOTS = os.path.join(ROOT, "shots-handpainted")
PATTERNS = ["btv_npc_*.png", "btv_mount_*.png"]


def slice_files():
    out = []
    for p in PATTERNS:
        out += glob.glob(os.path.join(SPRITES, p))
    return sorted(out)


def ensure_backup(files):
    os.makedirs(BACKUP, exist_ok=True)
    for f in files:
        dst = os.path.join(BACKUP, os.path.basename(f))
        if not os.path.exists(dst):
            shutil.copy2(f, dst)


def seed_for(name):
    return int(hashlib.md5(name.encode()).hexdigest()[:8], 16)


def blotch(rng, w, h, cells_x, cells_y):
    """Irregular low-frequency field in [-1,1] (glaze bleed)."""
    small = rng.random((cells_y, cells_x)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize(
        (w, h), Image.BICUBIC)
    return (np.asarray(im, dtype=np.float32) / 127.5) - 1.0


def erode(mask, px):
    im = Image.fromarray((mask * 255).astype(np.uint8))
    for _ in range(px):
        im = im.filter(ImageFilter.MinFilter(3))
    return np.asarray(im) > 127


def dilate(mask, px):
    im = Image.fromarray((mask * 255).astype(np.uint8))
    for _ in range(px):
        im = im.filter(ImageFilter.MaxFilter(3))
    return np.asarray(im) > 127


def repaint(src_path):
    name = os.path.basename(src_path)
    rng = np.random.default_rng(seed_for(name))
    im = Image.open(src_path).convert("RGBA")
    w, h = im.size
    arr = np.asarray(im).astype(np.float32)
    rgb0, alpha = arr[:, :, :3].copy(), arr[:, :, 3].copy()
    opaque = alpha > 200
    solid = alpha > 40
    scale = h / 192.0  # mark scale relative to the 128x192 master size
    is_mount = "_mount_" in name

    # --- flame-class aura colour detection (saturated flat hints) ---
    hsv = np.asarray(im.convert("RGB").convert("HSV")).astype(np.float32)
    sat_mask = (hsv[:, :, 1] > 135) & (hsv[:, :, 2] > 85) & opaque
    aura = None
    if sat_mask.sum() > max(60, opaque.sum() * 0.004):
        # dominant saturated colour = class hint colour
        aura = np.median(rgb0[sat_mask], axis=0)
        # normalise toward a luminous version for rim/glaze use
        aura = np.clip(aura * 1.15 + 18, 0, 255)
    rim_colour = aura if aura is not None else np.array([255.0, 168.0, 92.0])

    rgb = rgb0.copy()

    # --- 1. dusk value design: lift shadows, gentle gamma, saturation ---
    mean_lum = rgb0[opaque].mean() / 255.0 if opaque.any() else 0.2
    # dark painterly masters lift hard; already-bright flat legacy frames barely
    gamma = float(np.clip(0.80 + max(0.0, mean_lum - 0.20) * 0.85, 0.80, 0.97))
    if is_mount and scale >= 0.6:
        gamma -= 0.04  # mounts sit small/dark in frame: extra dusk lift
    haze = float(np.clip(0.065 - max(0.0, mean_lum - 0.20) * 0.22, 0.012, 0.065))
    x = rgb / 255.0
    x = np.power(x, gamma)                      # shadow lift
    x = x * (1 - haze) + haze * (1.0 - x)       # dusk haze floor, no washout
    rgb = x * 255.0
    grey = rgb.mean(axis=2, keepdims=True)
    rgb = grey + (rgb - grey) * (1.26 if scale < 0.5 else 1.14)  # saturation
    rgb *= np.array([1.045, 0.995, 0.94])       # warm dusk key

    # --- 2. layered glazes (irregular fields, directional light UR) ---
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    light = (xx / max(w - 1, 1)) * 0.62 + (1.0 - yy / max(h - 1, 1)) * 0.38
    b1 = blotch(rng, w, h, 7, 10)               # large wash variation
    b2 = blotch(rng, w, h, 14, 20)             # scumble variation
    lum = rgb.mean(axis=2) / 255.0
    # shadow glaze: cool violet-brown, stronger low-left + in darks
    sh = np.clip((1.0 - light) * 0.75 + b1 * 0.28, 0, 1) * (1.0 - lum * 0.55)
    rgb = rgb * (1.0 - sh[:, :, None] * 0.20)
    rgb += (np.array([38.0, 30.0, 58.0]) - rgb) * (sh[:, :, None] * 0.10)
    # mid-tone scumble glaze
    rgb *= (1.0 + b2[:, :, None] * 0.055)
    # highlight glaze: warm ember/copper on lit mid-high tones
    hi = np.clip(light - 0.35, 0, 1) * np.clip(lum - 0.12, 0, 1)
    hi = hi * (0.75 + 0.45 * np.clip(b1, 0, 1))
    rgb += (np.array([255.0, 186.0, 112.0]) - rgb) * (hi[:, :, None] * 0.20)
    # aura glaze: faint class-colour wash on the shadow side
    if aura is not None:
        ag = np.clip(1.0 - light, 0, 1) * 0.05
        rgb += (aura[None, None, :] - rgb) * ag[:, :, None]

    # flame-class hint surface: keep hue, break flatness with glaze steps
    if aura is not None and sat_mask.any():
        var = 0.98 + 0.34 * (0.5 + 0.5 * b2) + 0.14 * light
        rgb[sat_mask] = np.clip(rgb[sat_mask] * var[sat_mask][:, None], 0, 255)
        # inner glow step: brighter core where hint is thick
        if scale >= 0.6:  # luminous core only on master-size hint shapes
            core = erode(sat_mask, max(2, round(4 * scale)))
            rgb[core] += (np.clip(aura * 1.30 + 34, 0, 255) - rgb[core]) * 0.45

    # --- 3. brush strokes (directional, sampled from local colour) ---
    base = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    ys, xs = np.nonzero(opaque)
    if len(xs):
        n_strokes = int(np.clip(opaque.sum() / 42, 90, 2600))
        base_arr = np.asarray(base).astype(np.float32)
        for i in range(n_strokes):
            j = rng.integers(0, len(xs))
            px, py = int(xs[j]), int(ys[j])
            lit = light[py, px]
            kind = rng.random()
            if kind < 0.42:      # shadow hatching, biased low-left
                if rng.random() < lit * 0.75:
                    continue
                f, a = rng.uniform(0.55, 0.82), rng.uniform(26, 52)
                col = base_arr[py, px] * f + np.array([16, 12, 26]) * (1 - f)
            elif kind < 0.78:    # mid scumble, slight value shift
                f, a = rng.uniform(0.88, 1.16), rng.uniform(20, 42)
                col = base_arr[py, px] * f
            else:                # dry-brush highlight, biased lit side
                if rng.random() < (1 - lit) * 0.7:
                    continue
                f, a = rng.uniform(1.18, 1.45), rng.uniform(24, 48)
                col = base_arr[py, px] * f + np.array([46, 30, 12])
            if aura is not None and sat_mask[py, px]:  # hint hue family
                col = col * 0.45 + aura * rng.uniform(0.35, 0.75)
            length = rng.uniform(6, 17) * max(scale, 0.34)
            if is_mount:
                ang = rng.normal(0, 0.30) + (0.5 if rng.random() < 0.18 else 0)
            else:
                ang = math.pi / 2 + rng.normal(0, 0.34)  # cloak-fold vertical
                if rng.random() < 0.16:
                    ang += rng.choice([-0.8, 0.8])
            dx, dy = math.cos(ang) * length / 2, math.sin(ang) * length / 2
            width = max(1, round(rng.uniform(1.0, 2.6) * max(scale, 0.4)))
            d.line([px - dx, py - dy, px + dx, py + dy],
                   fill=tuple(np.clip(col, 0, 255).astype(int)) + (int(a),),
                   width=width)
        # pointillist dabs: ash (pale) + ember/aura sparks, sparse
        n_dabs = int(np.clip(opaque.sum() / 260, 24, 420))
        for _ in range(n_dabs):
            j = rng.integers(0, len(xs))
            px, py = int(xs[j]), int(ys[j])
            r = rng.uniform(0.6, 1.7) * max(scale, 0.4)
            if rng.random() < 0.42:
                col = rim_colour * rng.uniform(0.8, 1.1)
                a = rng.uniform(45, 110)
            else:
                col = np.array([214, 196, 172]) * rng.uniform(0.7, 1.0)
                a = rng.uniform(22, 55)
            d.ellipse([px - r, py - r, px + r, py + r],
                      fill=tuple(np.clip(col, 0, 255).astype(int)) + (int(a),))
        if aura is not None and sat_mask.sum() > 40:
            hy, hx = np.nonzero(sat_mask)
            for _ in range(int(np.clip(sat_mask.sum() / 16, 30, 500))):
                j = rng.integers(0, len(hx)); px, py = int(hx[j]), int(hy[j])
                f = rng.uniform(0.55, 1.45)
                col = np.clip(aura * f + (30 if f > 1.1 else 0), 0, 255)
                length = rng.uniform(5, 13) * max(scale, 0.34)
                ang = math.pi / 2 + rng.normal(0, 0.7)
                dx, dy = math.cos(ang) * length / 2, math.sin(ang) * length / 2
                d.line([px - dx, py - dy, px + dx, py + dy],
                       fill=tuple(col.astype(int)) + (int(rng.uniform(35, 80) * (0.55 if scale < 0.5 else 1.0)),),
                       width=max(1, round(rng.uniform(1.0, 2.2) * max(scale, 0.4))))
    ov = np.asarray(overlay).astype(np.float32)
    oa = (ov[:, :, 3:4] / 255.0) * solid[:, :, None]
    rgb = rgb * (1 - oa) + ov[:, :, :3] * oa

    # --- 4. ink contour (inside silhouette, thick-thin, broken at light) ---
    band1 = solid & ~erode(solid, 1)
    band2 = erode(solid, 1) & ~erode(solid, max(2, round(3 * scale)))
    boil = blotch(rng, w, h, 18, 26)  # per-frame wobble field
    ink = np.array([24.0, 17.0, 24.0])
    # contour weaker where the lit edge is (upper right), stronger low-left
    w1 = np.clip(0.88 - light * 0.38 + boil * 0.16, 0.30, 0.92)
    if scale < 0.5:
        w1 *= 0.72                      # tiny frames: don't eat the figure
    rgb[band1] = rgb[band1] * (1 - w1[band1][:, None]) + ink * w1[band1][:, None]
    w2 = w1 * 0.42
    rgb[band2] = rgb[band2] * (1 - w2[band2][:, None]) + ink * w2[band2][:, None]
    # ink edge around flame-class hint shapes (painted seal outline)
    if aura is not None and sat_mask.any():
        hint_edge = dilate(sat_mask, 1) & ~erode(sat_mask, 1) & opaque
        rgb[hint_edge] = rgb[hint_edge] * 0.45 + ink * 0.55

    # --- 5. rim light just inside the lit edge ---
    inner = erode(solid, 1) & ~erode(solid, max(2, round(3 * scale)))
    # lit-edge test: outside neighbour toward upper-right
    shifted = np.zeros_like(solid)
    shifted[1:, :-1] = solid[:-1, 1:] if w > 1 and h > 1 else solid
    rim_mask = inner & ~shifted
    rim_w = np.clip(0.40 + boil * 0.16, 0.18, 0.58)
    if scale < 0.5:
        rim_w *= 0.8
    rgb[rim_mask] += (rim_colour - rgb[rim_mask]) * rim_w[rim_mask][:, None]

    # --- 6. ground-contact occlusion + ash grain ---
    if opaque.any():
        rows = np.nonzero(opaque.any(axis=1))[0]
        y0, y1 = rows.min(), rows.max()
        foot = np.clip((yy - (y1 - 0.13 * (y1 - y0))) / max(0.13 * (y1 - y0), 1), 0, 1)
        rgb *= (1.0 - foot[:, :, None] * 0.13 * opaque[:, :, None])
    grain = rng.normal(0, 6.5, (h, w, 1)).astype(np.float32)
    rgb = rgb + grain * solid[:, :, None]

    out = np.empty((h, w, 4), dtype=np.uint8)
    out[:, :, :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    out[:, :, 3] = alpha.astype(np.uint8)          # alpha byte-exact
    out[alpha == 0, :3] = rgb0[alpha == 0].astype(np.uint8)  # no fringe shift
    return Image.fromarray(out, "RGBA")


SAMPLE = [
    "btv_npc_barbur_idle_v04.png", "btv_npc_hajar_idle_v04.png",
    "btv_npc_qatir_idle_v04.png", "btv_npc_qatir_idle_v05.png",
    "btv_npc_rasif_idle_v04.png", "btv_npc_salama_idle_v04.png",
    "btv_npc_shuaa_idle_v04.png",
    "btv_mount_ash_horse_idle_v04.png", "btv_mount_bone_camel_idle_v04.png",
    "btv_mount_iron_wolf_idle_v04.png", "btv_mount_marsh_frog_idle_v04.png",
    "btv_npc_town_balcony_outpost_0_idle_v04.png",
    "btv_npc_town_balcony_outpost_guard_0_idle_v04.png",
    "btv_npc_town_lantern_town_0_idle_v04.png",
    "btv_npc_town_lantern_town_guard_0_idle_v04.png",
    "btv_npc_town_mine_village_0_idle_v04.png",
    "btv_npc_town_mine_village_guard_0_idle_v04.png",
    "btv_npc_town_reed_port_0_idle_v04.png",
    "btv_npc_town_reed_port_guard_0_idle_v04.png",
    "btv_npc_town_salt_market_0_idle_v04.png",
    "btv_npc_town_salt_market_guard_0_idle_v04.png",
    "btv_npc_town_tide_town_0_idle_v04.png",
    "btv_npc_town_tide_town_guard_0_idle_v04.png",
    "btv_npc_town_well_town_0_idle_v04.png",
    "btv_npc_town_well_town_guard_0_idle_v04.png",
    # small / legacy sizes + a move frame, shown enlarged (nearest) below
    "btv_npc_barbur_idle_v01.png", "btv_npc_barbur_idle_v02.png",
    "btv_mount_ash_horse_idle_v02.png", "btv_mount_iron_wolf_move_1_v04.png",
]


def contact_sheet(src_dir, out_path, names=SAMPLE):
    os.makedirs(SHOTS, exist_ok=True)
    cols, cw, ch = 7, 150, 220
    rows = math.ceil(len(names) / cols)
    sheet = Image.new("RGB", (cols * cw, rows * ch), (38, 32, 44))
    d = ImageDraw.Draw(sheet)
    for i, name in enumerate(names):
        im = Image.open(os.path.join(src_dir, name)).convert("RGBA")
        if max(im.size) < 100:  # enlarge small frames for inspection
            k = max(1, 128 // max(im.size))
            im = im.resize((im.width * k, im.height * k), Image.NEAREST)
        im.thumbnail((cw - 10, ch - 30))
        x, y = (i % cols) * cw, (i // cols) * ch
        d.rectangle([x + 2, y + 2, x + cw - 3, y + ch - 3],
                    fill=(52, 42, 58), outline=(90, 75, 95))
        sheet.paste(im, (x + (cw - im.width) // 2, y + 4), im)
        d.text((x + 4, y + ch - 22), name[4:-4][:26], fill=(230, 220, 200))
    sheet.save(out_path, quality=88)
    return out_path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--all", action="store_true", help="repaint every slice file")
    ap.add_argument("--only", nargs="*", help="repaint named files only")
    ap.add_argument("--sheets", action="store_true", help="write before/after sheets")
    args = ap.parse_args()

    files = slice_files()
    ensure_backup(files)
    if args.sheets:
        print(contact_sheet(BACKUP, os.path.join(SHOTS, "npc-before.jpg")))
        print(contact_sheet(SPRITES, os.path.join(SHOTS, "npc-after.jpg")))
    targets = files if args.all else [
        os.path.join(SPRITES, n) for n in (args.only or [])]
    done = 0
    for f in targets:
        name = os.path.basename(f)
        src = os.path.join(BACKUP, name)
        before = Image.open(src)
        out = repaint(src)
        assert out.size == before.size, name
        assert np.array_equal(np.asarray(out)[:, :, 3],
                              np.asarray(before.convert("RGBA"))[:, :, 3]), name
        out.save(f)
        done += 1
    if targets:
        print(f"repainted {done}/{len(files)} slice files")
    if not (args.all or args.only or args.sheets):
        print(f"slice: {len(files)} files; use --all / --only / --sheets")


if __name__ == "__main__":
    main()

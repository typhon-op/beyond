#!/usr/bin/env python3
"""Zineb — hand-painted-looking material pass for UI / launcher / preview slice.

Beyond the Veil. Geometry is provably preserved: same path, same dimensions,
alpha channel copied byte-for-byte. Only the material (paint) layer changes.

Treatments
  portrait : full painted treatment (gouache planes, layered warm/cool glazes,
             directional brush strokes sampled from the source colour, broken
             ink contour, split-tone shadows/highlights, ash grain, speckle)
  parchment: painted UI-frame treatment (glazes + grain + strengthened ink
             lines; strokes kept light so map linework stays readable)
  identity : TYPHON logo / boot splash / launcher — identity LOCKED
             (Lucas: "Keep Typhon"). Subtle glaze + fine grain only.
             No redesign, no text change, no game name added.
  preview  : contact-sheet previews — legibility-safe subtle glaze/grain only.
             These are review sheets, not runtime art; regenerate after the
             source sprites land (see docs/handpainted-review-zineb.md).

Deterministic: seed = crc32(relative path), so re-runs from the backup are
reproducible and diffable. Honest label: hand-painted-*looking*, code-painted.

Usage (from graphic-design-office/):
  python3 tools/handpainted_zineb_ui.py backup     # copy slice -> backup dir
  python3 tools/handpainted_zineb_ui.py contact-before
  python3 tools/handpainted_zineb_ui.py apply      # paint in place (from backup if present)
  python3 tools/handpainted_zineb_ui.py contact-after
  python3 tools/handpainted_zineb_ui.py verify     # dims + alpha vs backup
"""
import argparse
import glob
import hashlib
import os
import shutil
import sys
import zlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BACKUP = os.path.join(ROOT, "backups/pre-handpainted-20270101/zineb")
SHOTS = os.path.join(ROOT, "shots-handpainted")

SLICE_GLOBS = [
    "game/assets/ui/*.png",
    "game/assets/sprites/btv_launcher_*.png",
    "game/assets/sprites/btv_media_*.png",
    "game/assets/sprites/btv_sheet_*.png",
    "game/assets/sprites/btv_preview_*.png",
]


def slice_files():
    out = []
    for g in SLICE_GLOBS:
        out += glob.glob(os.path.join(ROOT, g))
    return sorted(os.path.relpath(p, ROOT) for p in out)


def classify(rel):
    name = os.path.basename(rel)
    if name.startswith("portrait_"):
        return "portrait"
    if name.startswith("minimap_"):
        return "parchment"
    if name.startswith("btv_preview_") or name.startswith("btv_sheet_") or name.startswith("btv_media_"):
        return "preview"
    # typhon_logo_anim, btv_boot_splash, btv_launcher_* : identity locked
    return "identity"


# ---------------------------------------------------------------- paint utils
def lowfreq_noise(rng, w, h, cells):
    """Smooth blotchy field in [-1, 1] — glaze pooling, never vector-sharp."""
    small = rng.uniform(-1.0, 1.0, (max(2, cells), max(2, max(2, int(cells * w / max(h, 1)))))).astype(np.float32)
    im = Image.fromarray(((small + 1) * 127.5).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return (np.asarray(im).astype(np.float32) / 127.5 - 1.0)


def grain(rng, w, h, amp):
    """Ash-tooth grain, correlated over ~2px cells.

    Per-pixel white noise reads as TV static AND destroys PNG compression
    (first pass: slice +216% bytes, previews 6.4x). 2px-correlated grain
    reads as paper tooth at phone size and compresses far better.
    """
    small = rng.normal(0.0, amp * 1.7, (max(2, h // 2), max(2, w // 2))).astype(np.float32)
    im = Image.fromarray(small, mode="F").resize((w, h), Image.BICUBIC)
    return np.asarray(im).astype(np.float32)[..., None]


def split_tone(rgb, shadow_rgb, high_rgb, strength):
    """Push shadows toward deep violet-brown, highlights toward ember amber."""
    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]) / 255.0
    sh = np.clip(1.0 - lum * 2.2, 0, 1)[..., None] ** 1.5
    hi = np.clip(lum * 2.2 - 1.2, 0, 1)[..., None] ** 1.5
    rgb = rgb * (1 - strength * sh) + np.array(shadow_rgb, np.float32) * (strength * sh)
    rgb = rgb * (1 - strength * 0.7 * hi) + np.array(high_rgb, np.float32) * (strength * 0.7 * hi)
    return rgb


def posterize_blend(rgb, levels, blend):
    step = 255.0 / (levels - 1)
    q = np.round(rgb / step) * step
    return rgb * (1 - blend) + q * blend


def edge_mask(lum_img, thresh):
    e = lum_img.filter(ImageFilter.FIND_EDGES)
    a = np.asarray(e).astype(np.float32)
    m = np.clip((a - thresh) / (255.0 - thresh), 0, 1)
    # soften 1px so contour is a brush line, not a pixel staircase
    m_img = Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7))
    return np.asarray(m_img).astype(np.float32) / 255.0


def brush_strokes(base_rgb, alpha, rng, count, len_range, width_range, a_range):
    """Directional strokes coloured from the source at each stroke's centre.

    Direction follows the local luminance gradient tangent (form-following),
    with hand jitter. Drawn on an overlay, composited at low alpha, clipped
    to the original alpha footprint by the caller.
    """
    h, w = alpha.shape
    lum = (0.299 * base_rgb[..., 0] + 0.587 * base_rgb[..., 1] + 0.114 * base_rgb[..., 2])
    gy, gx = np.gradient(lum)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    placed = 0
    tries = 0
    while placed < count and tries < count * 6:
        tries += 1
        x = int(rng.integers(0, w)); y = int(rng.integers(0, h))
        if alpha[y, x] < 24:
            continue
        # tangent to gradient = along the form; flat areas get a house diagonal
        ang = np.arctan2(gy[y, x], gx[y, x]) + np.pi / 2
        if abs(gx[y, x]) + abs(gy[y, x]) < 2.0:
            ang = -0.6
        ang += rng.normal(0, 0.35)
        ln = rng.uniform(*len_range)
        dx, dy = np.cos(ang) * ln / 2, np.sin(ang) * ln / 2
        col = base_rgb[y, x].astype(np.float32)
        # dry-brush value jitter: strokes read as paint, not as a filter
        col = np.clip(col * rng.uniform(0.74, 1.32) + rng.normal(0, 7, 3), 0, 255)
        a = int(rng.uniform(*a_range))
        wd = max(1, int(round(rng.uniform(*width_range))))
        d.line([x - dx, y - dy, x + dx, y + dy],
               fill=(int(col[0]), int(col[1]), int(col[2]), a), width=wd)
        placed += 1
    return overlay


def speckle(rgb, alpha, rng, density, light=True):
    h, w = alpha.shape
    m = (rng.random((h, w)) < density) & (alpha > 24)
    delta = rng.uniform(12, 30) if light else -rng.uniform(12, 30)
    warm = np.array([1.0, 0.82, 0.55], np.float32) if light else np.array([0.8, 0.75, 1.0], np.float32)
    rgb[m] = np.clip(rgb[m] + delta * warm, 0, 255)
    return rgb


def vignette(rgb, strength):
    h, w = rgb.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    r = np.sqrt(((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2) / np.sqrt(2)
    f = 1.0 - strength * np.clip(r - 0.45, 0, 1) ** 2
    return rgb * f[..., None]


# ---------------------------------------------------------------- treatments
def paint_portrait(img, rng):
    w, h = img.size
    rgba = img.convert("RGBA")
    alpha = np.asarray(rgba)[..., 3].copy()
    # gouache planes: gentle median flatten + posterize blend (faces keep form)
    flat = rgba.convert("RGB").filter(ImageFilter.MedianFilter(3))
    rgb = np.asarray(flat).astype(np.float32)
    orig = np.asarray(rgba.convert("RGB")).astype(np.float32)
    rgb = rgb * 0.72 + orig * 0.28                      # keep fine detail (eyes)
    rgb = posterize_blend(rgb, levels=16, blend=0.36)
    # layered glazes: two pooling fields, warm + cool, irregular edges
    g1 = lowfreq_noise(rng, w, h, cells=7)[..., None]
    g2 = lowfreq_noise(rng, w, h, cells=13)[..., None]
    rgb *= 1.045 + 0.085 * g1 + 0.045 * g2  # glaze + slight value lift (source is dusk-dark)
    rgb[..., 0] *= 1.0 + 0.045 * g1[..., 0]             # warm pool
    rgb[..., 2] *= 1.0 - 0.05 * g2[..., 0]              # cool counter-glaze
    rgb = split_tone(rgb, (44, 32, 52), (255, 202, 138), strength=0.22)
    # saturation lift, palette family unification
    lum = (0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2])[..., None]
    rgb = lum + (rgb - lum) * 1.09
    rgb = vignette(np.clip(rgb, 0, 255), 0.16)
    base = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    # brush strokes (two passes: broad scumble, then dry-brush detail)
    scale = max(w, h) / 192.0
    for count, lr, wr, ar in [(950, (14, 34), (3.0, 5.5), (34, 66)),
                              (650, (6, 16), (1.6, 2.8), (36, 70))]:
        ov = brush_strokes(np.asarray(base.convert("RGB")).astype(np.float32), alpha, rng,
                           int(count * scale * scale), tuple(v * scale for v in lr),
                           tuple(v * scale for v in wr), ar)
        base = Image.alpha_composite(base, ov)
    rgb = np.asarray(base.convert("RGB")).astype(np.float32)
    # broken ink contour: warm near-black, broken by noise + where light is hard
    lum_img = Image.fromarray(np.clip(lum[..., 0], 0, 255).astype(np.uint8))
    em = edge_mask(lum_img, thresh=26)
    brk = 0.45 + 0.55 * np.clip(lowfreq_noise(rng, w, h, cells=16) * 0.5 + 0.5, 0, 1)
    light_break = 1.0 - 0.55 * np.clip(lum[..., 0] / 255.0 - 0.55, 0, 1) * 2
    cm = (em * brk * light_break * 0.46)[..., None]
    ink = np.array([24, 16, 20], np.float32)
    rgb = rgb * (1 - cm) + ink * cm
    # ember rim on lit edges
    rim = (em * np.clip(lum[..., 0] / 255.0 - 0.35, 0, 1) * 0.22)[..., None]
    rgb = rgb * (1 - rim) + np.array([255, 158, 84], np.float32) * rim
    # ash grain + pointillist ember/ash speckle (punctuation, not surface)
    rgb += grain(rng, w, h, 2.1)
    rgb = speckle(np.clip(rgb, 0, 255), alpha, rng, 0.0007, light=True)
    rgb = speckle(rgb, alpha, rng, 0.0005, light=False)
    out = np.dstack([np.clip(rgb, 0, 255).astype(np.uint8), alpha])
    return Image.fromarray(out, "RGBA")


def paint_parchment(img, rng):
    w, h = img.size
    rgba = img.convert("RGBA")
    alpha = np.asarray(rgba)[..., 3].copy()
    rgb = np.asarray(rgba.convert("RGB")).astype(np.float32)
    rgb = posterize_blend(rgb, levels=12, blend=0.50)
    g1 = lowfreq_noise(rng, w, h, cells=6)[..., None]
    g2 = lowfreq_noise(rng, w, h, cells=18)[..., None]
    rgb *= 1.0 + 0.085 * g1 + 0.04 * g2
    rgb = split_tone(rgb, (44, 32, 40), (255, 214, 160), strength=0.22)
    base = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    ov = brush_strokes(np.asarray(base.convert("RGB")).astype(np.float32), alpha, rng,
                       380, (8, 20), (1.6, 3.0), (16, 34))  # light: linework survives
    base = Image.alpha_composite(base, ov)
    rgb = np.asarray(base.convert("RGB")).astype(np.float32)
    lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
    em = edge_mask(Image.fromarray(np.clip(lum, 0, 255).astype(np.uint8)), thresh=30)
    cm = (em * 0.5)[..., None]  # carved/inked UI line, charcoal-woodcut family
    rgb = rgb * (1 - cm) + np.array([30, 22, 24], np.float32) * cm
    rgb += grain(rng, w, h, 0.9)
    rgb = speckle(np.clip(rgb, 0, 255), alpha, rng, 0.0012, light=False)
    out = np.dstack([np.clip(rgb, 0, 255).astype(np.uint8), alpha])
    return Image.fromarray(out, "RGBA")


def paint_subtle(img, rng, glaze=0.035, grain_amp=2.6):
    """Identity-locked / preview: glaze + fine grain only. Nothing redrawn."""
    w, h = img.size
    rgba = img.convert("RGBA")
    alpha = np.asarray(rgba)[..., 3].copy()
    rgb = np.asarray(rgba.convert("RGB")).astype(np.float32)
    g = lowfreq_noise(rng, w, h, cells=max(4, w // 220))[..., None]
    # Mask to lit/detail areas: flat near-black backgrounds stay pixel-clean.
    # (Unmasked glaze+grain over flat fields inflated PNGs up to 6.4x and
    #  dirtied the locked TYPHON identity; the paint belongs on the subject.)
    lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
    sat = rgb.max(axis=2) - rgb.min(axis=2)
    wgt = np.clip(np.maximum((lum - 16) / 72.0, (sat - 18) / 90.0), 0, 1)[..., None]
    rgb *= 1.0 + glaze * g * wgt
    rgb[..., 0] *= 1.0 + glaze * 0.35 * g[..., 0] * wgt[..., 0]
    rgb += grain(rng, w, h, grain_amp) * wgt
    out = np.dstack([np.clip(rgb, 0, 255).astype(np.uint8), alpha])
    return Image.fromarray(out, "RGBA")


TREATMENTS = {
    "portrait": paint_portrait,
    "parchment": paint_parchment,
    "identity": lambda img, rng: paint_subtle(img, rng, glaze=0.035, grain_amp=2.6),
    "preview": lambda img, rng: paint_subtle(img, rng, glaze=0.022, grain_amp=0.0),  # glaze only: grain inflated sheets 2.5x, labels must stay crisp
}


def restore_mode(out_rgba, orig):
    """Preserve dimensions + alpha; keep original mode family where lossless.

    RGB originals stay RGB (alpha was fully opaque); RGBA stay RGBA with the
    alpha channel byte-identical; palette (boot splash) becomes RGB — same
    pixels class, no alpha to preserve, avoids palette banding of the glaze.
    """
    if orig.mode == "RGB":
        return out_rgba.convert("RGB")
    if orig.mode == "P":
        return out_rgba.convert("RGB")
    return out_rgba


# ---------------------------------------------------------------- commands
def cmd_backup(_args):
    n = 0
    for rel in slice_files():
        dst = os.path.join(BACKUP, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if os.path.exists(dst):
            print(f"keep existing backup {rel}")
            continue
        shutil.copy2(os.path.join(ROOT, rel), dst)
        n += 1
    print(f"backed up {n} new files -> {os.path.relpath(BACKUP, ROOT)}")


def cmd_apply(_args):
    counts = {}
    for rel in slice_files():
        src = os.path.join(BACKUP, rel)
        if not os.path.exists(src):
            print(f"NO BACKUP, skipping {rel} (run backup first)")
            continue
        orig = Image.open(src)
        kind = classify(rel)
        rng = np.random.default_rng(zlib.crc32(rel.encode()) & 0xFFFFFFFF)
        painted = TREATMENTS[kind](orig, rng)
        arr = np.asarray(painted).copy()
        arr[..., :3] = (arr[..., :3].astype(np.uint16) // 4 * 4).astype(np.uint8)
        out = restore_mode(Image.fromarray(arr, "RGBA"), orig)
        assert out.size == orig.size, rel
        if "A" in orig.getbands():
            assert np.array_equal(np.asarray(out.convert("RGBA"))[..., 3],
                                  np.asarray(orig.convert("RGBA"))[..., 3]), f"alpha drift {rel}"
        out.save(os.path.join(ROOT, rel), optimize=True, compress_level=9)
        counts[kind] = counts.get(kind, 0) + 1
        print(f"{kind:9s} {rel} {orig.size} {orig.mode}->{out.mode}")
    print("counts:", counts, "total:", sum(counts.values()))


def cmd_verify(_args):
    bad = 0
    for rel in slice_files():
        a = Image.open(os.path.join(BACKUP, rel))
        b = Image.open(os.path.join(ROOT, rel))
        ok = a.size == b.size
        if "A" in a.getbands():
            ok = ok and np.array_equal(np.asarray(a.convert("RGBA"))[..., 3],
                                       np.asarray(b.convert("RGBA"))[..., 3])
        if not ok:
            bad += 1
            print("MISMATCH", rel, a.size, b.size)
    print(f"verify: {len(slice_files())} files, {bad} mismatches (dims/alpha)")


def contact_sheet(source_root, out_path, title):
    """Team-only review sheet: portraits large, identity/preview as thumbs."""
    files = slice_files()
    cell_w, cell_h, label_h, cols = 196, 196, 26, 6
    rows = (len(files) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cell_w, rows * (cell_h + label_h) + 34), (26, 22, 28))
    d = ImageDraw.Draw(sheet)
    d.text((10, 9), title, fill=(240, 220, 190))
    for i, rel in enumerate(files):
        x = (i % cols) * cell_w; y = 34 + (i // cols) * (cell_h + label_h)
        im = Image.open(os.path.join(source_root, rel)).convert("RGBA")
        im.thumbnail((cell_w - 8, cell_h - 8), Image.LANCZOS)
        bg = Image.new("RGBA", (cell_w - 8, cell_h - 8), (52, 46, 54, 255))
        bg.alpha_composite(im, ((cell_w - 8 - im.width) // 2, (cell_h - 8 - im.height) // 2))
        sheet.paste(bg.convert("RGB"), (x + 4, y + 4))
        label = os.path.basename(rel).replace("portrait_", "p_").replace("_v04", "")[:30]
        d.text((x + 6, y + cell_h + 4), f"{classify(rel)[:4]} {label}", fill=(205, 195, 185))
    os.makedirs(SHOTS, exist_ok=True)
    sheet.save(out_path, quality=86)
    print(out_path, sheet.size, os.path.getsize(out_path))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["backup", "apply", "verify", "contact-before", "contact-after"])
    args = ap.parse_args()
    if args.cmd == "backup":
        cmd_backup(args)
    elif args.cmd == "apply":
        cmd_apply(args)
    elif args.cmd == "verify":
        cmd_verify(args)
    elif args.cmd == "contact-before":
        contact_sheet(BACKUP, os.path.join(SHOTS, "zineb-before.jpg"),
                      "ZINEB BEFORE - ui/launcher/preview slice (team only)")
    elif args.cmd == "contact-after":
        contact_sheet(ROOT, os.path.join(SHOTS, "zineb-after.jpg"),
                      "ZINEB AFTER - hand-painted-looking (team only)")

#!/usr/bin/env python3
"""P1-7 art identity pass.

Slices the three AI-painted magenta sheets in art-p1-7/source into
engine-ready transparent frames:
  * 8 wardens: btv_boss_warden_<key>_{idle,move_1,move_2,telegraph,
    attack,hurt,death_1,death_2,death_3}_v04.png (+ idle_v03 runtime alias)
  * 8 portraits: portrait_boss_warden_<key>_v04.png
  * 3 mobs: btv_mon_<type>_{idle,move_1,move_2,telegraph,hurt,death}_v04.png
    (+ idle_v01 fallback alias)

Motion frames are registered transforms/tints of each distinct master,
matching the derived-frame approach already used for several bosses.
Original art only; existing Jinn dark-fantasy style preserved.
"""
from __future__ import annotations

import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "art-p1-7" / "source"
SPRITES = ROOT / "game" / "assets" / "sprites"
UI = ROOT / "game" / "assets" / "ui"

SHEET_A = SRC / "media-generation-create-one-clean-2x2-sprite-co-0-2c85d276-6bdb-4462-b7ac-2442f4d22693.webp"
SHEET_B = SRC / "media-generation-create-one-clean-2x2-sprite-co-0-591fe534-2c24-4646-b97d-c5be64007420.webp"
SHEET_MOBS = SRC / "media-generation-create-one-clean-horizontal-1x-0-b3413d0c-baf8-4670-b621-482ee34df771.webp"

WARDENS = [
    # key, sheet, cell (col,row), signature accent
    ("nebula", SHEET_A, (0, 0), (110, 130, 255)),
    ("salt", SHEET_A, (1, 0), (235, 240, 225)),
    ("reed", SHEET_A, (0, 1), (70, 220, 170)),
    ("anvil", SHEET_A, (1, 1), (255, 150, 60)),
    ("canyon", SHEET_B, (0, 0), (90, 190, 255)),
    ("balcony", SHEET_B, (1, 0), (190, 220, 255)),
    ("drowned", SHEET_B, (0, 1), (70, 170, 255)),
    ("waste_deep", SHEET_B, (1, 1), (255, 110, 45)),
]
MOBS = [
    ("haris_alarchive", 0, (70, 220, 210)),
    ("qadi_ghariq", 1, (90, 180, 255)),
    ("haris_albawwar", 2, (255, 130, 55)),
]


def key_magenta(cell: Image.Image) -> Image.Image:
    """Chroma-key flat magenta with soft edge + despill."""
    arr = np.asarray(cell.convert("RGB")).astype(np.int16)
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    keyness = np.minimum(r, b) - g  # high only for magenta/purple fringe
    alpha = np.clip((95.0 - keyness) / 70.0, 0.0, 1.0)
    alpha = (alpha * 255).astype(np.uint8)
    # Despill: cap red/blue near green on semi-transparent edge pixels.
    edge = (alpha > 0) & (alpha < 250)
    cap = g + 42
    r2 = np.where(edge, np.minimum(r, cap), r)
    b2 = np.where(edge, np.minimum(b, cap), b)
    out = np.dstack([r2, g, b2, alpha]).astype(np.uint8)
    img = Image.fromarray(out, "RGBA")
    # Remove isolated keying specks while keeping painted detail.
    a = img.getchannel("A").filter(ImageFilter.MedianFilter(3))
    img.putalpha(a)
    return img


def fit_master(cell: Image.Image, canvas: int, max_w: int, max_h: int, bottom: int) -> Image.Image:
    keyed = key_magenta(cell)
    bbox = keyed.getchannel("A").getbbox()
    if bbox is None:
        raise ValueError("empty keyed cell")
    subject = keyed.crop(bbox)
    scale = min(max_w / subject.width, max_h / subject.height)
    size = (max(1, round(subject.width * scale)), max(1, round(subject.height * scale)))
    subject = subject.resize(size, Image.LANCZOS)
    out = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    out.alpha_composite(subject, ((canvas - size[0]) // 2, bottom - size[1]))
    return out


def transform(img: Image.Image, dx=0.0, dy=0.0, angle=0.0, scale=1.0, scale_y=None,
              alpha=1.0, brightness=1.0, color=1.0, tint=None, tint_amount=0.0) -> Image.Image:
    """Transform around the feet/base centre so registration never drifts."""
    w, h = img.size
    sy = scale if scale_y is None else scale_y
    resized = img.resize((max(1, round(w * scale)), max(1, round(h * sy))), Image.LANCZOS)
    canvas = Image.new("RGBA", (w * 2, h * 2), (0, 0, 0, 0))
    # Place so original base-centre lands at canvas centre-bottom anchor.
    canvas.alpha_composite(resized, (w - resized.width // 2, h - resized.height + h // 2))
    if angle:
        canvas = canvas.rotate(angle, resample=Image.BICUBIC, center=(w, h + h // 2))
    out = canvas.crop((w // 2 + round(dx), h // 2 + round(dy), w // 2 + w + round(dx), h // 2 + h + round(dy)))
    if brightness != 1.0:
        out = ImageEnhance.Brightness(out).enhance(brightness)
    if color != 1.0:
        rgb = ImageEnhance.Color(out.convert("RGB")).enhance(color)
        rgb.putalpha(out.getchannel("A"))
        out = rgb
    if tint is not None and tint_amount > 0:
        overlay = Image.new("RGBA", out.size, tint + (255,))
        overlay.putalpha(out.getchannel("A").point(lambda a: int(a * tint_amount)))
        out.alpha_composite(overlay)
    if alpha != 1.0:
        out.putalpha(out.getchannel("A").point(lambda a: int(a * alpha)))
    return out


def add_slash(img: Image.Image, accent) -> Image.Image:
    out = img.copy()
    w, h = out.size
    glow = Image.new("RGBA", out.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(glow)
    box = [w * 0.08, h * 0.10, w * 0.98, h * 0.82]
    for width, a in [(max(3, w // 36), 70), (max(2, w // 64), 150), (1, 230)]:
        d.arc(box, start=300, end=95, fill=accent + (a,), width=width)
    glow = glow.filter(ImageFilter.GaussianBlur(max(1, w // 128)))
    out.alpha_composite(glow)
    return out


def boss_frames(master: Image.Image, accent) -> dict[str, Image.Image]:
    return {
        "idle": master,
        "move_1": transform(master, dy=-3, angle=-1.4, scale=0.995),
        "move_2": transform(master, dy=2, angle=1.4, scale=1.005),
        "telegraph": transform(master, dy=-2, scale=1.035, brightness=1.12, tint=(255, 70, 45), tint_amount=0.20),
        "attack": add_slash(transform(master, dx=7, dy=-1, angle=-4.0, scale=1.055, brightness=1.08), accent),
        "hurt": transform(master, dx=-7, angle=3.0, brightness=1.45, color=0.55, tint=(255, 235, 225), tint_amount=0.28),
        "death_1": transform(master, dy=16, angle=-8.0, alpha=0.86, brightness=0.82, color=0.62),
        "death_2": transform(master, dy=36, angle=-16.0, alpha=0.62, brightness=0.68, color=0.42),
        "death_3": transform(master, dy=56, angle=-24.0, scale_y=0.74, alpha=0.38, brightness=0.55, color=0.25),
    }


def mob_frames(master: Image.Image, accent) -> dict[str, Image.Image]:
    return {
        "idle": master,
        "move_1": transform(master, dy=-2, angle=-2.0, scale=0.99),
        "move_2": transform(master, dy=1, angle=2.0, scale=1.01),
        "telegraph": transform(master, dy=-1, scale=1.04, brightness=1.14, tint=(255, 70, 45), tint_amount=0.22),
        "attack": add_slash(transform(master, dx=4, angle=-5.0, scale=1.06, brightness=1.08), accent),
        "hurt": transform(master, dx=-4, angle=3.5, brightness=1.45, color=0.55, tint=(255, 235, 225), tint_amount=0.28),
        "death": transform(master, dy=24, angle=-18.0, scale_y=0.80, alpha=0.55, brightness=0.62, color=0.35),
    }


def portrait(master: Image.Image, accent) -> Image.Image:
    size = 192
    # Dark radial backdrop in the existing portrait language.
    yy, xx = np.mgrid[0:size, 0:size]
    dist = np.sqrt((xx - size / 2) ** 2 + (yy - size * 0.46) ** 2) / (size * 0.72)
    base = np.zeros((size, size, 3), dtype=np.uint8)
    for i, (dark, glow) in enumerate(zip((10, 11, 16), accent)):
        base[..., i] = np.clip(dark + (glow * 0.16) * np.clip(1 - dist, 0, 1), 0, 255)
    out = Image.fromarray(base, "RGB").convert("RGBA")
    subject = master.resize((176, 176), Image.LANCZOS)
    out.alpha_composite(subject, (8, 12))
    d = ImageDraw.Draw(out)
    d.rectangle([0, 0, size - 1, size - 1], outline=(150, 105, 58, 255), width=2)
    return out.convert("RGB")


def save(img: Image.Image, path: Path, manifest: list) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)
    manifest.append({
        "path": str(path.relative_to(ROOT)),
        "size": list(img.size),
        "bytes": path.stat().st_size,
        "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
    })


def main() -> None:
    manifest = []
    sheets = {p: Image.open(p).convert("RGB") for p in [SHEET_A, SHEET_B, SHEET_MOBS]}
    for key, sheet_path, (col, row), accent in WARDENS:
        sheet = sheets[sheet_path]
        cw, ch = sheet.width // 2, sheet.height // 2
        cell = sheet.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch))
        master = fit_master(cell, canvas=256, max_w=222, max_h=202, bottom=254)
        for frame, img in boss_frames(master, accent).items():
            save(img, SPRITES / f"btv_boss_warden_{key}_{frame}_v04.png", manifest)
        # Runtime warden spawn historically requests idle_v03; keep a real
        # registered alias so old/new code paths both resolve distinctly.
        save(master, SPRITES / f"btv_boss_warden_{key}_idle_v03.png", manifest)
        save(portrait(master, accent), UI / f"portrait_boss_warden_{key}_v04.png", manifest)

    mob_sheet = sheets[SHEET_MOBS]
    cw = mob_sheet.width // 3
    for type_id, col, accent in MOBS:
        cell = mob_sheet.crop((col * cw, 0, (col + 1) * cw, mob_sheet.height))
        master = fit_master(cell, canvas=128, max_w=120, max_h=112, bottom=126)
        for frame, img in mob_frames(master, accent).items():
            save(img, SPRITES / f"btv_mon_{type_id}_{frame}_v04.png", manifest)
        save(master, SPRITES / f"btv_mon_{type_id}_idle_v01.png", manifest)

    out = ROOT / "art-p1-7" / "manifest.json"
    out.write_text(json.dumps({"assets": manifest}, indent=2) + "\n", encoding="utf-8")
    print(f"P1-7 art pass wrote {len(manifest)} assets; manifest {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

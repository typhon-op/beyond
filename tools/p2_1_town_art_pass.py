#!/usr/bin/env python3
"""P2-1 town art identity pass.

Derives engine-ready, byte-distinct town NPC/guard/building sprites from the
existing painted Jinn dark-fantasy masters. Regional clothing/roof palettes,
sashes, headbands, tools and banners distinguish every settlement without
replacing the locked art identity or importing unrelated assets.
"""
from __future__ import annotations

import colorsys
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
SPRITES = ROOT / "game" / "assets" / "sprites"

TOWNS = {
    "lantern_town": {"accent": (72, 190, 220), "cloth": (38, 92, 112), "roof": (42, 82, 92), "wall": (112, 96, 72)},
    "salt_market": {"accent": (238, 205, 128), "cloth": (154, 102, 48), "roof": (150, 104, 58), "wall": (150, 124, 88)},
    "reed_port": {"accent": (76, 205, 164), "cloth": (38, 112, 92), "roof": (58, 104, 72), "wall": (104, 104, 76)},
    "mine_village": {"accent": (255, 138, 62), "cloth": (104, 62, 42), "roof": (82, 62, 58), "wall": (104, 88, 76)},
    "well_town": {"accent": (92, 180, 255), "cloth": (58, 92, 142), "roof": (116, 82, 54), "wall": (138, 112, 82)},
    "balcony_outpost": {"accent": (190, 170, 255), "cloth": (72, 62, 118), "roof": (62, 58, 88), "wall": (96, 92, 104)},
    "tide_town": {"accent": (82, 205, 255), "cloth": (42, 92, 126), "roof": (48, 82, 96), "wall": (96, 104, 104)},
}
NPC_BASES = ["salama", "shuaa", "barbur", "rasif", "hajar", "qatir"]
# Rotate bases so no two adjacent towns repeat the same cast order.
TOWN_BASE_OFFSET = {tid: i for i, tid in enumerate(TOWNS)}


def recolor_cloth(img: Image.Image, target: tuple[int, int, int], strength: float) -> Image.Image:
    """Shift saturated/dark clothing toward target while sparing skin/highlights."""
    arr = np.asarray(img.convert("RGBA")).astype(np.float32)
    rgb = arr[..., :3] / 255.0
    alpha = arr[..., 3]
    mx = rgb.max(axis=2)
    mn = rgb.min(axis=2)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 0.001), 0)
    # Skin is warm mid-bright; clothing includes dark robes and saturated cloth.
    skin_like = (rgb[..., 0] > 0.42) & (rgb[..., 0] > rgb[..., 1] * 1.18) & (rgb[..., 1] > rgb[..., 2] * 1.08) & (mx > 0.38)
    mask = ((sat > 0.16) | (mx < 0.42)) & ~skin_like & (alpha > 12)
    lum = (0.2126 * rgb[..., 0] + 0.7152 * rgb[..., 1] + 0.0722 * rgb[..., 2])
    tgt = np.array(target, dtype=np.float32) / 255.0
    # Preserve painted shading: target hue at the pixel's own luminance.
    shaded = tgt[None, None, :] * np.clip(lum[..., None] / 0.34, 0.28, 1.75)
    blend = np.clip(strength * (0.45 + sat), 0, 0.82)[..., None]
    rgb = np.where(mask[..., None], rgb * (1 - blend) + np.clip(shaded, 0, 1) * blend, rgb)
    out = np.dstack([np.clip(rgb, 0, 1) * 255, alpha]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def soft_shape(size, draw_fn, blur=1.2):
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(layer))
    return layer.filter(ImageFilter.GaussianBlur(blur)) if blur else layer


def add_regional_dress(img: Image.Image, accent, idx: int, guard=False) -> Image.Image:
    out = img.copy()
    w, h = out.size
    dark = tuple(max(0, int(c * 0.42)) for c in accent) + (205,)
    bright = tuple(int(c*0.82+38) for c in accent) + (215,)
    # Cape/sash silhouette behind one shoulder; side alternates by role.
    side = -1 if idx % 2 else 1
    cx = w // 2
    cape = soft_shape(out.size, lambda d: d.polygon([
        (cx + side * 18, 54), (cx + side * 48, 78), (cx + side * 42, 176),
        (cx + side * 20, 184), (cx + side * 12, 92)], fill=dark[:3] + (150,)), 2.0)
    # Cape behind body: composite cape first by using alpha mask trick.
    base = Image.new("RGBA", out.size, (0, 0, 0, 0))
    base.alpha_composite(cape)
    base.alpha_composite(out)
    out = base
    d = ImageDraw.Draw(out, "RGBA")
    # Headband / circlet.
    d.arc([cx - 18, 20, cx + 18, 50], 190, 350, fill=bright, width=3)
    d.ellipse([cx - 4, 25, cx + 4, 33], fill=(255, 226, 150, 255), outline=dark, width=1)
    # Diagonal sash with shaded edge and regional clasp.
    y0 = 78 + idx * 5
    d.polygon([(cx - 32, y0), (cx + 28, y0 + 38), (cx + 24, y0 + 48), (cx - 35, y0 + 9)], fill=dark)
    d.line([(cx - 32, y0), (cx + 28, y0 + 38)], fill=bright, width=2)
    d.ellipse([cx - 5, y0 + 20, cx + 5, y0 + 30], fill=bright, outline=(35, 24, 16, 255), width=1)
    # Role tool: spear for guards, staff/basket/tool silhouettes for townsfolk.
    x = cx + side * 49
    if guard:
        d.line([(x, 34), (x + side * 4, 184)], fill=(92, 62, 38, 255), width=5)
        d.polygon([(x - 6, 42), (x + 6, 42), (x, 14)], fill=(205, 216, 224, 255), outline=(70, 78, 86, 255))
        # Round shield on opposite side.
        sx = cx - side * 42
        d.ellipse([sx - 20, 88, sx + 20, 140], fill=dark, outline=bright, width=4)
        d.ellipse([sx - 6, 108, sx + 6, 120], fill=bright)
    elif idx == 0:
        d.line([(x, 58), (x + side * 3, 182)], fill=(88, 58, 34, 255), width=4)
        d.ellipse([x - 8, 42, x + 8, 62], fill=bright, outline=dark, width=2)
    elif idx == 1:
        d.rounded_rectangle([x - 17, 126, x + 17, 154], 5, fill=(112, 76, 42, 245), outline=dark, width=2)
        for yy in (134, 142, 150):
            d.line([(x - 15, yy), (x + 15, yy)], fill=bright, width=2)
    elif idx == 2:
        d.line([(x, 72), (x + side * 8, 154)], fill=(150, 158, 164, 255), width=5)
        d.polygon([(x - 5, 78), (x + 12, 62), (x + 15, 76), (x + 2, 88)], fill=bright, outline=dark)
    else:
        d.rectangle([x - 13, 104, x + 13, 142], fill=(74, 52, 34, 245), outline=bright, width=2)
        d.line([(x - 9, 114), (x + 9, 114), (x - 9, 124), (x + 9, 124), (x - 9, 134), (x + 9, 134)], fill=(235, 224, 198, 255), width=2)
    return out


def frame_variant(img: Image.Image, frame: int) -> Image.Image:
    if frame == 0:
        return img
    dy = -2 if frame == 1 else 1
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.alpha_composite(img, (0, dy))
    if frame == 2:
        out = ImageEnhance.Brightness(out).enhance(1.025)
    return out


def building_variant(base: Image.Image, spec, kind: int) -> Image.Image:
    arr = np.asarray(base.convert("RGBA")).astype(np.float32)
    rgb = arr[..., :3] / 255.0
    alpha = arr[..., 3]
    yy = np.linspace(0, 1, base.height)[:, None]
    roof_mask = (yy < 0.52) & (alpha > 12)
    wall_mask = (yy >= 0.52) & (alpha > 12)
    lum = 0.2126 * rgb[..., 0] + 0.7152 * rgb[..., 1] + 0.0722 * rgb[..., 2]
    for mask, target, strength in [(roof_mask, spec["roof"], 0.58), (wall_mask, spec["wall"], 0.42)]:
        tgt = np.array(target, dtype=np.float32) / 255.0
        shaded = tgt[None, None, :] * np.clip(lum[..., None] / 0.36, 0.3, 1.7)
        rgb = np.where(mask[..., None], rgb * (1 - strength) + np.clip(shaded, 0, 1) * strength, rgb)
    out = Image.fromarray(np.dstack([np.clip(rgb, 0, 1) * 255, alpha]).astype(np.uint8), "RGBA")
    d = ImageDraw.Draw(out, "RGBA")
    accent = tuple(int(c*0.78+30) for c in spec["accent"]) + (225,)
    dark = tuple(max(0, int(c * 0.45)) for c in spec["accent"]) + (235,)
    # Regional banner, awning/sign and roof ornament distinguish building use.
    if kind == 0:  # workshop: chimney + hanging tool sign
        d.rectangle([178, 38, 202, 92], fill=(72, 62, 58, 255), outline=(38, 32, 30, 255), width=2)
        for i, yy2 in enumerate((28, 16, 5)):
            d.ellipse([180 - i * 5, yy2, 204 + i * 7, yy2 + 18], fill=(190, 196, 200, 72 - i * 14))
        d.line([(52, 132), (52, 158)], fill=dark, width=3)
        d.rounded_rectangle([28, 158, 76, 196], 5, fill=(58, 42, 30, 255), outline=accent, width=3)
        d.line([(42, 186), (64, 168)], fill=(205, 214, 220, 255), width=5)
        d.ellipse([58, 162, 70, 174], fill=accent)
    elif kind == 1:  # storehouse: broad awning + crates/barrel marks
        d.polygon([(34, 142), (222, 142), (238, 172), (18, 172)], fill=dark, outline=accent)
        for x in range(42, 224, 24):
            d.line([(x, 144), (x - 8, 170)], fill=accent, width=3)
        d.rounded_rectangle([178, 204, 224, 244], 4, fill=(104, 72, 42, 255), outline=(54, 36, 24, 255), width=3)
        d.line([(178, 204), (224, 244)], fill=(54, 36, 24, 255), width=3)
        d.line([(224, 204), (178, 244)], fill=(54, 36, 24, 255), width=3)
    else:  # guard post / shrine house: tall banner + lanterns
        d.line([(128, 22), (128, 150)], fill=(62, 44, 30, 255), width=5)
        d.polygon([(128, 28), (184, 44), (128, 72)], fill=dark, outline=accent)
        d.ellipse([142, 42, 158, 58], fill=accent)
        for x in (42, 214):
            d.line([(x, 126), (x, 148)], fill=dark, width=3)
            d.rounded_rectangle([x - 11, 148, x + 11, 176], 4, fill=(42, 34, 28, 255), outline=accent, width=2)
            d.ellipse([x - 6, 155, x + 6, 169], fill=(255, 214, 130, 255))
    return out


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
    bases = {n: Image.open(SPRITES / f"btv_npc_{n}_idle_v04.png").convert("RGBA") for n in NPC_BASES}
    houses = [Image.open(SPRITES / f"btv_prop_hub_house_{c}_v05.png").convert("RGBA") for c in "ab"]
    for tid, spec in TOWNS.items():
        offset = TOWN_BASE_OFFSET[tid]
        for i in range(4):
            base = bases[NPC_BASES[(offset + i) % len(NPC_BASES)]]
            if (offset + i) % 2:
                base = base.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            npc = add_regional_dress(recolor_cloth(base, spec["cloth"], 0.72), spec["accent"], i)
            for frame in range(3):
                suffix = "idle" if frame == 0 else f"idle_{frame + 1}"
                save(frame_variant(npc, frame), SPRITES / f"btv_npc_town_{tid}_{i}_{suffix}_v04.png", manifest)
        for i in range(2):
            base = bases[NPC_BASES[(offset + 2 + i * 3) % len(NPC_BASES)]]
            if i:
                base = base.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            guard = add_regional_dress(recolor_cloth(base, spec["cloth"], 0.58), spec["accent"], i, guard=True)
            for frame in range(3):
                suffix = "idle" if frame == 0 else f"idle_{frame + 1}"
                save(frame_variant(guard, frame), SPRITES / f"btv_npc_town_{tid}_guard_{i}_{suffix}_v04.png", manifest)
        for kind, name in enumerate(["workshop", "storehouse", "guard_post"]):
            img = building_variant(houses[(offset + kind) % 2], spec, kind)
            save(img, SPRITES / f"btv_prop_town_{tid}_{name}_v05.png", manifest)
    out = ROOT / "art-p2-1" / "manifest.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({"assets": manifest}, indent=2) + "\n", encoding="utf-8")
    print(f"P2-1 town art pass wrote {len(manifest)} assets; manifest {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""V5 art sweep fixes (improvement plan Stage 2):
1. mx landmarks: 32-64px v01 scaled 3.5-4x in game = soft pixel flats.
   Generate _v04 at 4x with painterly glaze/noise/rim; _sprite routes
   btv_mx_ v01->v04 at 0.25 scale, same footprint/anchor.
2. almarid + qabid_alramad bosses: next tier after L4 worst-five;
   closing underlay + rim + grade (same method as make_l4_bosses).
Originals backed up to shots-v5/before/ by caller. Run once for bosses.
"""
from PIL import Image, ImageFilter, ImageEnhance
import glob, os, random

ROOT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
random.seed(20270102)

# --- 1. landmarks v04 ---
for path in sorted(glob.glob(f"{ROOT}/btv_mx_prop_*_v01.png")):
    im = Image.open(path).convert("RGBA")
    big = im.resize((im.width * 4, im.height * 4), Image.LANCZOS)
    # painterly glaze: blurred saturated copy screened over, alpha kept
    r, g, b, a = big.split()
    rgb = Image.merge("RGB", (r, g, b))
    glaze = rgb.filter(ImageFilter.GaussianBlur(3))
    glaze = ImageEnhance.Color(glaze).enhance(1.25)
    rgb = Image.blend(rgb, glaze, 0.45)
    rgb = ImageEnhance.Contrast(rgb).enhance(1.10)
    # brush noise inside silhouette
    noise = Image.effect_noise(big.size, 18).convert("L")
    rgb = Image.composite(rgb, ImageEnhance.Brightness(rgb).enhance(1.12), noise.point(lambda v: 70 if v > 150 else 0))
    rgb = rgb.filter(ImageFilter.UnsharpMask(radius=2, percent=70, threshold=2))
    r, g, b = rgb.split()
    out = Image.merge("RGBA", (r, g, b, a))
    # warm rim behind edge
    dil = a.filter(ImageFilter.MaxFilter(7))
    edge = Image.new("L", big.size, 0)
    edge.putdata([max(0, d - v) for d, v in zip(dil.getdata(), a.getdata())])
    rim = Image.new("RGBA", big.size, (255, 190, 120, 0))
    rim.putalpha(edge.point(lambda v: int(v * 0.35)))
    out = Image.alpha_composite(rim, out)
    dst = path.replace("_v01.png", "_v04.png")
    out.save(dst, optimize=True)
    print("landmark", os.path.basename(dst), out.size)

# --- 2. almarid / qabid bosses ---
CFG = {
    "almarid": ((255, 205, 130), 0.90, 1.14, 1.04, 7, 140),
    "qabid_alramad": ((200, 190, 255), 0.95, 1.16, 1.10, 7, 150),
}
for boss, (rim_c, sat, con, bri, rad, ualpha) in CFG.items():
    for path in sorted(glob.glob(f"{ROOT}/btv_boss_{boss}_*_v04.png")):
        im = Image.open(path).convert("RGBA")
        alpha = im.split()[3]
        closed = alpha.filter(ImageFilter.MaxFilter(rad)).filter(ImageFilter.MinFilter(rad))
        under = Image.new("RGBA", im.size, (18, 14, 12, 0))
        under.putalpha(closed.point(lambda v: int(v * ualpha / 255)))
        out = Image.alpha_composite(under, im)
        dil = alpha.filter(ImageFilter.MaxFilter(5))
        edge = Image.new("L", im.size, 0)
        edge.putdata([max(0, d - v) for d, v in zip(dil.getdata(), alpha.getdata())])
        rim_img = Image.new("RGBA", im.size, rim_c + (0,))
        rim_img.putalpha(edge.point(lambda v: int(v * 0.38)))
        out = Image.alpha_composite(rim_img, out)
        r, g, b, a = out.split()
        rgb = Image.merge("RGB", (r, g, b))
        rgb = ImageEnhance.Color(rgb).enhance(sat)
        rgb = ImageEnhance.Contrast(rgb).enhance(con)
        rgb = ImageEnhance.Brightness(rgb).enhance(bri)
        rgb = rgb.filter(ImageFilter.UnsharpMask(radius=2, percent=60, threshold=2))
        r, g, b = rgb.split()
        Image.merge("RGBA", (r, g, b, a)).save(path, optimize=True)
        print("boss", os.path.basename(path))
print("V5 art done")

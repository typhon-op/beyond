#!/usr/bin/env python3
"""L4: procedural readability pass on worst-5 boss sprite sets (v04 frames).
Silhouette underlay (closing) + rim light + per-boss color grade.
Originals backed up to shots-l4/before/ by caller; idempotent-ish (run once).
"""
from PIL import Image, ImageFilter, ImageEnhance
import glob, os

ROOT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
# boss: (rim RGB, saturation, contrast, brightness, underlay radius, underlay alpha)
CFG = {
    "albanna":       ((255, 190, 110), 0.78, 1.12, 1.03, 7, 150),
    "nassaj_alzill": ((190, 140, 255), 1.05, 1.18, 1.22, 5, 120),
    "qalb_aljidhr":  ((150, 255, 170), 0.88, 1.22, 1.05, 7, 140),
    "almalik_alsabi":((255, 215, 130), 0.72, 1.15, 1.02, 7, 150),
    "haris_aljisr":  ((255, 170, 90),  0.92, 1.14, 1.06, 7, 150),
}

for boss, (rim, sat, con, bri, rad, ualpha) in CFG.items():
    for path in sorted(glob.glob(f"{ROOT}/btv_boss_{boss}_*_v04.png")):
        im = Image.open(path).convert("RGBA")
        alpha = im.split()[3]
        # closing: dilate then erode via Max/Min filters -> reconnect fragments
        closed = alpha.filter(ImageFilter.MaxFilter(rad)).filter(ImageFilter.MinFilter(rad))
        under = Image.new("RGBA", im.size, (18, 14, 12, 0))
        under.putalpha(closed.point(lambda a: int(a * ualpha / 255)))
        out = Image.alpha_composite(under, im)
        # rim: edge = dilated alpha - alpha, tinted, behind sprite edge
        dil = alpha.filter(ImageFilter.MaxFilter(5))
        edge = Image.new("L", im.size, 0)
        edge.putdata([max(0, d - a) for d, a in zip(dil.getdata(), alpha.getdata())])
        rim_img = Image.new("RGBA", im.size, rim + (0,))
        rim_img.putalpha(edge.point(lambda a: int(a * 0.38)))
        out = Image.alpha_composite(rim_img, out)
        # grade RGB only, keep alpha
        r, g, b, a = out.split()
        rgb = Image.merge("RGB", (r, g, b))
        rgb = ImageEnhance.Color(rgb).enhance(sat)
        rgb = ImageEnhance.Contrast(rgb).enhance(con)
        rgb = ImageEnhance.Brightness(rgb).enhance(bri)
        rgb = rgb.filter(ImageFilter.UnsharpMask(radius=2, percent=60, threshold=2))
        r, g, b = rgb.split()
        Image.merge("RGBA", (r, g, b, a)).save(path, optimize=True)
        print("fixed", os.path.basename(path))
print("L4 boss pass done")

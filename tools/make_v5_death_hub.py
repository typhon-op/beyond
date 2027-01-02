#!/usr/bin/env python3
"""V5: mob death shrink-pop + hub first-screen props.
Death: 22/30 species death_1..3 only exist as 32-48px v01 while body
is 128px v04 at 0.5 scale -> death renders 16-24px. Generate
death_[123]_v04 (128px) from each species' death_v04 master via
progressive flatten/fade; _dir_frame_path already prefers v04.
Hub props: bank chest / board / contract desk v01 -> v04 4x glaze
(resolver already routes btv_prop_). Binary local until archive repack.
"""
from PIL import Image, ImageFilter, ImageEnhance
import glob, os, re

ROOT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")

# --- death sequences ---
masters = sorted(glob.glob(f"{ROOT}/btv_mon_*_death_v04.png"))
made = 0
for master in masters:
    m = re.match(r".*btv_mon_(.+)_death_v04\.png", master)
    if not m:
        continue
    species = m.group(1)
    if os.path.exists(f"{ROOT}/btv_mon_{species}_death_1_v04.png"):
        continue  # cartoon-fix species already have 128px sequence
    im = Image.open(master).convert("RGBA")
    for step, (squash, fade, grey) in enumerate(
            [(0.82, 0.95, 0.25), (0.58, 0.75, 0.55), (0.34, 0.45, 0.85)], start=1):
        h = max(8, int(im.height * squash))
        frame = im.resize((im.width, h), Image.LANCZOS)
        r, g, b, a = frame.split()
        rgb = Image.merge("RGB", (r, g, b))
        rgb = ImageEnhance.Color(rgb).enhance(1.0 - grey * 0.8)
        rgb = ImageEnhance.Brightness(rgb).enhance(1.0 - grey * 0.35)
        r, g, b = rgb.split()
        a = a.point(lambda v: int(v * fade))
        out = Image.new("RGBA", im.size, (0, 0, 0, 0))
        out.paste(Image.merge("RGBA", (r, g, b, a)), (0, im.height - h))
        out.save(f"{ROOT}/btv_mon_{species}_death_{step}_v04.png", optimize=True)
        made += 1
    print("death", species)
print("death frames made", made)

# --- hub props v04 (4x glaze, same method as landmarks) ---
for name in ["bank_chest", "board_of_whispers", "contract_desk"]:
    path = f"{ROOT}/btv_prop_{name}_v01.png"
    im = Image.open(path).convert("RGBA")
    big = im.resize((im.width * 4, im.height * 4), Image.LANCZOS)
    r, g, b, a = big.split()
    rgb = Image.merge("RGB", (r, g, b))
    glaze = ImageEnhance.Color(rgb.filter(ImageFilter.GaussianBlur(3))).enhance(1.25)
    rgb = ImageEnhance.Contrast(Image.blend(rgb, glaze, 0.45)).enhance(1.10)
    rgb = rgb.filter(ImageFilter.UnsharpMask(radius=2, percent=70, threshold=2))
    r, g, b = rgb.split()
    out = Image.merge("RGBA", (r, g, b, a))
    dil = a.filter(ImageFilter.MaxFilter(7))
    edge = Image.new("L", big.size, 0)
    edge.putdata([max(0, d - v) for d, v in zip(dil.getdata(), a.getdata())])
    rim = Image.new("RGBA", big.size, (255, 190, 120, 0))
    rim.putalpha(edge.point(lambda v: int(v * 0.35)))
    Image.alpha_composite(rim, out).save(
        f"{ROOT}/btv_prop_{name}_v04.png", optimize=True)
    print("hub prop", name)
print("V5 death/hub done")

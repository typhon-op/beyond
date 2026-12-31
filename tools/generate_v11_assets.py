#!/usr/bin/env python3
"""v1.1 original deterministic assets: staff/tome/projectile icons + cast SFX.
Palette-locked to staff-system.md element colours. No external samples."""
import math, os, wave, struct
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(__file__), "..", "game", "assets")
SPR = os.path.join(ROOT, "sprites")
AUD = os.path.join(ROOT, "audio")
ELEMENTS = {
    "ash": (138, 141, 147), "ember": (232, 106, 44), "shadow": (106, 74, 140),
    "poison": (127, 176, 105), "heat": (242, 181, 68), "frost": (94, 140, 168),
    "lightning": (242, 226, 138), "void": (20, 22, 29),
}
DARK = (27, 30, 36, 255)
COPPER = (196, 127, 66, 255)
PARCH = (216, 210, 196, 255)

def save(img, name):
    img.save(os.path.join(SPR, name))
    print(name)

def staff(el):
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    c = ELEMENTS[el] + (255,)
    d.line([(7, 28), (22, 9)], fill=(74, 58, 44, 255), width=4)
    d.line([(8, 27), (22, 10)], fill=COPPER, width=1)
    d.ellipse([19, 2, 30, 13], fill=c, outline=DARK, width=2)
    d.ellipse([22, 4, 26, 8], fill=(255, 255, 255, 220))
    if el == "void":
        d.ellipse([19, 2, 30, 13], outline=(140, 122, 184, 255), width=2)
    d.rectangle([5, 26, 10, 30], fill=DARK)
    return img

def tome(el):
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    c = ELEMENTS[el] + (255,)
    d.rectangle([6, 5, 27, 28], fill=c, outline=DARK, width=2)
    d.rectangle([9, 8, 24, 25], outline=COPPER, width=1)
    d.line([(9, 5), (9, 28)], fill=DARK, width=2)
    d.ellipse([14, 12, 22, 20], fill=PARCH, outline=DARK)
    d.line([(16, 22), (22, 22)], fill=PARCH, width=1)
    return img

def projectile(el):
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    c = ELEMENTS[el]
    for i, r in enumerate([11, 8, 5]):
        a = 70 + i * 70
        d.ellipse([16-r, 16-r, 16+r, 16+r], fill=c + (a,))
    d.ellipse([12, 12, 20, 20], fill=(255, 255, 255, 235))
    d.polygon([(4, 16), (13, 12), (13, 20)], fill=c + (150,))
    return img

for el in ELEMENTS:
    save(staff(el), f"btv_wpn_staff_{el}_v01.png")
    save(tome(el), f"btv_item_tome_{el}_v01.png")
    save(projectile(el), f"btv_vfx_proj_{el}_v01.png")
save(staff("void"), "btv_wpn_staff_root_v01.png")

# nova ring + page flutter (tinted in code)
img = Image.new("RGBA", (64, 64), (0,0,0,0)); d = ImageDraw.Draw(img)
d.ellipse([4,4,60,60], outline=(255,255,255,230), width=5)
d.ellipse([12,12,52,52], outline=(255,255,255,120), width=3)
save(img, "btv_vfx_nova_ring_v01.png")
img = Image.new("RGBA", (32,32), (0,0,0,0)); d = ImageDraw.Draw(img)
d.polygon([(8,24),(16,6),(25,10),(18,27)], fill=PARCH, outline=DARK)
d.line([(13,18),(21,14)], fill=COPPER, width=1)
save(img, "btv_vfx_page_flutter_v01.png")

# --- audio: synthesized WAV, 22050 Hz mono 16-bit ---
def wav(name, seconds, fn):
    sr = 22050; n = int(sr * seconds)
    frames = b"".join(struct.pack("<h", int(max(-1, min(1, fn(i / sr))) * 32767 * 0.8)) for i in range(n))
    with wave.open(os.path.join(AUD, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes(frames)
    print(name)

for el, base in [("ash",330),("ember",220),("shadow",196),("poison",262),("heat",294),("frost",523),("lightning",880),("void",147)]:
    wav(f"sfx_cast_{el}.wav", 0.28, lambda t, b=base: math.sin(2*math.pi*(b+b*1.5*t)*t) * (1-t/0.28) * 0.7)
    wav(f"sfx_nova_{el}.wav", 0.55, lambda t, b=base: (math.sin(2*math.pi*b*0.5*t)+0.5*math.sin(2*math.pi*b*t)) * (1-t/0.55) * 0.6)
wav("sfx_tome_saved.wav", 0.35, lambda t: math.sin(2*math.pi*990*t)*(1-t/0.35)*0.5 if t < 0.18 else math.sin(2*math.pi*1320*t)*(1-t/0.35)*0.5)
wav("sfx_tome_empty.wav", 0.15, lambda t: math.sin(2*math.pi*180*t)*(1-t/0.15)*0.6)
print("v1.1 assets done")

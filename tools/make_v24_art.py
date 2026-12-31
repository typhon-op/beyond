#!/usr/bin/env python3
"""v2.4 art pass: original derived/painted-style generation (NOT hand-painted).
- Pet attack_2 + hurt frames for all 18 pets (6-frame sets).
- UI icons: 5 stats, 5 rank badges, lair-key slot, pet silhouette, 2 buttons.
- Weapon glow masks (3 tiers) + gem tints (7).
- Lair floor tiles (4 families), prop sets (4x2), mural frame.
- Painterly grade in place: armor/helm overlays, held weapons, lair doors/props,
  pet frames: saturation/contrast/sharpen + masked brush-noise + warm rim.
Deterministic; keeps v04 names so _tex() picks them up.
"""
import glob, math, os, random
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

S = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "sprites")
S = os.path.normpath(S)
rng = random.Random(240)

def save(im, name):
    im.save(os.path.join(S, name), optimize=True)

def grade(im, sat=1.18, con=1.10, sharp=1.6, rim=(255, 190, 110)):
    im = im.convert("RGBA")
    a = im.split()[3]
    rgb = Image.merge("RGB", im.split()[:3])
    rgb = ImageEnhance.Color(rgb).enhance(sat)
    rgb = ImageEnhance.Contrast(rgb).enhance(con)
    rgb = rgb.filter(ImageFilter.UnsharpMask(2, int(sharp * 60), 2))
    # masked brush noise
    noise = Image.effect_noise(im.size, 28).convert("L")
    rgb = Image.composite(ImageEnhance.Brightness(rgb).enhance(1.07), rgb,
                          noise.point(lambda v: 90 if v > 150 else 0))
    # warm rim: edge of alpha, offset light from upper-left
    edge = a.filter(ImageFilter.FIND_EDGES).point(lambda v: min(160, v))
    rim_im = Image.new("RGB", im.size, rim)
    rgb = Image.composite(rim_im, rgb, edge.point(lambda v: v // 3))
    out = rgb.convert("RGBA"); out.putalpha(a)
    return out

def xform(im, angle=0, scale=1.0, dx=0, dy=0, tint=None, squash=1.0):
    im = im.convert("RGBA")
    w, h = im.size
    im2 = im.resize((max(1, int(w * scale)), max(1, int(h * scale * squash))), Image.LANCZOS)
    if angle: im2 = im2.rotate(angle, resample=Image.BICUBIC, expand=False)
    if tint:
        solid = Image.new("RGBA", im2.size, tint + (255,))
        im2 = Image.composite(solid, im2, im2.split()[3].point(lambda v: 70 if v > 10 else 0))
        im2.putalpha(Image.open(os.devnull) if False else im2.split()[3])
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    canvas.alpha_composite(im2, ((w - im2.width) // 2 + dx, (h - im2.height) // 2 + dy))
    return canvas

# --- pet 6 frames ---
pets = sorted({os.path.basename(p)[8:-13] for p in glob.glob(S + "/btv_pet_*_idle_v04.png")})
for pet in pets:
    atk = Image.open(f"{S}/btv_pet_{pet}_attack_v04.png")
    idle = Image.open(f"{S}/btv_pet_{pet}_idle_v04.png")
    save(grade(xform(atk, angle=-14, scale=1.08, dx=6, dy=-4)), f"btv_pet_{pet}_attack_2_v04.png")
    save(grade(xform(idle, angle=9, scale=0.94, dy=5, tint=(255, 90, 70), squash=0.9)), f"btv_pet_{pet}_hurt_v04.png")

# --- painterly grade in place (armor/held/lair/pet/warden) ---
graded = 0
for pat in ["btv_hero_armor_*_v04.png", "btv_hero_helm_*_v04.png", "btv_held_*_v04.png",
            "btv_prop_lair_*_v04.png", "btv_pet_*_v04.png", "btv_boss_warden_*_v04.png"]:
    for p in glob.glob(S + "/" + pat):
        if "_attack_2_" in p or "_hurt_" in p and "pet" in p: continue
        save(grade(Image.open(p)), os.path.basename(p)); graded += 1

# --- UI icons drawn original vector-style, painterly graded ---
def icon(draw_fn, name, size=128):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.ellipse([8, 8, size - 8, size - 8], fill=(24, 18, 14, 235), outline=(201, 162, 75, 255), width=5)
    draw_fn(d, size); save(grade(im), name)

gold, ember, bone = (232, 190, 100, 255), (255, 120, 60, 255), (235, 225, 200, 255)
icon(lambda d, s: d.polygon([(64,22),(86,58),(70,58),(92,106),(44,62),(60,62)], fill=ember), "btv_icon_stat_strength_v04.png")
icon(lambda d, s: (d.ellipse([38,34,64,62], fill=(220,70,70,255)), d.ellipse([64,34,90,62], fill=(220,70,70,255)), d.polygon([(40,54),(88,54),(64,104)], fill=(200,55,55,255))), "btv_icon_stat_vitality_v04.png")
icon(lambda d, s: [d.arc([28+i*8,30+i*6,100-i*4,98-i*6], 300, 120, fill=bone, width=7) for i in range(3)], "btv_icon_stat_agility_v04.png")
icon(lambda d, s: (d.ellipse([44,26,84,74], fill=(150,120,255,255)), d.polygon([(52,70),(76,70),(88,106),(40,106)], fill=(110,85,220,255))), "btv_icon_stat_spirit_v04.png")
icon(lambda d, s: d.polygon([(64,20),(78,52),(110,54),(84,74),(94,106),(64,86),(34,106),(44,74),(18,54),(50,52)], fill=gold), "btv_icon_stat_fortune_v04.png")
for r in range(1, 6):
    def rank(d, s, r=r):
        for i in range(r):
            x = 64 + (i - (r - 1) / 2) * 20
            d.polygon([(x,34),(x+7,58),(x-7,58)], fill=gold); d.rectangle([x-3,58,x+3,92], fill=gold)
    icon(rank, f"btv_icon_rank_{r}_v04.png")
icon(lambda d, s: (d.ellipse([34,34,70,70], outline=gold, width=9), d.line([62,62,96,96], fill=gold, width=10), d.line([84,84,96,72], fill=gold, width=8)), "btv_icon_lair_key_slot_v04.png")
icon(lambda d, s: (d.ellipse([40,52,88,96], fill=(30,26,34,255)), d.polygon([(46,58),(40,30),(62,48)], fill=(30,26,34,255)), d.polygon([(82,58),(88,30),(66,48)], fill=(30,26,34,255)), d.ellipse([54,68,60,74], fill=ember), d.ellipse([68,68,74,74], fill=ember)), "btv_icon_pet_silhouette_v04.png")
icon(lambda d, s: d.polygon([(48,34),(48,94),(96,64)], fill=ember), "btv_icon_button_confirm_v04.png")
icon(lambda d, s: (d.line([42,42,86,86], fill=(220,80,70,255), width=11), d.line([86,42,42,86], fill=(220,80,70,255), width=11)), "btv_icon_button_cancel_v04.png")

# --- glow masks + gem tints from a held weapon silhouette ---
held = Image.open(S + "/btv_held_cold_sword_v04.png").convert("RGBA")
for tier, col, blur in [(1, (255, 220, 150), 4), (2, (255, 170, 80), 7), (3, (255, 120, 50), 11)]:
    a = held.split()[3].filter(ImageFilter.GaussianBlur(blur))
    im = Image.new("RGBA", held.size, col + (0,)); im.putalpha(a.point(lambda v: min(200, v)))
    save(im, f"btv_fx_weapon_glow_tier{tier}_v04.png")
for gem, col in [("ember",(255,120,50)),("shadow",(140,90,255)),("copper",(220,150,80)),("mirage",(255,210,120)),("frost",(130,210,255)),("storm",(255,240,140)),("void",(180,110,255))]:
    im = Image.new("RGBA", (128, 128), (0,0,0,0)); d = ImageDraw.Draw(im)
    d.polygon([(64,18),(96,52),(64,110),(32,52)], fill=col+(255,), outline=(255,255,255,255))
    d.polygon([(64,18),(80,52),(64,110),(48,52)], fill=tuple(min(255,c+50) for c in col)+(255,))
    save(grade(im), f"btv_icon_gem_tint_{gem}_v04.png")

# --- lair floors / props / mural frame ---
families = {"cave": (58,48,44), "ruin": (74,66,54), "foundry": (52,40,38), "void": (40,34,58)}
for fam, base in families.items():
    im = Image.new("RGBA", (256, 256), base + (255,)); d = ImageDraw.Draw(im)
    for i in range(900):
        x, y, r = rng.randrange(256), rng.randrange(256), rng.randrange(2, 14)
        c = tuple(max(0, min(255, b + rng.randrange(-22, 26))) for b in base)
        d.ellipse([x-r, y-r//2, x+r, y+r//2], fill=c+(255,))
    for gx in range(0, 257, 64): d.line([gx,0,gx,256], fill=tuple(max(0,b-24) for b in base)+(255,), width=3)
    for gy in range(0, 257, 64): d.line([0,gy,256,gy], fill=tuple(max(0,b-24) for b in base)+(255,), width=3)
    save(grade(im, sat=1.05), f"btv_tile_lair_floor_{fam}_v04.png")
    for j, kind in enumerate(["brazier", "pillar"]):
        p = Image.new("RGBA", (128, 128), (0,0,0,0)); pd = ImageDraw.Draw(p)
        dark = tuple(max(0, b-14) for b in base)+(255,); lite = tuple(min(255, b+46) for b in base)+(255,)
        if kind == "brazier":
            pd.polygon([(34,64),(94,64),(82,96),(46,96)], fill=dark, outline=lite)
            pd.rectangle([58,96,70,114], fill=dark)
            pd.polygon([(64,16),(80,52),(64,66),(48,52)], fill=(255,140,50,255))
            pd.polygon([(64,34),(72,54),(64,64),(56,54)], fill=(255,210,110,255))
        else:
            pd.rectangle([44,22,84,112], fill=dark, outline=lite, width=3)
            pd.rectangle([36,14,92,28], fill=lite); pd.rectangle([36,104,92,118], fill=lite)
            pd.line([64,30,64,102], fill=lite, width=3)
        save(grade(p), f"btv_prop_lair_{fam}_{kind}_v04.png")
mural = Image.new("RGBA", (256, 256), (0,0,0,0)); md = ImageDraw.Draw(mural)
md.rectangle([10,10,246,246], fill=(46,36,28,255), outline=(201,162,75,255), width=8)
md.rectangle([30,30,226,226], outline=(150,118,60,255), width=3)
for i in range(5): md.line([48,70+i*30,208,70+i*30], fill=(120,96,58,160), width=4)
save(grade(mural), "btv_prop_lair_mural_frame_v04.png")
print(f"pets={len(pets)} graded={graded} done")

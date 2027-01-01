#!/usr/bin/env python3
"""A02: redo non-valley region ground in approved V05 valley style.

Runtime truth (checked in code, like Yasmina found for valley):
  _sprite() z<=-60 + btv_tile_*_v01 -> _td_tile_path() hashes position to
  btv_tile_<biome>_<a..h>_v05.png (128px, scale 0.25*2=0.5 -> 64px tile).
  Aliases: snow->ice, reed_bank->marsh_mud, web_ground->forest_ground,
  forge_floor->iron_stone, ruined_stone->drowned_stone, sand_cracked->sand.
So the files actually on screen are the _v05 a-h variants. Valley families
(scorched_ground, drowned_stone) were repainted 2027-01-01 (Yasmina); the
other 13 families were still the 2026-12-29 pass: hard square insets,
geometric pattern, sand lum~120 / ice ~111 (daylight-bright), forest ~31
(near-black), ash flat purple std~4.6. This tool repaints those 13 plus
4 pool families that had NO v05 variant (poison_pool, shade_pool,
quicksand, mirage_pool fell back to 32px v01 scaled up; creating a-h v05
routes them through _td_tile_path with identical footprint, no code edit).

Style = V05 valley: painterly ash/black-sand/basalt, copper/bronze, ember,
perpetual dusk (JINN-WORLD-GUIDE-REF.md), material-matched per region:
forest leaf-litter/ash, copper marsh mud+water, dusk sand (not daylight),
cold basalt/iron/ice heights, drowned water, black-marble void throne,
pale waste ash, ember rock, hub ash. Mean luminance matched per family
near valley (57) so regions sit in one dusk value band; identity carried
by hue/material, not brightness jumps. Seamless any-neighbour: shared
border fields + edge fade, same method as Yasmina's tool (imported).

Procedural (PIL+numpy, deterministic), NOT hand-painted. Local only.
Originals backed up once to shots-a02/before/ (never overwritten).
Usage: python3 tools/make_a02_regions.py [forest|desert|ruins|all]
Groups are non-overlapping file sets, safe to run in parallel.
"""
import importlib.util
import math
import os
import random
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "game", "assets", "sprites")
SHOTS = os.path.join(ROOT, "shots-a02")
BEFORE = os.path.join(SHOTS, "before")

spec = importlib.util.spec_from_file_location(
    "yasmina", os.path.join(ROOT, "tools", "make_v05_ground_variants_yasmina.py"))
Y = importlib.util.module_from_spec(spec)
spec.loader.exec_module(Y)
SS, FINAL, LETTERS, RECIPES = Y.SS, Y.FINAL, Y.LETTERS, Y.RECIPES

# cfg: ramp stops, target lum/std, cold pool colour, crack colour/strength,
# glow (crack glow colour+amount), plate_n/crack_w, ripple (wind lines),
# accent brush colours, fleck kind, shard tone base, seed.
FAM = {
 # ---- forest / marsh ----
 "forest_ground": dict(lum=48, std=13, seed=7100, plate_n=4, crack_w=4.5,
   crack=0.45, ripple=0.0, glow=None, fleck="glowcap", shard=(52,58,48),
   ramp=[(0,(16,22,20)),(.3,(28,38,32)),(.55,(44,54,42)),(.78,(66,74,54)),(1,(92,96,70))],
   cold=(26,36,44), crack_col=(10,14,12), accent=(120,110,70), patina=(64,96,70)),
 "marsh_mud": dict(lum=50, std=13, seed=7200, plate_n=4, crack_w=5.0,
   crack=0.5, ripple=0.4, glow=None, fleck="sparkle", shard=(70,62,50),
   ramp=[(0,(24,24,22)),(.3,(42,40,34)),(.55,(62,56,44)),(.78,(86,76,58)),(1,(112,98,74))],
   cold=(30,44,48), crack_col=(14,16,14), accent=(150,86,45), patina=(74,104,92)),
 "marsh_water": dict(lum=46, std=11, seed=7300, plate_n=3, crack_w=6.0,
   crack=0.18, ripple=1.0, glow=None, fleck="sparkle", shard=(56,64,58),
   ramp=[(0,(14,26,28)),(.3,(24,42,42)),(.55,(38,60,56)),(.78,(58,82,72)),(1,(88,110,94))],
   cold=(20,34,52), crack_col=(10,20,22), accent=(150,86,45), patina=(74,104,92)),
 "copper_salt_ground": dict(lum=54, std=13, seed=7400, plate_n=5, crack_w=4.5,
   crack=0.55, ripple=0.3, glow=None, fleck="salt", shard=(84,72,58),
   ramp=[(0,(30,28,26)),(.3,(52,44,36)),(.55,(76,62,46)),(.78,(104,84,60)),(1,(134,110,80))],
   cold=(36,44,50), crack_col=(18,16,14), accent=(168,96,50), patina=(80,116,100)),
 "poison_pool": dict(lum=44, std=11, seed=7500, plate_n=3, crack_w=6.0,
   crack=0.15, ripple=1.0, glow=((120,200,80),0.5), fleck="glowcap", shard=(50,66,44),
   ramp=[(0,(12,26,16)),(.3,(22,44,26)),(.55,(36,64,36)),(.78,(56,88,48)),(1,(86,118,64))],
   cold=(18,34,30), crack_col=(8,18,10), accent=(140,180,80), patina=(70,110,70)),
 # ---- desert / heights ----
 "sand": dict(lum=70, std=13, seed=8100, plate_n=4, crack_w=4.0,
   crack=0.35, ripple=1.2, glow=None, fleck="sparkle", shard=(110,88,64),
   ramp=[(0,(58,44,32)),(.3,(92,70,48)),(.55,(124,98,66)),(.78,(154,126,88)),(1,(184,156,114))],
   cold=(58,52,62), crack_col=(40,28,20), accent=(180,120,64), patina=(120,90,60)),
 "quicksand": dict(lum=62, std=11, seed=8200, plate_n=3, crack_w=6.0,
   crack=0.15, ripple=1.4, glow=None, fleck="sparkle", shard=(100,80,58),
   ramp=[(0,(44,34,28)),(.3,(72,54,40)),(.55,(100,76,54)),(.78,(128,100,70)),(1,(156,126,90))],
   cold=(52,48,58), crack_col=(34,26,20), accent=(170,112,60), patina=(110,84,56)),
 "mirage_pool": dict(lum=52, std=11, seed=8300, plate_n=3, crack_w=6.0,
   crack=0.12, ripple=1.2, glow=((110,190,220),0.45), fleck="sparkle", shard=(70,84,92),
   ramp=[(0,(20,34,44)),(.3,(34,54,66)),(.55,(52,78,92)),(.78,(76,106,122)),(1,(108,140,156))],
   cold=(24,38,60), crack_col=(14,26,34), accent=(150,190,210), patina=(90,130,140)),
 "shade_pool": dict(lum=42, std=11, seed=8400, plate_n=3, crack_w=6.0,
   crack=0.15, ripple=0.8, glow=((130,110,200),0.4), fleck="mote", shard=(58,54,72),
   ramp=[(0,(18,16,30)),(.3,(32,30,48)),(.55,(48,44,66)),(.78,(68,62,88)),(1,(94,88,116))],
   cold=(22,26,48), crack_col=(12,10,22), accent=(140,120,190), patina=(90,84,130)),
 "ice": dict(lum=74, std=13, seed=8500, plate_n=4, crack_w=4.5,
   crack=0.6, ripple=0.2, glow=((160,210,240),0.35), fleck="sparkle", shard=(120,134,146),
   ramp=[(0,(40,52,66)),(.3,(64,80,96)),(.55,(90,108,124)),(.78,(118,138,152)),(1,(150,170,182))],
   cold=(36,50,76), crack_col=(26,40,56), accent=(190,220,240), patina=(110,150,170)),
 "frost_rock": dict(lum=64, std=13.5, seed=8600, plate_n=4, crack_w=5.5,
   crack=0.65, ripple=0.0, glow=None, fleck="sparkle", shard=(96,104,112),
   ramp=[(0,(30,36,44)),(.3,(52,60,68)),(.55,(76,86,94)),(.78,(102,112,118)),(1,(132,142,146))],
   cold=(34,46,66), crack_col=(18,24,32), accent=(170,200,220), patina=(100,130,140)),
 "iron_stone": dict(lum=52, std=13.5, seed=8700, plate_n=4, crack_w=6.0,
   crack=0.7, ripple=0.0, glow=((255,116,36),0.25), fleck="ember", shard=(74,70,66),
   ramp=[(0,(22,24,28)),(.3,(40,42,46)),(.55,(60,60,62)),(.78,(84,82,80)),(1,(112,106,98))],
   cold=(30,38,52), crack_col=(14,14,18), accent=(160,92,50), patina=(96,80,60)),
 # ---- ruins / throne / waste / hub ----
 "drowned_water": dict(lum=48, std=11, seed=9100, plate_n=3, crack_w=6.5,
   crack=0.25, ripple=1.0, glow=None, fleck="sparkle", shard=(62,72,74),
   ramp=[(0,(16,28,34)),(.3,(28,46,52)),(.55,(44,66,70)),(.78,(64,90,92)),(1,(92,120,118))],
   cold=(22,36,56), crack_col=(12,22,28), accent=(150,120,80), patina=(74,104,92)),
 "void_floor": dict(lum=46, std=13, seed=9200, plate_n=3, crack_w=6.0,
   crack=0.75, ripple=0.0, glow=((150,90,230),0.65), fleck="mote", shard=(66,58,84),
   ramp=[(0,(18,17,24)),(.3,(34,32,42)),(.55,(52,50,62)),(.78,(74,70,84)),(1,(100,96,112))],
   cold=(24,26,52), crack_col=(10,8,20), accent=(160,120,220), patina=(100,80,150)),
 "waste_ash": dict(lum=60, std=13, seed=9300, plate_n=5, crack_w=4.5,
   crack=0.5, ripple=0.7, glow=None, fleck="ember", shard=(96,88,78),
   ramp=[(0,(32,30,30)),(.3,(56,52,48)),(.55,(80,74,66)),(.78,(106,98,86)),(1,(134,124,108))],
   cold=(44,48,58), crack_col=(20,18,18), accent=(150,110,76), patina=(100,96,84)),
 "ash_ground": dict(lum=56, std=13, seed=9400, plate_n=5, crack_w=4.5,
   crack=0.45, ripple=0.8, glow=((255,116,36),0.3), fleck="ember", shard=(84,76,70),
   ramp=[(0,(26,24,30)),(.3,(46,42,46)),(.55,(68,62,62)),(.78,(94,86,82)),(1,(122,112,102))],
   cold=(40,44,60), crack_col=(16,14,18), accent=(150,96,54), patina=(96,92,88)),
 "ember_rock": dict(lum=50, std=13.5, seed=9500, plate_n=5, crack_w=5.0,
   crack=0.7, ripple=0.0, glow=((255,116,36),0.9), fleck="ember", shard=(72,58,50),
   ramp=[(0,(20,16,18)),(.3,(38,30,28)),(.55,(58,46,40)),(.78,(82,66,54)),(1,(110,90,72))],
   cold=(34,36,50), crack_col=(12,10,12), accent=(180,100,50), patina=(110,74,50)),
}
GROUPS = {
 "forest": ["forest_ground", "marsh_mud", "marsh_water", "copper_salt_ground", "poison_pool"],
 "desert": ["sand", "quicksand", "mirage_pool", "shade_pool", "ice", "frost_rock", "iron_stone"],
 "ruins": ["drowned_water", "void_floor", "waste_ash", "ash_ground", "ember_rock"],
}
EDGE, EDGE_SOFT = Y.EDGE, Y.EDGE_SOFT


def paint(cfg, idx, shared, variant, recipe):
    rng = random.Random(cfg["seed"] + idx * 131)
    mf = lambda k: Y.mix_field(shared[k], variant[k])
    drift, mottle, streak = mf("drift"), mf("mottle"), mf("streak")
    cold_f, ember_f, copper_f, soot_f = mf("cold"), mf("ember"), mf("copper"), mf("soot")
    def amt(key, avg):
        return avg + (recipe[key] - avg) * EDGE
    t = drift * 0.38 + mottle * 0.62 + (streak - 0.5) * amt("streak", 0.20)
    t = t + (mottle - 0.5) * 0.10
    if cfg["ripple"]:
        yy, xx = np.mgrid[0:SS, 0:SS].astype(np.float32)
        phase = 2 * math.pi * (5 * xx / SS + 16 * yy / SS) + (drift - 0.5) * 9.0
        mask = Y.smoothstep(0.62, 0.30, t)
        t = t + np.sin(phase) * 0.034 * cfg["ripple"] * mask * (0.4 + 0.6 * EDGE)
    t = 0.5 + (t - 0.5) * 1.18
    t = 0.5 + (t - 0.5) * (0.84 + 0.16 * EDGE)
    img = Y.ramp_image(cfg["ramp"], np.clip(t, 0, 1))
    img = Y.blend(img, cfg["cold"],
                  Y.smoothstep(0.56, 0.24, cold_f) * amt("cold", 0.30) * 0.55
                  * (0.65 + 0.35 * EDGE))
    img = Y.blend(img, cfg["accent"],
                  Y.smoothstep(0.60, 0.86, copper_f) * 0.22 * amt("copper", 0.7) * EDGE_SOFT)
    img = Y.blend(img, (14, 11, 15),
                  Y.smoothstep(0.62, 0.88, soot_f) * 0.30 * amt("soot", 0.55) * EDGE_SOFT)
    # plates / cracks (material strength per family; water = faint joints)
    plate_n = max(2, cfg["plate_n"] + recipe["plate_delta"])
    d1, d2, pid, npts = Y.voronoi(rng, plate_n)
    edge_dist = d2 - d1
    crack_w = cfg["crack_w"] * recipe["crack_mul"]
    plate_tone = np.array([rng.uniform(0.90, 1.09) for _ in range(npts)],
                          dtype=np.float32)[pid]
    plate_tone = 1.0 + (plate_tone - 1.0) * (0.45 + 0.55 * EDGE)
    dome = 1.0 + (0.055 * Y.smoothstep(SS / plate_n * 0.55, 0.0, d1) - 0.02) * (0.3 + 0.7 * EDGE)
    img = img * (dome * plate_tone)[..., None]
    crack = (Y.smoothstep(crack_w, crack_w * 0.18, edge_dist + (mottle - 0.5) * crack_w * 1.5)
             * (0.45 + 0.55 * Y.smoothstep(0.30, 0.72, mottle)) * (0.38 + 0.62 * EDGE))
    hd1, hd2, _, _ = Y.voronoi(rng, plate_n * 2)
    hair = (Y.smoothstep(2.8, 0.6, (hd2 - hd1) + (mottle - 0.5) * 3.0)
            * Y.smoothstep(0.42, 0.75, mottle) * 0.30 * EDGE)
    img = Y.blend(img, cfg["crack_col"], hair * cfg["crack"])
    patina = Y.smoothstep(0.60, 0.85, copper_f) * 0.35
    crack_col = np.empty_like(img)
    for k in range(3):
        crack_col[..., k] = cfg["crack_col"][k] * (1 - patina) + cfg["patina"][k] * patina
    if cfg["glow"]:
        gcol, gamt = cfg["glow"]
        glow = Y.smoothstep(0.62, 0.88, ember_f) * amt("ember", 0.65) * gamt
        for k in range(3):
            crack_col[..., k] += gcol[k] * (0.42, 0.34, 0.26)[k] * glow
        spill = Y.smoothstep(crack_w * 3.4, crack_w, edge_dist) * glow
        for k in range(3):
            img[..., k] += gcol[k] * 0.055 * spill
    a = (crack * 0.80 * cfg["crack"])[..., None]
    img = img * (1 - a) + crack_col * a
    # pale worn band beside joints (ash/salt settled, path read)
    band = (Y.smoothstep(crack_w * 2.6, crack_w * 1.15, edge_dist)
            * (1 - Y.smoothstep(crack_w * 1.15, crack_w * 0.4, edge_dist)))
    img = Y.blend(img, cfg["ramp"][-1][1], band * 0.16 * cfg["crack"] * (0.6 + 0.4 * EDGE))
    return Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), "RGB")


def brushwork(img, cfg, seed, recipe):
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    pale, accent = cfg["ramp"][-1][1], cfg["accent"]
    for _ in range(110):
        kind = rng.random()
        col = pale if kind < 0.36 else accent if kind < 0.62 else cfg["cold"] if kind < 0.86 else (15, 12, 17)
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        rx = rng.uniform(36, 110); ry = rx * rng.uniform(0.24, 0.48)
        alpha = rng.randint(9, 24)
        Y.wrapped(lambda ox, oy, cx=cx, cy=cy, rx=rx, ry=ry, col=col, alpha=alpha:
                  d.ellipse([cx-rx+ox, cy-ry+oy, cx+rx+ox, cy+ry+oy], fill=col+(alpha,)))
    for _ in range(210):
        cx, cy = rng.uniform(30, SS-30), rng.uniform(30, SS-30)
        ang = math.radians(rng.uniform(-26, -6)); length = rng.uniform(26, 96)
        dx, dy = math.cos(ang)*length/2, math.sin(ang)*length/2
        kind = rng.random()
        col = pale if kind < 0.42 else accent if kind < 0.62 else cfg["crack_col"] if kind < 0.86 else cfg["patina"]
        alpha, width = rng.randint(10, 30), rng.randint(3, 9)
        Y.wrapped(lambda ox, oy, cx=cx, cy=cy, dx=dx, dy=dy, col=col, alpha=alpha, width=width:
                  d.line([cx-dx+ox, cy-dy+oy, cx+dx+ox, cy+dy+oy], fill=col+(alpha,), width=width))
    for _ in range(900):
        cx, cy = rng.uniform(0, SS), rng.uniform(0, SS)
        r = rng.uniform(1.6, 4.6); kind = rng.random()
        col = pale if kind < 0.38 else cfg["crack_col"] if kind < 0.72 else accent if kind < 0.88 else cfg["patina"]
        alpha = rng.randint(14, 42)
        Y.wrapped(lambda ox, oy, cx=cx, cy=cy, r=r, col=col, alpha=alpha:
                  d.ellipse([cx-r+ox, cy-r*0.7+oy, cx+r+ox, cy+r*0.7+oy], fill=col+(alpha,)))
    overlay = overlay.filter(ImageFilter.GaussianBlur(2.6))
    return Y.apply_overlay(img, overlay, 0.62 + 0.38 * EDGE)  # brushwork is wrapped/tileable; heavy border fade caused grid frames


def shards(img, cfg, seed, count):
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    base = cfg["shard"]
    for _ in range(count):
        cx, cy = rng.uniform(58, SS-58), rng.uniform(58, SS-58)
        r = rng.uniform(11, 26); n = rng.randint(5, 7); ang0 = rng.uniform(0, math.tau)
        poly = []
        for i in range(n):
            a = ang0 + i * math.tau / n + rng.uniform(-0.25, 0.25)
            rr = r * rng.uniform(0.62, 1.05)
            poly.append((cx + math.cos(a)*rr, cy + math.sin(a)*rr*0.76))
        f = rng.uniform(0.85, 1.2)
        fill = tuple(min(255, int(c*f)) for c in base) + (238,)
        d.ellipse([cx-r, cy-r*0.48+7, cx+r, cy+r*0.60+7], fill=(7, 5, 9, 118))
        d.polygon(poly, fill=fill)
        top = sorted(sorted(poly, key=lambda p: p[1])[:3], key=lambda p: p[0])
        d.line(top, fill=cfg["ramp"][-1][1] + (118,), width=5)
        d.ellipse([cx-r*0.42, cy-r*0.44, cx+r*0.26, cy-r*0.04], fill=(238, 222, 196, 40))
        if rng.random() < 0.45:
            gx, gy = cx + rng.uniform(-r, r)*0.5, cy - r*0.2
            d.ellipse([gx-4, gy-2.5, gx+4, gy+2.5], fill=cfg["accent"] + (130,))
    overlay = overlay.filter(ImageFilter.GaussianBlur(1.6))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


FLECKS = {"ember": ((255,116,36),(255,198,100)), "sparkle": ((210,230,240),(255,255,255)),
          "glowcap": ((110,220,170),(200,255,220)), "salt": ((240,235,220),(255,255,250)),
          "mote": ((170,130,240),(220,190,255))}


def flecks(img, cfg, seed, count):
    if count <= 0:
        return img
    rng = random.Random(seed)
    overlay = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    body, core = FLECKS[cfg["fleck"]]
    for _ in range(count):
        cx, cy = rng.uniform(52, SS-52), rng.uniform(52, SS-52)
        r = rng.uniform(2.4, 4.4)
        d.ellipse([cx-r*3.6, cy-r*3.6, cx+r*3.6, cy+r*3.6], fill=body+(30,))
        d.ellipse([cx-r, cy-r, cx+r, cy+r], fill=body+(215,))
        d.ellipse([cx-r*0.42, cy-r*0.42, cx+r*0.42, cy+r*0.42], fill=core+(255,))
    overlay = overlay.filter(ImageFilter.GaussianBlur(1.4))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def finish(img, cfg):
    # Uniform (no border mask): Yasmina's border-faded matching left a
    # visible frame/grid when ramp mean was far from target (A02 fields).
    small = img.resize((FINAL, FINAL), Image.LANCZOS)
    small = small.filter(ImageFilter.UnsharpMask(radius=1.2, percent=38, threshold=2))
    arr = np.array(small).astype(np.float64)
    w = np.array([0.2126, 0.7152, 0.0722])
    for _ in range(4):
        lum = np.clip(arr, 0, 255) @ w
        k = float(np.clip(cfg["std"] / max(lum.std(), 1e-6), 0.80, 1.40))
        mean = arr.mean(axis=(0, 1))
        arr = mean + (arr - mean) * k
        lum = np.clip(arr, 0, 255) @ w
        arr = arr * (cfg["lum"] / lum.mean())
    return Image.fromarray(np.clip(np.round(arr), 0, 255).astype(np.uint8), "RGB")


def make_family(name):
    cfg = FAM[name]
    shared = Y.make_fields(cfg["seed"])
    tiles = {}
    for idx, letter in enumerate(LETTERS):
        recipe = RECIPES[idx]
        variant = Y.make_fields(cfg["seed"] + 100 + idx * 17)
        img = paint(cfg, idx, shared, variant, recipe)
        img = brushwork(img, cfg, cfg["seed"] + 300 + idx * 17, recipe)
        img = shards(img, cfg, cfg["seed"] + 500 + idx * 17, recipe["shards"])
        img = flecks(img, cfg, cfg["seed"] + 700 + idx * 17, max(0, recipe["flecks"] - 2))
        tile = finish(img, cfg)
        if name in ("poison_pool", "shade_pool", "quicksand"):
            # combat_player.gd overwrites scale = zone.size/32 after _sprite,
            # so a 128px texture renders 4x too big (seen in desert shot).
            # 32px v05 keeps exact zone footprint, still painterly source.
            tile = tile.resize((32, 32), Image.LANCZOS)
        tiles[f"btv_tile_{name}_{letter}_v05.png"] = tile
    return tiles


def specials():
    """Runtime-loaded ground not in a-h families: hub wash (512px purple
    geometric wallpaper, seen bleeding into forest shot) and mx path tile
    (mechanical cobble scales). Repaint painterly, same names/sizes."""
    import copy
    cfg = copy.deepcopy(FAM["ash_ground"]); cfg["seed"] = 9600
    shared = Y.make_fields(cfg["seed"]); variant = Y.make_fields(cfg["seed"] + 100)
    img = paint(cfg, 0, shared, variant, RECIPES[7])
    img = brushwork(img, cfg, cfg["seed"] + 300, RECIPES[7])
    img = shards(img, cfg, cfg["seed"] + 500, 5)
    img = flecks(img, cfg, cfg["seed"] + 700, 3)
    # faint seal rings, covenant motif at low alpha (not wallpaper)
    ov = Image.new("RGBA", (SS, SS), (0, 0, 0, 0)); d = ImageDraw.Draw(ov)
    for cx, cy in [(128, 128), (384, 384)]:
        for r, a in [(86, 46), (64, 34), (30, 40)]:
            d.ellipse([cx-r, cy-r, cx+r, cy+r], outline=(196, 140, 84, a), width=5)
    ov = ov.filter(ImageFilter.GaussianBlur(2.0))
    img = Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")
    arr = np.array(img).astype(np.float64)
    lum = arr @ np.array([0.2126, 0.7152, 0.0722])
    arr = arr * (56.0 / lum.mean())
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(
        os.path.join(SPRITES, "btv_tile_hub_wash_v05.png"))
    print("wrote btv_tile_hub_wash_v05.png 512")
    cfg2 = copy.deepcopy(FAM["iron_stone"]); cfg2["seed"] = 9700; cfg2["lum"] = 63
    shared = Y.make_fields(cfg2["seed"]); variant = Y.make_fields(cfg2["seed"] + 100)
    img = paint(cfg2, 1, shared, variant, RECIPES[7])
    img = brushwork(img, cfg2, cfg2["seed"] + 300, RECIPES[7])
    img = shards(img, cfg2, cfg2["seed"] + 500, 4)
    finish(img, cfg2).save(os.path.join(SPRITES, "btv_mx_tile_path_v04.png"))
    print("wrote btv_mx_tile_path_v04.png 128")


def main():
    group = sys.argv[1] if len(sys.argv) > 1 else "all"
    fams = [f for g in GROUPS.values() for f in g] if group == "all" else GROUPS[group]
    os.makedirs(BEFORE, exist_ok=True)
    for fam in fams:
        for c in LETTERS:
            name = f"btv_tile_{fam}_{c}_v05.png"
            src, dst = os.path.join(SPRITES, name), os.path.join(BEFORE, name)
            if os.path.exists(src) and not os.path.exists(dst):
                shutil.copy2(src, dst); print("backup:", name)
            elif not os.path.exists(src):
                print("new file (no original):", name)
    for fam in fams:
        tiles = make_family(fam)
        for name, img in tiles.items():
            assert img.size in ((FINAL, FINAL), (32, 32))
            img.save(os.path.join(SPRITES, name))
        Y.FAMILIES[fam] = {"target_lum": FAM[fam]["lum"], "target_std": FAM[fam]["std"]}
        # seam check inline
        imgs = {c: np.array(tiles[f"btv_tile_{fam}_{c}_v05.png"]).astype(np.float64) for c in LETTERS}
        worst = max(max(np.abs(imgs[a][:, -1]-imgs[b][:, 0]).mean(),
                        np.abs(imgs[a][-1, :]-imgs[b][0, :]).mean())
                    for a in LETTERS for b in LETTERS)
        a = imgs["a"]; lum = a @ np.array([0.2126, 0.7152, 0.0722])
        print(f"{fam}: 8 tiles lum={lum.mean():.1f} std={lum.std():.1f} seam_worst={worst:.2f}")
    if group in ("all", "ruins"):
        specials()
    print("done", group)


if __name__ == "__main__":
    main()

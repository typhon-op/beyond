#!/usr/bin/env python3
"""Task B-assets pass (2026-12-29): boss move/death distinct frames,
biome tile seam/frame flattening, 60 item-icon medallions.
All procedural derivation from existing original art; no copied assets.
Deterministic (fixed seeds). Backs up every overwritten file first.
"""
import colorsys, hashlib, json, math, os, shutil, sys
from datetime import datetime, timezone
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.expanduser("~/workspace/graphic-design-office")
SP = os.path.join(ROOT, "game/assets/sprites")
TS = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
BACKUP = os.path.join(ROOT, "backups", f"fixremaining-b-{TS}")
manifest = {"timestamp_utc": TS, "backup_dir": BACKUP, "overwritten": [], "created": []}

BOSSES = ['albanna','alghawwas','almalik_alsabi','almarid','almutakabbir',
          'haris_aljisr','katib_alahd','nassaj_alzill','qabid_alramad','qalb_aljidhr']
BIOMES = ["ash_ground","scorched_ground","forest_ground","marsh_mud","marsh_water",
          "drowned_water","sand","copper_salt_ground","ice","frost_rock","iron_stone",
          "ember_rock","drowned_stone","void_floor","waste_ash"]

def sha(p):
    return hashlib.sha256(open(p,'rb').read()).hexdigest()

def backup(path):
    rel = os.path.relpath(path, ROOT)
    dst = os.path.join(BACKUP, rel)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copy2(path, dst)
    manifest["overwritten"].append({"file": rel, "sha256_before": sha(path),
                                    "bytes_before": os.path.getsize(path)})

def save(img, path, overwrite=True):
    if overwrite and os.path.exists(path):
        backup(path)
    img.save(path, optimize=True)
    rec = {"file": os.path.relpath(path, ROOT), "sha256_after": sha(path),
           "bytes_after": os.path.getsize(path), "size": list(img.size)}
    (manifest["created"] if not overwrite else manifest["overwritten"][-1:])[0].update(rec) \
        if overwrite else manifest["created"].append(rec)

# ---------- generic image helpers ----------
def remap(img, fx, fy):
    """Bilinear remap: out(x,y)=img(fx(x,y),fy(x,y)); fx,fy float arrays."""
    a = np.asarray(img).astype(np.float32)
    h, w = a.shape[:2]
    x0 = np.floor(fx).astype(int); y0 = np.floor(fy).astype(int)
    dx = (fx - x0)[..., None]; dy = (fy - y0)[..., None]
    def px(xx, yy):
        ok = (xx >= 0) & (xx < w) & (yy >= 0) & (yy < h)
        out = a[np.clip(yy,0,h-1), np.clip(xx,0,w-1)] * ok[..., None]
        return out
    return Image.fromarray(np.clip(
        px(x0,y0)*(1-dx)*(1-dy) + px(x0+1,y0)*dx*(1-dy) +
        px(x0,y0+1)*(1-dx)*dy + px(x0+1,y0+1)*dx*dy, 0, 255).astype(np.uint8), 'RGBA')

def grade(img, desat=0.0, dark=1.0, tint=None):
    a = np.asarray(img).astype(np.float32)
    lum = (0.299*a[...,0] + 0.587*a[...,1] + 0.114*a[...,2])[..., None]
    rgb = a[...,:3]*(1-desat) + lum*desat
    rgb *= dark
    if tint: rgb *= np.array(tint, np.float32)
    out = np.dstack([np.clip(rgb,0,255), a[...,3]])
    return Image.fromarray(out.astype(np.uint8), 'RGBA')

def echo(base, dx, dy, alpha=42):
    """Faint desaturated silhouette offset behind base (motion ghost)."""
    g = grade(base, desat=0.85, dark=0.55)
    a = np.asarray(g).astype(np.float32); a[...,3] *= alpha/255.0
    g = Image.fromarray(a.astype(np.uint8), 'RGBA')
    canvas = Image.new('RGBA', base.size, (0,0,0,0))
    canvas.alpha_composite(g, (dx, dy))
    canvas.alpha_composite(base, (0,0))
    return canvas

# ---------- 1. boss move/death ----------
def boss_frames(b):
    idle = Image.open(f"{SP}/btv_boss_{b}_idle_v04.png").convert('RGBA')
    death = Image.open(f"{SP}/btv_boss_{b}_death_1_v04.png").convert('RGBA')
    W, H = idle.size; feet = H - 2
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    lower = np.clip((yy - 0.62*H) / (0.38*H), 0, 1)  # legs/robe zone

    # move_1: stride A - lean +x at top, squash, lower body steps -x
    fx = xx - (feet-yy)*0.045 + lower*7 + 4
    fy = feet - (feet-yy)/0.965
    m1 = echo(remap(idle, fx, fy), -9, 2)
    # move_2: stride B - lean -x, stretch/bob up, lower body steps +x
    fx = xx + (feet-yy)*0.045 - lower*7 - 4
    fy = feet - (feet-yy)/1.025 - 3
    m2 = echo(remap(idle, fx, fy), 9, 2)

    # death_1: recoil - rotate about feet, desat/darken, sink
    ang = math.radians(-7); cx = W/2
    fx = cx + (xx-cx)*math.cos(ang) - (yy-feet)*math.sin(ang)
    fy = feet + (xx-cx)*math.sin(ang) + (yy-feet)*math.cos(ang) - 5
    d1 = grade(remap(idle, fx, fy), desat=0.45, dark=0.82)
    # death_2: existing ash pose, toppling other way + squash
    ang = math.radians(5)
    fx = cx + (xx-cx)*math.cos(ang) - (yy-feet)*math.sin(ang)
    fy = feet + (xx-cx)*math.sin(ang) + (yy-feet)*math.cos(ang)
    fy = feet - (feet-fy)/0.90
    d2 = grade(remap(death, fx, fy), desat=0.25, dark=0.90)
    # death_3: collapsed ash heap - strong squash/widen, dissolve top, ash mound
    fx = cx + (xx-cx)/1.14
    fy = feet - (feet-yy)/0.52
    d3 = grade(remap(death, fx, fy), desat=0.80, dark=0.68)
    a = np.asarray(d3).astype(np.float32)
    rng = np.random.default_rng(abs(hash(b)) % 100000)
    noise = np.asarray(Image.fromarray((rng.random((32,32))*255).astype(np.uint8))
                       .resize((W,H), Image.BILINEAR)).astype(np.float32)/255.0
    height_frac = np.clip((feet-yy)/(0.52*H), 0, 1)
    a[...,3] *= np.clip(1.15 - noise*height_frac*1.1, 0, 1)
    d3 = Image.fromarray(a.astype(np.uint8), 'RGBA')
    mound = Image.new('RGBA', (W,H), (0,0,0,0)); dr = ImageDraw.Draw(mound)
    for i,(mw,mh,al) in enumerate([(150,26,120),(110,18,150),(70,12,180)]):
        dr.ellipse([cx-mw/2, feet-mh+4, cx+mw/2, feet+4], fill=(66,60,55,al))
    mound = mound.filter(ImageFilter.GaussianBlur(3))
    base = Image.new('RGBA', (W,H), (0,0,0,0))
    base.alpha_composite(mound); base.alpha_composite(d3)
    for name, img in [('move_1',m1),('move_2',m2),('death_1',d1),('death_2',d2),('death_3',base)]:
        save(img, f"{SP}/btv_boss_{b}_{name}_v04.png")

# ---------- 2. biome tiles ----------
def tile_metrics(a):
    seam = max(np.abs(a[:,-1]-a[:,0]).mean(), np.abs(a[-1,:]-a[0,:]).mean())
    internal = (np.abs(np.diff(a,axis=1)).mean()+np.abs(np.diff(a,axis=0)).mean())/2
    lum = a.mean(2); c = lum[48:80,48:80].mean()
    edge = np.concatenate([lum[:10].ravel(),lum[-10:].ravel(),lum[:,:10].ravel(),lum[:,-10:].ravel()]).mean()
    return float(seam), float(internal), float(lum.mean()), float(abs(c-edge))

def fix_tiles():
    stats = {}
    for bi, b in enumerate(BIOMES):
        paths = [f"{SP}/btv_tile_{b}_{L}_v05.png" for L in "abcdefgh"]
        imgs = [np.asarray(Image.open(p).convert('RGB')).astype(np.float64) for p in paths]
        before = [tile_metrics(a) for a in imgs]
        cross_before = np.mean([np.abs(imgs[i][:,-1]-imgs[j][:,0]).mean()
                                for i in range(8) for j in range(8) if i!=j])
        # unique zero-mean periodic grain per biome (decorrelates duplicated bases)
        rng = np.random.default_rng(4100+bi*137)
        noise = rng.standard_normal((128,128))
        F = np.fft.rfft2(noise)
        fy = np.fft.fftfreq(128)[:,None]; fx = np.fft.rfftfreq(128)[None,:]
        r = np.sqrt(fx**2+fy**2)
        band = np.exp(-((r-0.09)**2)/(2*0.045**2))  # mid-frequency grain
        ang = bi*0.7  # distinct direction per biome
        band *= 0.65 + 0.35*np.cos(np.arctan2(fy,fx+1e-9)-ang)**2
        grain = np.fft.irfft2(F*band, s=(128,128)); grain /= grain.std()
        out = []
        for vi, a0 in enumerate(imgs):
            # toroidal roll per variant: slab/crack motif lands at a different
            # offset in each variant, breaking the aligned grid in mosaics
            a = np.roll(np.roll(a0, (vi*37+bi*13) % 128, axis=1),
                        (vi*53+bi*29) % 128, axis=0)
            res = np.empty_like(a)
            for ch in range(3):
                F = np.fft.rfft2(a[...,ch])
                # attenuate low frequencies (frame/vignette/slab motif), keep DC=mean
                att = 0.22 + 0.78*(1-np.exp(-(r/0.045)**2))
                att[0,0] = 1.0
                res[...,ch] = np.fft.irfft2(F*att, s=(128,128))
            # grain tinted slightly per biome channel weights, amp ~3.2 lum units
            wts = np.array([1.0,0.92,0.85]) if bi%3==0 else \
                  np.array([0.88,1.0,0.9]) if bi%3==1 else np.array([0.9,0.94,1.0])
            # variant-specific grain phase via roll (still periodic)
            g = np.roll(grain, (vi*29)%128, axis=1); g = np.roll(g, (vi*47)%128, axis=0)
            res += (g*3.2)[...,None]*wts
            out.append(res)
        # shared-edge profile: blend outer 10px toward biome-mean image so any
        # variant pair meets softly (cross-variant seam), ramp 0.85 -> 0
        target = np.mean(out, axis=0)
        d = np.minimum(np.minimum(np.arange(128), 127-np.arange(128))[:,None],
                       np.minimum(np.arange(128), 127-np.arange(128))[None,:])
        w = np.clip(0.85*(1-d/10.0), 0, 0.85)[...,None]
        final = []
        for res, a in zip(out, imgs):
            res = res*(1-w) + target*w
            # restore exact original mean per channel (luminance preserved)
            res += (a.mean((0,1)) - res.mean((0,1)))
            final.append(np.clip(np.round(res),0,255))
        out = final
        after = [tile_metrics(a) for a in out]
        cross_after = np.mean([np.abs(out[i][:,-1]-out[j][:,0]).mean()
                               for i in range(8) for j in range(8) if i!=j])
        for p, a in zip(paths, out):
            save(Image.fromarray(a.astype(np.uint8),'RGB'), p)
        stats[b] = {
            "mean_lum_before": round(float(np.mean([s[2] for s in before])),2),
            "mean_lum_after": round(float(np.mean([s[2] for s in after])),2),
            "frame_center_edge_before": round(float(np.mean([s[3] for s in before])),2),
            "frame_center_edge_after": round(float(np.mean([s[3] for s in after])),2),
            "wrap_seam_before": round(float(np.mean([s[0] for s in before])),2),
            "wrap_seam_after": round(float(np.mean([s[0] for s in after])),2),
            "cross_variant_seam_before": round(float(cross_before),2),
            "cross_variant_seam_after": round(float(cross_after),2),
            "internal_grad_after": round(float(np.mean([s[1] for s in after])),2),
        }
    return stats

# ---------- 3. item icons (60 generic fallbacks) ----------
# item -> (source icon, hue_shift_deg, badge, badge_color, ring_color)
# badges: diamond triangle crescent drop star cross ring bar leaf flame snow eye
BRONZE=(196,127,66); COPPER=(214,132,84); GOLD=(242,181,68); IRON=(150,160,175)
ICONS = {
 # mat_ -> ore generic (23)
 "mat_warm_ash":("shard",-20,"flame",(255,140,60),COPPER),
 "mat_smoke_thread":("shadow_silk",0,"crescent",(170,180,200),IRON),
 "mat_ember_iron":("ore",-25,"flame",(255,120,50),COPPER),
 "mat_cold_iron_bar":("ore",200,"bar",(170,205,235),IRON),
 "mat_salt":("mud_pearl",40,"diamond",(240,240,230),IRON),
 "mat_palm_wood":("wood",60,"leaf",(120,200,110),BRONZE),
 "mat_sand_hide":("shade_cloth",35,"triangle",(230,190,120),BRONZE),
 "mat_frost_wood":("darkwood",190,"snow",(170,220,255),IRON),
 "mat_iron_fang":("seal_nail",0,"triangle",(220,225,235),IRON),
 "mat_cold_chisel":("seal_nail",200,"bar",(170,205,235),IRON),
 "mat_drowned_wood":("darkwood",160,"drop",(110,200,200),IRON),
 "mat_sealed_hide":("shade_cloth",-15,"ring",(200,90,80),COPPER),
 "mat_lightning_scale":("pristine_gem",55,"star",(255,225,110),GOLD),
 "mat_void_wood":("darkwood",270,"diamond",(180,130,240),IRON),
 "mat_void_thread":("shadow_silk",270,"diamond",(180,130,240),IRON),
 "mat_whisper_page":("contract_page",250,"crescent",(190,170,240),IRON),
 "mat_waste_ash":("shard",30,"ring",(190,180,165),BRONZE),
 "mat_root_heart":("heat_heart",110,"leaf",(130,210,120),BRONZE),
 "mat_mirror_crystal":("ice_crystal",220,"eye",(190,225,255),IRON),
 "mat_salt_brine":("water_flask",150,"drop",(150,225,210),IRON),
 "mat_reed_silk":("reed",0,"leaf",(140,220,150),BRONZE),
 "mat_tide_ink":("contract_page",190,"drop",(110,190,230),IRON),
 "mat_root_small_heart":("fruit_ash",100,"leaf",(150,220,130),BRONZE),
 # inventory generic (4)
 "chain_cold":("seal_nail",200,"ring",(170,205,235),IRON),
 "scrap_copper":("ore",-10,"cross",(230,150,90),COPPER),
 "item_mirage_lens":("mud_pearl",190,"eye",(160,220,240),GOLD),
 "item_pet_food":("fruit_ash",20,"star",(255,200,110),BRONZE),
 # fish_ generic (8)
 "fish_ash":("fish_raw",30,"ring",(190,180,165),BRONZE),
 "fish_smoke":("fish_raw",0,"crescent",(170,180,200),IRON),
 "fish_memory":("fish_raw",250,"eye",(200,170,255),GOLD),
 "fish_copper":("fish_copper",0,"cross",(240,160,90),COPPER),
 "fish_mirage":("fish_raw",170,"diamond",(150,230,220),GOLD),
 "fish_ice":("fish_raw",195,"snow",(180,230,255),IRON),
 "fish_lightning":("fish_raw",55,"star",(255,230,110),GOLD),
 "fish_veil":("fish_raw",275,"crescent",(190,140,240),IRON),
 # food_ generic (8)
 "food_ash_fish":("fish_cooked",25,"ring",(200,185,165),BRONZE),
 "food_smoke_fish":("fish_cooked",0,"crescent",(175,185,205),IRON),
 "food_salt_cure":("fish_cooked",45,"diamond",(245,240,225),IRON),
 "food_ash_date":("fruit_ash",-15,"leaf",(190,160,110),BRONZE),
 "food_stuffed_date":("fruit_ash",15,"star",(255,205,110),GOLD),
 "food_frost_soup":("water_flask",200,"snow",(180,230,255),IRON),
 "food_lightning_fish":("fish_cooked",55,"star",(255,230,110),GOLD),
 "food_veil_fish":("fish_cooked",275,"crescent",(190,140,240),IRON),
 # armor_/helm_ generic (17)
 "armor_bridge_ash":("perk_defence",25,"ring",(220,170,110),COPPER),
 "helm_bridge_keeper":("perk_defence",10,"cross",(240,190,120),COPPER),
 "armor_shadow_cloak":("shade_cloth",265,"crescent",(175,140,240),IRON),
 "helm_veil":("perk_defence",270,"crescent",(190,150,245),IRON),
 "armor_salted_copper":("perk_defence",-12,"diamond",(245,245,235),COPPER),
 "helm_diver_mask":("perk_defence",170,"drop",(120,215,205),IRON),
 "armor_shade_cloth":("shade_cloth",240,"triangle",(170,155,230),IRON),
 "armor_marid":("perk_defence",35,"flame",(255,175,80),GOLD),
 "helm_marid":("perk_defence",30,"triangle",(255,160,70),GOLD),
 "armor_frost_fur":("frost_fur",0,"snow",(190,235,255),IRON),
 "armor_frost_iron":("perk_defence",200,"snow",(175,225,255),IRON),
 "helm_builder":("perk_defence",-5,"bar",(235,180,110),COPPER),
 "armor_archive":("contract_page",40,"eye",(235,210,150),GOLD),
 "helm_katib":("contract_page",20,"star",(240,220,160),GOLD),
 "armor_void":("perk_defence",280,"diamond",(185,135,245),IRON),
 "armor_nebula_cloak":("shade_cloth",255,"star",(210,180,255),GOLD),
 "armor_balcony":("perk_defence",215,"eye",(175,210,245),IRON),
}
assert len(ICONS) == 60, len(ICONS)

# target hue (deg) per item; -1 = keep source hue. DESAT = saturation scale.
TARGET_HUE = {
 "mat_warm_ash":25,"mat_smoke_thread":230,"mat_ember_iron":20,"mat_cold_iron_bar":210,
 "mat_salt":-1,"mat_palm_wood":-1,"mat_sand_hide":40,"mat_frost_wood":210,
 "mat_iron_fang":-1,"mat_cold_chisel":210,"mat_drowned_wood":180,"mat_sealed_hide":15,
 "mat_lightning_scale":50,"mat_void_wood":270,"mat_void_thread":270,"mat_whisper_page":260,
 "mat_waste_ash":-1,"mat_root_heart":110,"mat_mirror_crystal":200,"mat_salt_brine":175,
 "mat_reed_silk":-1,"mat_tide_ink":205,"mat_root_small_heart":100,"chain_cold":210,
 "scrap_copper":25,"item_mirage_lens":190,"item_pet_food":35,"fish_ash":-1,
 "fish_smoke":220,"fish_memory":270,"fish_copper":-1,"fish_mirage":175,"fish_ice":205,
 "fish_lightning":50,"fish_veil":275,"food_ash_fish":-1,"food_smoke_fish":220,
 "food_salt_cure":-1,"food_ash_date":-1,"food_stuffed_date":-1,"food_frost_soup":205,
 "food_lightning_fish":50,"food_veil_fish":275,"armor_bridge_ash":30,"helm_bridge_keeper":35,
 "armor_shadow_cloak":265,"helm_veil":270,"armor_salted_copper":25,"helm_diver_mask":180,
 "armor_shade_cloth":255,"armor_marid":40,"helm_marid":28,"armor_frost_fur":-1,
 "armor_frost_iron":205,"helm_builder":30,"armor_archive":-1,"helm_katib":-1,
 "armor_void":275,"armor_nebula_cloak":260,"armor_balcony":215}
DESAT = {"mat_root_heart":0.55,"mat_root_small_heart":0.55,"mat_waste_ash":0.3,"mat_smoke_thread":0.35,"fish_ash":0.25,"fish_smoke":0.35,
         "food_ash_fish":0.3,"food_smoke_fish":0.35,"mat_salt":0.4,"food_salt_cure":0.45}

def hue_shift(img, item):
    """Rotate glyph hue so its median saturated hue lands on TARGET_HUE."""
    target = TARGET_HUE.get(item, -1); sat_scale = DESAT.get(item, 0.88)
    a = np.asarray(img)
    hsv = np.asarray(Image.fromarray(a[...,:3]).convert('HSV')).astype(np.float32)
    if target >= 0:
        sat = hsv[...,1]; val = hsv[...,2]
        sel = (sat > 60) & (val > 40) & (a[...,3] > 10)
        if sel.sum() > 20:
            med = np.median(hsv[...,0][sel]) * 360.0/255.0
            hsv[...,0] = (hsv[...,0] + (target-med)*255.0/360.0) % 256
    hsv[...,1] = np.clip(hsv[...,1]*sat_scale, 0, 255)
    rgb = np.asarray(Image.fromarray(hsv.astype(np.uint8),'HSV').convert('RGB'))
    return Image.fromarray(np.dstack([rgb, a[...,3]]).astype(np.uint8), 'RGBA')

def draw_badge(dr, kind, cx, cy, r, color):
    dr.ellipse([cx-r-3,cy-r-3,cx+r+3,cy+r+3], fill=(24,22,28,235), outline=color+(255,), width=2)
    c = color+(255,)
    if kind=="diamond": dr.polygon([(cx,cy-r),(cx+r*0.7,cy),(cx,cy+r),(cx-r*0.7,cy)], fill=c)
    elif kind=="triangle": dr.polygon([(cx,cy-r),(cx+r,cy+r*0.8),(cx-r,cy+r*0.8)], fill=c)
    elif kind=="flame":
        dr.polygon([(cx,cy-r-2),(cx+r*0.8,cy+r*0.4),(cx+r*0.35,cy+r),(cx-r*0.35,cy+r),(cx-r*0.8,cy+r*0.4)], fill=c)
    elif kind=="crescent":
        dr.ellipse([cx-r,cy-r,cx+r,cy+r], fill=c)
        dr.ellipse([cx-r*0.25,cy-r,cx+r*1.15,cy+r], fill=(24,22,28,255))
    elif kind=="drop":
        dr.polygon([(cx,cy-r-2),(cx+r*0.75,cy+r*0.35),(cx-r*0.75,cy+r*0.35)], fill=c)
        dr.ellipse([cx-r*0.75,cy-r*0.1,cx+r*0.75,cy+r], fill=c)
    elif kind=="star":
        pts=[]
        for i in range(8):
            rr = r if i%2==0 else r*0.42; a=math.pi*i/4-math.pi/2
            pts.append((cx+rr*math.cos(a), cy+rr*math.sin(a)))
        dr.polygon(pts, fill=c)
    elif kind=="cross":
        dr.rectangle([cx-r*0.32,cy-r,cx+r*0.32,cy+r], fill=c)
        dr.rectangle([cx-r,cy-r*0.32,cx+r,cy+r*0.32], fill=c)
    elif kind=="snow":
        for i in range(3):
            a=math.pi*i/3; dx,dy=r*math.cos(a),r*math.sin(a)
            dr.line([cx-dx,cy-dy,cx+dx,cy+dy], fill=c, width=3)
    elif kind=="ring": dr.ellipse([cx-r,cy-r,cx+r,cy+r], outline=c, width=4)
    elif kind=="bar": dr.rectangle([cx-r,cy-r*0.45,cx+r,cy+r*0.45], fill=c)
    elif kind=="leaf":
        dr.polygon([(cx-r,cy+r),(cx-r*0.2,cy-r*0.6),(cx+r,cy-r),(cx+r*0.2,cy+r*0.6)], fill=c)
        dr.line([cx-r,cy+r,cx+r,cy-r], fill=(24,22,28,255), width=2)
    elif kind=="eye":
        dr.ellipse([cx-r-2,cy-r*0.62,cx+r+2,cy+r*0.62], outline=c, width=3)
        dr.ellipse([cx-r*0.35,cy-r*0.35,cx+r*0.35,cy+r*0.35], fill=c)

def make_icons():
    mapping = {}
    for item,(src,hue,badge,bcol,ring) in ICONS.items():
        src_img = Image.open(f"{SP}/btv_icon_{src}_v04.png").convert('RGBA')
        # extract inner glyph (inside medallion ring), tint, place on fresh disc
        glyph = src_img.crop((22,22,106,106)).resize((92,92), Image.LANCZOS)
        glyph = hue_shift(glyph, item)
        # circular mask for glyph
        mask = Image.new('L',(92,92),0); ImageDraw.Draw(mask).ellipse([0,0,92,92],fill=255)
        canvas = Image.new('RGBA',(128,128),(0,0,0,0)); dr = ImageDraw.Draw(canvas)
        dr.ellipse([4,4,124,124], fill=(26,24,30,255))
        canvas.paste(glyph,(18,18),mask)
        dr = ImageDraw.Draw(canvas)
        dr.ellipse([4,4,124,124], outline=ring+(255,), width=5)
        dr.ellipse([11,11,117,117], outline=tuple(int(c*0.55) for c in ring)+(255,), width=2)
        draw_badge(dr, badge, 96, 96, 13, bcol)
        name = f"btv_icon_item_{item}_v04.png"
        save(canvas, f"{SP}/{name}", overwrite=False)
        mapping[item] = {"file": name, "derived_from": f"btv_icon_{src}_v04.png",
                         "target_hue_deg": TARGET_HUE.get(item,-1), "badge": badge}
    return mapping

if __name__ == "__main__":
    os.makedirs(BACKUP, exist_ok=True)
    for b in BOSSES: boss_frames(b)
    tile_stats = fix_tiles()
    icon_map = make_icons()
    manifest["tile_stats"] = tile_stats
    manifest["icon_mapping"] = icon_map
    manifest["counts"] = {"overwritten": len(manifest["overwritten"]),
                          "created": len(manifest["created"])}
    with open(os.path.join(BACKUP,"manifest.json"),"w") as f:
        json.dump(manifest,f,indent=1)
    with open("/tmp/bassets/result.json","w") as f:
        json.dump({"backup":BACKUP,"tile_stats":tile_stats,
                   "counts":manifest["counts"]},f,indent=1)
    print(BACKUP, manifest["counts"])
    for b,s in tile_stats.items(): print(b,s)

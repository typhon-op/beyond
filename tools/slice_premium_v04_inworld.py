#!/usr/bin/env python3
"""Slice v04 painted sheets into IN-WORLD hero/NPC/mob/pet/mount sprites.
Deterministic, local only. Derived frames (bob/flip/tint/slash/hurt/ash) are
labelled as such in premium-integration.md; base poses are the painted cells.
Sizes: hero/NPC 128x192 (2x v02), mobs/pets/mounts 128x128 (2x v02).
Routing in main.gd scales v04 by 0.25 (from v01) / 0.5 (from v02): same footprint.
"""
from PIL import Image, ImageDraw, ImageEnhance, ImageOps
import numpy as np
from scipy import ndimage
import os, random

ROOT = '/home/hatch/workspace/graphic-design-office'
SPR = os.path.join(ROOT, 'game/assets/sprites')
count = 0

def remove_bg(im):
    # Silhouette matting: bright/saturated seed -> close -> fill holes -> largest
    # component. Plain dark-flood ate dark clothing/fur (hero opaque 5% -> 28%).
    a = np.asarray(im.convert('RGB')).astype(np.int16)
    lum = a.mean(axis=2); sat = a.max(axis=2) - a.min(axis=2)
    fg = (lum >= 52) | (sat >= 40)
    fg = ndimage.binary_closing(fg, iterations=5)
    fg = ndimage.binary_fill_holes(fg)
    lab, n = ndimage.label(fg)
    if n:
        sizes = ndimage.sum(fg, lab, range(1, n + 1))
        fg = lab == (1 + int(np.argmax(sizes)))
    fg = ndimage.binary_opening(fg, iterations=1)
    fg = ndimage.binary_fill_holes(fg)
    alpha = np.where(fg, 255, 0).astype(np.uint8)
    near = ndimage.binary_dilation(fg, iterations=2) & ~fg
    alpha[near] = 140
    return Image.fromarray(np.dstack([a.astype(np.uint8), alpha]), 'RGBA')


def fit(im, size, pad=4):
    im = im.copy(); bbox = im.getchannel('A').getbbox()
    if bbox: im = im.crop(bbox)
    im.thumbnail((size[0] - pad * 2, size[1] - pad * 2), Image.LANCZOS)
    canvas = Image.new('RGBA', size, (0, 0, 0, 0))
    canvas.alpha_composite(im, ((size[0] - im.width) // 2, size[1] - im.height - pad // 2))
    return canvas

def save(im, name):
    global count; count += 1
    im.save(os.path.join(SPR, name))

def bob(base, dy):
    out = Image.new('RGBA', base.size, (0, 0, 0, 0)); out.alpha_composite(base, (0, dy)); return out

def tint(base, rgb, amt=0.45):
    a = np.asarray(base).astype(np.float32)
    lum = a[..., :3].mean(axis=2, keepdims=True)
    col = np.array(rgb, dtype=np.float32).reshape(1, 1, 3)
    a[..., :3] = a[..., :3] * (1 - amt) + (lum * col / 128.0) * amt
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')

def hurt(base):
    ov = Image.new('RGBA', base.size, (255, 40, 30, 95))
    out = base.copy()
    out.alpha_composite(Image.composite(ov, Image.new('RGBA', base.size, (0, 0, 0, 0)), base.getchannel('A')))
    return out

def death(base, seed=0):
    out = ImageEnhance.Brightness(ImageEnhance.Color(base).enhance(0.25)).enhance(0.72)
    out = out.rotate(7, expand=False, resample=Image.BICUBIC)
    d = ImageDraw.Draw(out); rng = random.Random(seed)
    for _ in range(60):
        x, y = rng.randrange(base.width), rng.randrange(base.height // 2, base.height)
        d.ellipse([x, y, x + 3, y + 3], fill=(190, 180, 165, 150))
    return out

def slash(base, flip=False):
    out = base.transform(base.size, Image.AFFINE, (1, 0, 8 if flip else -8, 0, 1, 3), resample=Image.BICUBIC)
    d = ImageDraw.Draw(out); w, h = base.size
    for k in range(3):
        d.arc([10 + k * 6, 14 + k * 6, w - 10 - k * 6, h - 30 - k * 6],
              start=235 if flip else 300, end=125 if flip else 55,
              fill=(255, 190, 90, 220 - k * 55), width=6 - k * 2)
    return out

def ring(base):
    out = base.copy(); d = ImageDraw.Draw(out); w, h = base.size
    d.ellipse([8, h - 34, w - 8, h - 6], outline=(255, 60, 40, 235), width=5)
    d.ellipse([22, h - 28, w - 22, h - 10], outline=(255, 170, 60, 190), width=3)
    return out

# --- Hero + NPCs (same cell boxes as portrait slicer) ---
sheet = Image.open(f'{ROOT}/art-v04/hero-npc-v04.webp').convert('RGB'); W, H = sheet.size
boxes = {'hero': (0, 0, .25, .52), 'rasif': (.25, 0, .50, .52), 'qatir': (.50, 0, .75, .52),
         'barbur': (.75, 0, 1, .52), 'shuaa': (0, .50, .34, 1), 'salama': (.34, .50, .67, 1),
         'hajar': (.67, .50, 1, 1)}
bases = {}
for name, (x0, y0, x1, y1) in boxes.items():
    cell = sheet.crop((int(x0 * W), int(y0 * H), int(x1 * W), int(y1 * H)))
    bases[name] = fit(remove_bg(cell), (128, 192))

hero = bases['hero']
dirs = {'down': hero, 'right': hero, 'left': ImageOps.mirror(hero),
        'up': ImageEnhance.Brightness(ImageEnhance.Color(hero).enhance(0.55)).enhance(0.78)}
for dname, base in dirs.items():
    save(base, f'btv_char_hero_idle_{dname}_v04.png')
    save(bob(base, -3), f'btv_char_hero_idle_{dname}_2_v04.png')
    for i, dy in enumerate([0, -5, 0, -5], 1):
        save(bob(base, dy), f'btv_char_hero_walk_{dname}_{i}_v04.png')
    save(slash(base, flip=(dname == 'left')), f'btv_char_hero_attack_{dname}_v04.png')
save(hurt(hero), 'btv_char_hero_hurt_v04.png')
save(slash(hero), 'btv_char_hero_chop_1_v04.png'); save(bob(slash(hero), 4), 'btv_char_hero_chop_2_v04.png')
save(slash(hero), 'btv_char_hero_mine_1_v04.png'); save(bob(slash(hero), 4), 'btv_char_hero_mine_2_v04.png')
for i in (1, 2, 3):
    save(death(hero, i), f'btv_char_hero_death_{i}_v04.png')

for name in ['rasif', 'qatir', 'barbur', 'shuaa', 'salama', 'hajar']:
    base = bases[name]
    save(base, f'btv_npc_{name}_idle_v04.png')
    save(bob(base, -3), f'btv_npc_{name}_idle_2_v04.png')
    save(bob(base, 2), f'btv_npc_{name}_idle_3_v04.png')

# --- Mobs / pets / mounts: 4x4 grid cells ---
sheet = Image.open(f'{ROOT}/art-v04/mobs-pets-mounts-v04.webp').convert('RGB'); W, H = sheet.size
def cell(cx, ry):
    return fit(remove_bg(sheet.crop((cx * W // 4 + 6, ry * H // 4 + 6,
                                      (cx + 1) * W // 4 - 6, (ry + 1) * H // 4 - 6))), (128, 128))
painted = {  # direct painted cell -> mob file slug
    'frost_wolf': cell(0, 0), 'ayn_alzill': cell(1, 0), 'saratan_alnuhas': cell(2, 0),
    'bone_camel': cell(3, 0), 'difdaa_alatma': cell(0, 1), 'wahsh_altin': cell(1, 1),
}
# tint-derived variants for mob types with no painted cell (honest derivation)
derived = {
    'jamra_zahifa': ('saratan_alnuhas', (255, 110, 50)), 'raqis_aldukhan': ('ayn_alzill', (150, 120, 190)),
    'nafikh_aljamr': ('difdaa_alatma', (255, 140, 60)), 'nasij_saghir': ('ayn_alzill', (90, 160, 90)),
    'ghatis_saghir': ('difdaa_alatma', (70, 200, 190)), 'hamsa_saghira': ('ayn_alzill', (210, 200, 180)),
    'shade_thief': ('frost_wolf', (70, 60, 110)), 'haris_alsitar': ('wahsh_altin', (120, 110, 160)),
    'haris_alfaragh': ('ayn_alzill', (90, 140, 230)), 'jidhr_jai': ('wahsh_altin', (110, 170, 90)),
    'foundry_guard': ('wahsh_altin', (220, 140, 70)), 'iron_bear': ('wahsh_altin', (170, 180, 200)),
    'ice_sculptor': ('frost_wolf', (200, 235, 255)), 'heat_blower': ('difdaa_alatma', (255, 180, 80)),
    'sand_crawler': ('saratan_alnuhas', (230, 200, 140)), 'sayyad_alqasab': ('difdaa_alatma', (120, 210, 130)),
    'shahid_alhibr': ('ayn_alzill', (60, 60, 90)), 'thuban_albarq': ('ayn_alzill', (120, 200, 255)),
    'kalb_alahd': ('frost_wolf', (100, 90, 80)), 'ramad_mashi': ('bone_camel', (190, 185, 175)),
    'zill_al_arsh': ('frost_wolf', (150, 100, 230)),
}
mobs = dict(painted)
for slug, (src, rgb) in derived.items():
    mobs[slug] = tint(painted[src], rgb)
for i, (slug, base) in enumerate(sorted(mobs.items())):
    save(base, f'btv_mon_{slug}_idle_v04.png')
    save(bob(base, -4), f'btv_mon_{slug}_move_1_v04.png')
    save(bob(base, 3), f'btv_mon_{slug}_move_2_v04.png')
    save(ring(base), f'btv_mon_{slug}_telegraph_v04.png')
    save(hurt(base), f'btv_mon_{slug}_hurt_v04.png')
    save(death(base, i), f'btv_mon_{slug}_death_v04.png')

pets = {'ash_pup': cell(2, 1), 'shadow_owl': cell(3, 1), 'sahd_falcon': cell(0, 2),
        'frost_pup': tint(cell(2, 1), (170, 220, 255), 0.55),
        'copper_crab': tint(painted['saratan_alnuhas'], (230, 150, 90), 0.35)}
mounts = {'ash_horse': cell(1, 2), 'bone_camel': cell(2, 2),
          'iron_wolf': cell(3, 2), 'marsh_frog': cell(0, 3)}
for kind, table in [('pet', pets), ('mount', mounts)]:
    for slug, base in table.items():
        save(base, f'btv_{kind}_{slug}_idle_v04.png')
        save(bob(base, -4), f'btv_{kind}_{slug}_move_1_v04.png')
        save(bob(base, 3), f'btv_{kind}_{slug}_move_2_v04.png')

print(f'DONE inworld v04 sprites={count} hero_frames=35 npc={6*3} mobs={len(mobs)}x6 pets={len(pets)} mounts={len(mounts)}')

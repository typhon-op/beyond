#!/usr/bin/env python3
"""Beyond the Veil animation/polish batch: move/death frames derived from idle
sprites (bob/lean/squash + ash dissolve), hero mine/chop/death, NPC idle
variants, hand-drawn VFX. Palette: cold blue=safety, ember=danger."""
import os, random
from PIL import Image, ImageDraw, ImageEnhance

SPR = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
random.seed(42)
made = []

def load(name):
    return Image.open(os.path.join(SPR, name)).convert("RGBA")

def save(img, name):
    img.save(os.path.join(SPR, name)); made.append(name)

def shifted(img, dx=0, dy=0, sx=1.0, sy=1.0, bright=1.0, alpha=1.0):
    w, h = img.size
    nw, nh = max(1, round(w*sx)), max(1, round(h*sy))
    r = img.resize((nw, nh), Image.NEAREST)
    if bright != 1.0:
        r = ImageEnhance.Brightness(r).enhance(bright)
    if alpha != 1.0:
        a = r.split()[3].point(lambda v: int(v*alpha)); r.putalpha(a)
    out = Image.new("RGBA", (w, h), (0,0,0,0))
    out.alpha_composite(r, ((w-nw)//2+dx, h-nh+dy))  # feet anchored bottom
    return out

ASH = [(138,134,128,255),(90,86,82,255),(200,120,60,255),(70,180,220,255)]
def dissolve(img, frac, tint):
    """Keep bottom (1-frac) rows fading, scatter ash/ember particles above."""
    w, h = img.size
    out = img.copy(); px = out.load()
    cut = int(h*(1-frac))
    for y in range(h):
        for x in range(w):
            r,g,b,a = px[x,y]
            if a == 0: continue
            if y < cut - h*0.25:
                if random.random() < 0.92: px[x,y] = (0,0,0,0)
            elif y < cut:
                if random.random() < frac: px[x,y] = (0,0,0,0)
                else: px[x,y] = (r,g,b,int(a*(1-frac*0.6)))
            else:
                px[x,y] = (int(r*0.7+tint[0]*0.3), int(g*0.7+tint[1]*0.3),
                           int(b*0.7+tint[2]*0.3), int(a*(1-frac*0.4)))
    d = ImageDraw.Draw(out)
    for _ in range(int(26*frac)+6):
        x = random.randint(2, w-3); y = random.randint(max(0,cut-14), h-2)
        c = random.choice(ASH); d.point((x,y), fill=c)
        if random.random() < 0.4: d.point((x, y-1), fill=c)
    return out

# --- monsters + bosses: move_1/2, death_1..3 where missing ---
entities = sorted({f.rsplit('_idle_v01.png',1)[0] for f in os.listdir(SPR)
                   if f.endswith('_idle_v01.png') and (f.startswith('btv_mon_') or f.startswith('btv_boss_'))})
for base in entities:
    idle = load(base + '_idle_v01.png')
    if not os.path.exists(os.path.join(SPR, base+'_move_1_v01.png')):
        save(shifted(idle, dx=-1, dy=-1, sx=0.96, sy=1.03), base+'_move_1_v01.png')
        save(shifted(idle, dx=1, dy=0, sx=1.04, sy=0.96), base+'_move_2_v01.png')
    if not os.path.exists(os.path.join(SPR, base+'_death_1_v01.png')):
        tint = (200,120,60) if 'boss' in base else (138,134,128)
        for i, frac in enumerate((0.35, 0.65, 0.9), 1):
            save(dissolve(idle, frac, tint), f'{base}_death_{i}_v01.png')

# --- hero mine/chop (from attack frames + spark chips) + death ---
def spark(img, color, n=10):
    d = ImageDraw.Draw(img); w,h = img.size
    for _ in range(n):
        x = random.randint(w//2, w-3); y = random.randint(h//2, h-4)
        d.point((x,y), fill=color); d.point((x-1,y), fill=color)
    return img
for action, src, col in (('mine','btv_char_hero_attack_right_v01.png',(190,210,225,255)),
                         ('chop','btv_char_hero_attack_left_v01.png',(210,180,130,255))):
    base = load(src)
    save(spark(shifted(base, dy=-2, bright=1.05), col), f'btv_char_hero_{action}_1_v01.png')
    save(spark(shifted(base, dy=1, sx=1.03, sy=0.97), col, 16), f'btv_char_hero_{action}_2_v01.png')
hero = load('btv_char_hero_idle_down_v01.png')
save(shifted(hero, dy=6, sy=0.82, bright=0.85), 'btv_char_hero_death_1_v01.png')   # kneel/sink
save(shifted(hero, dy=12, sy=0.6, bright=0.7, alpha=0.8), 'btv_char_hero_death_2_v01.png')
save(dissolve(hero, 0.85, (70,180,220)), 'btv_char_hero_death_3_v01.png')          # cold-blue ash

# --- NPC idle variants: rasif idle_2 + idle_3 (blink/bob) for all ---
for npc in ('rasif','qatir','barbur','shuaa'):
    idle = load(f'btv_npc_{npc}_idle_v01.png')
    if not os.path.exists(os.path.join(SPR, f'btv_npc_{npc}_idle_2_v01.png')):
        save(shifted(idle, dy=-1), f'btv_npc_{npc}_idle_2_v01.png')
    save(shifted(idle, dy=1, sy=0.98, bright=0.94), f'btv_npc_{npc}_idle_3_v01.png')

# --- VFX hand-drawn 32x32 (48 for lightning/void) ---
def canvas(s=32): return Image.new("RGBA",(s,s),(0,0,0,0))
def vfx(name, fn, s=32):
    im = canvas(s); fn(ImageDraw.Draw(im), s); save(im, name)

def hit(d,s):
    c=s//2
    for dx,dy in ((0,-12),(9,-9),(12,0),(9,9),(0,12),(-9,9),(-12,0),(-9,-9)):
        d.line([(c,c),(c+dx,c+dy)], fill=(255,220,150,255), width=2)
    d.ellipse([c-4,c-4,c+4,c+4], fill=(255,240,200,255))
def hit2(d,s):
    c=s//2
    for dx,dy in ((0,-9),(7,-7),(9,0),(7,7),(0,9),(-7,7),(-9,0),(-7,-7)):
        d.line([(c+dx//2,c+dy//2),(c+dx,c+dy)], fill=(240,160,70,200), width=2)
def poison(d,s):
    for x,y,r in ((10,20,5),(20,14,6),(15,8,4),(23,23,3)):
        d.ellipse([x-r,y-r,x+r,y+r], outline=(110,220,90,255), width=2)
        d.point((x-1,y-2), fill=(200,255,180,255))
def poison2(d,s):
    for x,y,r in ((12,16,6),(21,20,5),(17,9,5)):
        d.ellipse([x-r,y-r,x+r,y+r], fill=(70,160,60,140), outline=(140,240,110,255), width=1)
def lightning(d,s):
    pts=[(26,2),(16,20),(23,20),(12,44),(30,18),(22,18),(32,2)]
    d.polygon(pts, fill=(250,240,160,255), outline=(120,200,255,255))
def lightning2(d,s):
    pts=[(24,4),(15,22),(21,22),(13,42),(28,20),(21,20),(29,4)]
    d.polygon(pts, fill=(255,255,220,255), outline=(160,220,255,255))
    for x,y in ((8,14),(38,26),(10,34)): d.point((x,y), fill=(180,230,255,255))
def frost(d,s):
    c=s//2
    for dx,dy in ((0,-13),(11,-7),(11,7),(0,13),(-11,7),(-11,-7)):
        d.line([(c,c),(c+dx,c+dy)], fill=(170,225,255,255), width=2)
        d.line([(c+dx,c+dy),(c+dx//2+3,c+dy//2)], fill=(220,245,255,255), width=1)
    d.ellipse([c-3,c-3,c+3,c+3], fill=(235,250,255,255))
def void(d,s):
    c=s//2
    for r,col in ((20,(90,40,160,255)),(14,(140,70,220,255)),(8,(30,10,50,255))):
        d.ellipse([c-r,c-r,c+r,c+r], outline=col, width=3)
    d.ellipse([c-4,c-4,c+4,c+4], fill=(5,0,12,255))
def void2(d,s):
    c=s//2
    for r,col in ((17,(120,60,200,255)),(11,(70,30,130,255))):
        d.arc([c-r,c-r,c+r,c+r], 20, 300, fill=col, width=3)
    d.ellipse([c-5,c-5,c+5,c+5], fill=(10,0,20,255))
def ember(d,s):
    for x,y in ((8,24),(14,16),(20,22),(24,10),(12,8)):
        d.ellipse([x-2,y-2,x+2,y+2], fill=(255,140,50,255))
        d.point((x,y), fill=(255,220,150,255))
def heal(d,s):
    c=s//2
    d.rectangle([c-2,6,c+2,26], fill=(120,230,200,255))
    d.rectangle([6,c-2,26,c+2], fill=(120,230,200,255))

for name,fn,s in [('btv_vfx_hit_1_v01.png',hit,32),('btv_vfx_hit_2_v01.png',hit2,32),
                  ('btv_vfx_poison_1_v01.png',poison,32),('btv_vfx_poison_2_v01.png',poison2,32),
                  ('btv_vfx_lightning_1_v01.png',lightning,48),('btv_vfx_lightning_2_v01.png',lightning2,48),
                  ('btv_vfx_frost_1_v01.png',frost,32),('btv_vfx_frost_2_v01.png',frost,32),
                  ('btv_vfx_void_1_v01.png',void,48),('btv_vfx_void_2_v01.png',void2,48),
                  ('btv_vfx_ember_burst_v01.png',ember,32),('btv_vfx_heal_v01.png',heal,32)]:
    vfx(name, fn, s)

# --- contact sheet (all anim/polish files, rerun-safe) ---
import glob
made = sorted(os.path.basename(f) for f in glob.glob(os.path.join(SPR,'btv_*_move_*_v01.png'))+glob.glob(os.path.join(SPR,'btv_*_death_*_v01.png'))+glob.glob(os.path.join(SPR,'btv_char_hero_mine_*_v01.png'))+glob.glob(os.path.join(SPR,'btv_char_hero_chop_*_v01.png'))+glob.glob(os.path.join(SPR,'btv_npc_*_idle_3_v01.png'))+glob.glob(os.path.join(SPR,'btv_vfx_*_v01.png')))
cols, cell, scale = 10, 68, 2
rows = (len(made)+cols-1)//cols
sheet = Image.new("RGBA",(cols*cell, rows*cell),(24,22,26,255))
for i,name in enumerate(made):
    im = load(name); im = im.resize((im.width*scale, im.height*scale), Image.NEAREST)
    if im.width>cell-4 or im.height>cell-4: im.thumbnail((cell-4,cell-4), Image.NEAREST)
    sheet.alpha_composite(im, ((i%cols)*cell+(cell-im.width)//2, (i//cols)*cell+(cell-im.height)//2))
sheet.save(os.path.join(SPR,'btv_preview_anim_polish_contact_sheet_v01.png'))
print(f"made {len(made)} assets for {len(entities)} entities; sheet {sheet.size}")
for n in made: print(n, load(n).size)

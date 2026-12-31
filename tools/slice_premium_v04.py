#!/usr/bin/env python3
"""Slice v04 painted sheets into game assets. Deterministic, local only."""
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter
import numpy as np
from scipy import ndimage
import os, math, random
ROOT='/home/hatch/workspace/graphic-design-office'
SPR=os.path.join(ROOT,'game/assets/sprites'); UI=os.path.join(ROOT,'game/assets/ui')
os.makedirs(UI,exist_ok=True)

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


def fit(im,size,pad=6):
    im=im.copy(); bbox=im.getchannel('A').getbbox()
    if bbox: im=im.crop(bbox)
    im.thumbnail((size[0]-pad*2,size[1]-pad*2),Image.LANCZOS)
    canvas=Image.new('RGBA',size,(0,0,0,0))
    canvas.alpha_composite(im,((size[0]-im.width)//2,size[1]-im.height-pad//2))
    return canvas

def save(im,name): im.save(os.path.join(SPR,name)); print(name,im.size)

# --- Bosses 5x2 ---
sheet=Image.open(f'{ROOT}/art-v04/bosses-v04.webp').convert('RGB')
slugs=['haris_aljisr','nassaj_alzill','alghawwas','almarid','albanna','katib_alahd','almalik_alsabi','almutakabbir','qabid_alramad','qalb_aljidhr']
W,H=sheet.size
for i,slug in enumerate(slugs):
    x0,y0=(i%5)*W//5,(i//5)*H//2
    cell=sheet.crop((x0+4,y0+4,x0+W//5-4,y0+H//2-4))
    base=fit(remove_bg(cell),(256,256))
    save(base,f'btv_boss_{slug}_idle_v04.png')
    # derived frames: attack=lunge+slash arc, hurt=red flash, telegraph=ring, death=ash/desat/tilt, move=bob
    atk=base.transform((256,256),Image.AFFINE,(1,0,-10,0,1,4),resample=Image.BICUBIC)
    d=ImageDraw.Draw(atk)
    for k in range(3): d.arc([28-k*7,30-k*7,238+k*7,225+k*7],start=300,end=55,fill=(255,190,90,220-k*55),width=7-k*2)
    save(atk,f'btv_boss_{slug}_attack_v04.png')
    hurt=base.copy(); ov=Image.new('RGBA',(256,256),(255,40,30,95)); hurt.alpha_composite(Image.composite(ov,Image.new('RGBA',(256,256),(0,0,0,0)),base.getchannel('A')))
    save(hurt,f'btv_boss_{slug}_hurt_v04.png')
    tel=base.copy(); d=ImageDraw.Draw(tel); d.ellipse([14,196,242,248],outline=(255,60,40,235),width=7); d.ellipse([34,206,222,240],outline=(255,170,60,190),width=4)
    save(tel,f'btv_boss_{slug}_telegraph_v04.png')
    death=ImageEnhance.Color(base).enhance(0.25); death=ImageEnhance.Brightness(death).enhance(0.72).rotate(7,expand=False,resample=Image.BICUBIC)
    d=ImageDraw.Draw(death); rng=random.Random(i)
    for _ in range(90): x,y=rng.randrange(256),rng.randrange(120,256); d.ellipse([x,y,x+3,y+3],fill=(190,180,165,150))
    save(death,f'btv_boss_{slug}_death_1_v04.png'); save(death,f'btv_boss_{slug}_death_2_v04.png'); save(death,f'btv_boss_{slug}_death_3_v04.png')
    for j,dy in enumerate([-5,3],1):
        mv=Image.new('RGBA',(256,256),(0,0,0,0)); mv.alpha_composite(base,(0,dy)); save(mv,f'btv_boss_{slug}_move_{j}_v04.png')
    # portrait for HUD/dialogue (no alpha removal, framed crop)
    port=cell.resize((192,192),Image.LANCZOS); port.save(os.path.join(UI,f'portrait_boss_{slug}_v04.png'))

# --- Hero/NPC portraits ---
sheet=Image.open(f'{ROOT}/art-v04/hero-npc-v04.webp').convert('RGB'); W,H=sheet.size
boxes={'hero':(0,0,.25,.52),'rasif':(.25,0,.50,.52),'qatir':(.50,0,.75,.52),'barbur':(.75,0,1,.52),'shuaa':(0,.50,.34,1),'salama':(.34,.50,.67,1),'hajar':(.67,.50,1,1)}
for name,(x0,y0,x1,y1) in boxes.items():
    cell=sheet.crop((int(x0*W),int(y0*H),int(x1*W),int(y1*H)))
    fit(remove_bg(cell),(192,256)).save(os.path.join(UI,f'portrait_{name}_v04.png'))
    cell.resize((192,192),Image.LANCZOS).save(os.path.join(UI,f'portrait_{name}_framed_v04.png'))
    print('portrait',name)

# --- Weapons icons: approximate cells ---
sheet=Image.open(f'{ROOT}/art-v04/weapons-v04.webp').convert('RGB'); W,H=sheet.size
weapons=[('frost_hammer',0,0),('builder_hammer',1,0),('storm_sword',2,0),('mirage_spear',3,0),('shadow_bow',4,0),
('staff_ash',0,1),('staff_ember',1,1),('staff_frost',2,1),('staff_lightning',3,1),
('staff_void',0,2),('staff_poison',1,2),('tome_poison',2,2),('tome_lightning',3,2)]
for name,cx,ry in weapons:
    cols=5 if ry==0 else 4
    cell=sheet.crop((cx*W//cols+3,ry*H//3+3,(cx+1)*W//cols-3,(ry+1)*H//3-3))
    save(fit(remove_bg(cell),(128,128)),f'btv_wpn_{name}_v04.png')

# --- Premium tiles from concept sheet: 8 biome panels, mirror-seamless 128px ---
sheet=Image.open(f'{ROOT}/premium-pass/tiles-props-icons-premium.webp').convert('RGB')
# panel bounds estimated from 1408x1760 sheet
xs=[(48,352),(368,672),(688,992),(1008,1312)]; ys=[(242,532),(562,852)]
biomes=[['ash_ground','ember_rock','forest_ground','marsh_mud'],['sand','ice','drowned_stone','void_floor']]
def seamless(im,size=128):
    im=im.resize((size,size),Image.LANCZOS)
    # cross-blend edges with wrapped copy for tileability
    a=np.asarray(im).astype(np.float32); wrap=np.roll(a,size//2,axis=(0,1))
    yy,xx=np.mgrid[0:size,0:size]
    w=np.minimum(np.minimum(xx,size-1-xx),np.minimum(yy,size-1-yy))/18.0; w=np.clip(w,0,1)[...,None]
    return Image.fromarray((a*w+wrap*(1-w)).astype(np.uint8))
for r,row in enumerate(biomes):
    for c,name in enumerate(row):
        x0,x1=xs[c]; y0,y1=ys[r]
        panel=sheet.crop((x0+8,y0+8,x1-8,y1-38))
        for v,suf in enumerate(['a','b','c']):
            crop=panel.crop((v*40,v*30,v*40+220,v*30+220)) if panel.width>260 else panel
            save(seamless(crop),f'btv_tile_{name}_{suf}_v04.png')
        save(seamless(panel),f'btv_tile_{name}_v04.png')
# aliases used by code paths
aliases={'scorched_ground':'ember_rock','copper_salt_ground':'marsh_mud','frost_rock':'ice','iron_stone':'drowned_stone','waste_ash':'ash_ground','marsh_water':'marsh_mud','drowned_water':'drowned_stone','sand':'sand'}
for alias,src in aliases.items():
    for suf in ['a','b','c','']:
        s=f'{SPR}/btv_tile_{src}_{suf}_v04.png' if suf else f'{SPR}/btv_tile_{src}_v04.png'
        d=f'{SPR}/btv_tile_{alias}_{suf}_v04.png' if suf else f'{SPR}/btv_tile_{alias}_v04.png'
        if os.path.exists(s): Image.open(s).save(d)

# --- Premium VFX 128px procedural painterly ---
def vfx(name,color,kind):
    S=256; im=Image.new('RGBA',(S,S),(0,0,0,0)); d=ImageDraw.Draw(im); rng=random.Random(name); cx=cy=S//2
    if kind=='ring':
        for r,w,a in [(105,16,90),(92,10,190),(78,5,255)]:
            d.ellipse([cx-r,cy-r//2,cx+r,cy+r//2],outline=color+(a,),width=w)
    elif kind=='bolt':
        pts=[(cx+20,15),(cx-35,115),(cx+5,115),(cx-25,240),(cx+55,95),(cx+15,95)]
        d.polygon(pts,fill=color+(235,)); d.line(pts+[pts[0]],fill=(255,255,255,220),width=4)
    elif kind=='burst':
        for i in range(28):
            ang=i/28*math.tau; r1,r2=18,rng.randrange(70,120)
            d.line([cx+math.cos(ang)*r1,cy+math.sin(ang)*r1,cx+math.cos(ang)*r2,cy+math.sin(ang)*r2],fill=color+(220,),width=rng.randrange(3,8))
    else: # orb/projectile with trail
        for i in range(14):
            x=cx-i*11; r=42-i*2; d.ellipse([x-r,cy-r,x+r,cy+r],fill=color+(max(20,190-i*13),))
        d.ellipse([cx-24,cy-24,cx+24,cy+24],fill=(255,255,255,235))
    im=im.filter(ImageFilter.GaussianBlur(1.2)).resize((128,128),Image.LANCZOS)
    save(im,name)
vfx('btv_vfx_hit_1_v04.png',(255,190,90),'burst'); vfx('btv_vfx_hit_2_v04.png',(255,120,60),'burst')
vfx('btv_vfx_ember_burst_v04.png',(255,110,40),'burst'); vfx('btv_vfx_nova_ring_v04.png',(255,170,70),'ring')
vfx('btv_vfx_lightning_1_v04.png',(140,210,255),'bolt'); vfx('btv_vfx_lightning_2_v04.png',(190,160,255),'bolt')
vfx('btv_vfx_frost_1_v04.png',(150,220,255),'burst'); vfx('btv_vfx_frost_2_v04.png',(190,240,255),'ring')
vfx('btv_vfx_poison_1_v04.png',(120,230,90),'burst'); vfx('btv_vfx_poison_2_v04.png',(80,200,70),'ring')
vfx('btv_vfx_void_1_v04.png',(170,110,255),'ring'); vfx('btv_vfx_void_2_v04.png',(120,70,220),'burst')
vfx('btv_vfx_heal_v04.png',(120,255,170),'ring'); vfx('btv_fx_ember_projectile_v04.png',(255,130,50),'orb')
for elem,col in [('ash',(200,190,175)),('ember',(255,130,50)),('frost',(150,220,255)),('heat',(255,180,70)),('lightning',(150,210,255)),('poison',(120,230,90)),('shadow',(150,120,220)),('void',(180,110,255))]:
    vfx(f'btv_vfx_proj_{elem}_v04.png',col,'orb')
print('DONE')

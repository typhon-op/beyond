#!/usr/bin/env python3
"""Lucas 2026-12-29: NPCs incomplete + mobs not top-down + VF quality match.
1) Hero/NPC: re-matte from painted sheet with row-silhouette fill (dark robes
   were eaten by luminance matting -> missing legs). Complete bodies.
2) Mobs/bosses/pets/mounts v04: 3/4 top-down foreshorten (squash Y 0.80),
   top-light gradient, dark outline, feet anchored bottom-center.
3) Original vegetation sprites: grass tufts, flowers, rocks, bush (soft painted).
Deterministic, local, original art only."""
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageOps
import numpy as np
from scipy import ndimage
import os, glob, random, math

ROOT='/home/hatch/workspace/graphic-design-office'
SPR=os.path.join(ROOT,'game/assets/sprites')

def matte_complete(cell):
    a=np.asarray(cell.convert('RGB')).astype(np.int16)
    lum=a.mean(axis=2); sat=a.max(axis=2)-a.min(axis=2)
    seed=(lum>=40)|(sat>=34)
    seed=ndimage.binary_closing(seed,iterations=3)
    lab,n=ndimage.label(seed)
    if n:
        sizes=ndimage.sum(seed,lab,range(1,n+1))
        keep=np.where(sizes>0.015*sizes.max())[0]+1
        seed=np.isin(lab,keep)
    # row-silhouette fill: solid body between leftmost/rightmost seed per row
    fg=np.zeros_like(seed)
    rows=np.where(seed.any(axis=1))[0]
    spans={}
    for y in rows:
        xs=np.where(seed[y])[0]
        spans[y]=(xs.min(),xs.max())
    # smooth spans (median-ish) to avoid spikes from weapons/lanterns
    ys=sorted(spans)
    for i,y in enumerate(ys):
        lo=[spans[yy][0] for yy in ys[max(0,i-4):i+5]]
        hi=[spans[yy][1] for yy in ys[max(0,i-4):i+5]]
        l=int(np.median(lo)); r=int(np.median(hi))
        # keep true extremes if close to smoothed (hands/weapons)
        l=min(l,spans[y][0]+6); r=max(r,spans[y][1]-6)
        fg[y,l:r+1]=True
    fg|=seed
    # remove dark background slabs far from any seed (bow/arm gaps)
    dist=ndimage.distance_transform_edt(~seed)
    fg&=~((dist>22)&(lum<42)&(sat<36))
    fg=ndimage.binary_closing(fg,iterations=2)
    fg=ndimage.binary_fill_holes(fg)
    # drop ground-shadow rows: bottom rows much wider than boots row above
    alpha=np.where(fg,255,0).astype(np.uint8)
    im=Image.fromarray(np.dstack([a.astype(np.uint8),alpha]),'RGBA')
    return im

def outline(im, color=(18,14,10,255), px=2):
    a=np.asarray(im.getchannel('A'))>40
    dil=ndimage.binary_dilation(a,iterations=px)
    ring=dil&~a
    out=np.asarray(im).copy()
    out[ring]=color
    return Image.fromarray(out,'RGBA')

def fit(im,size,pad=3):
    bb=im.getchannel('A').getbbox()
    if bb: im=im.crop(bb)
    im.thumbnail((size[0]-pad*2,size[1]-pad*2),Image.LANCZOS)
    canvas=Image.new('RGBA',size,(0,0,0,0))
    canvas.alpha_composite(im,((size[0]-im.width)//2,size[1]-im.height-pad//2))
    return canvas

def bob(base,dy):
    out=Image.new('RGBA',base.size,(0,0,0,0)); out.alpha_composite(base,(0,dy)); return out
def hurt(base):
    ov=Image.new('RGBA',base.size,(255,40,30,95))
    out=base.copy(); out.alpha_composite(Image.composite(ov,Image.new('RGBA',base.size,(0,0,0,0)),base.getchannel('A'))); return out
def death(base,seed=0):
    out=ImageEnhance.Brightness(ImageEnhance.Color(base).enhance(0.25)).enhance(0.72)
    out=out.rotate(7,expand=False,resample=Image.BICUBIC)
    d=ImageDraw.Draw(out); rng=random.Random(seed)
    for _ in range(60):
        x,y=rng.randrange(base.width),rng.randrange(base.height//2,base.height)
        d.ellipse([x,y,x+3,y+3],fill=(190,180,165,150))
    return out
def slash(base,flip=False):
    out=base.transform(base.size,Image.AFFINE,(1,0,8 if flip else -8,0,1,3),resample=Image.BICUBIC)
    d=ImageDraw.Draw(out); w,h=base.size
    for k in range(3):
        d.arc([10+k*6,14+k*6,w-10-k*6,h-30-k*6],start=235 if flip else 300,end=125 if flip else 55,
              fill=(255,190,90,220-k*55),width=6-k*2)
    return out

# --- 1) hero + NPC complete bodies ---
sheet=Image.open(f'{ROOT}/art-v04/hero-npc-v04.webp').convert('RGB'); W,H=sheet.size
boxes={'hero':(0,0,.25,.52),'rasif':(.25,0,.50,.52),'qatir':(.50,0,.75,.52),'barbur':(.75,0,1,.52),
       'shuaa':(0,.50,.34,1),'salama':(.34,.50,.67,1),'hajar':(.67,.50,1,1)}
bases={}
for name,(x0,y0,x1,y1) in boxes.items():
    cell=sheet.crop((int(x0*W),int(y0*H),int(x1*W),int(y1*H)))
    bases[name]=outline(fit(matte_complete(cell),(128,192)))
hero=bases['hero']
dirs={'down':hero,'right':hero,'left':ImageOps.mirror(hero),
      'up':ImageEnhance.Brightness(ImageEnhance.Color(hero).enhance(0.55)).enhance(0.78)}
count=0
for dname,base in dirs.items():
    for nm,im in [(f'btv_char_hero_idle_{dname}_v04.png',base),
                  (f'btv_char_hero_idle_{dname}_2_v04.png',bob(base,-3)),
                  (f'btv_char_hero_attack_{dname}_v04.png',slash(base,flip=(dname=='left')))]:
        im.save(os.path.join(SPR,nm)); count+=1
    for i,dy in enumerate([0,-5,0,-5],1):
        bob(base,dy).save(os.path.join(SPR,f'btv_char_hero_walk_{dname}_{i}_v04.png')); count+=1
hurt(hero).save(os.path.join(SPR,'btv_char_hero_hurt_v04.png'))
slash(hero).save(os.path.join(SPR,'btv_char_hero_chop_1_v04.png')); bob(slash(hero),4).save(os.path.join(SPR,'btv_char_hero_chop_2_v04.png'))
slash(hero).save(os.path.join(SPR,'btv_char_hero_mine_1_v04.png')); bob(slash(hero),4).save(os.path.join(SPR,'btv_char_hero_mine_2_v04.png'))
for i in (1,2,3): death(hero,i).save(os.path.join(SPR,f'btv_char_hero_death_{i}_v04.png'))
count+=8
for name in ['rasif','qatir','barbur','shuaa','salama','hajar']:
    base=bases[name]
    base.save(os.path.join(SPR,f'btv_npc_{name}_idle_v04.png'))
    bob(base,-3).save(os.path.join(SPR,f'btv_npc_{name}_idle_2_v04.png'))
    bob(base,2).save(os.path.join(SPR,f'btv_npc_{name}_idle_3_v04.png')); count+=3
print('hero/npc frames',count)

# --- 2) mobs/bosses/pets/mounts 3/4 top-down foreshorten ---
def topdown(im):
    bb=im.getchannel('A').getbbox()
    if bb: im=im.crop(bb)
    w,h=im.size
    im=im.resize((w,max(8,int(h*0.80))),Image.LANCZOS)  # foreshorten: seen from above-front
    # top-light: brighten upper body, shade lower (ground-facing)
    a=np.asarray(im).astype(np.float32)
    grad=np.linspace(1.14,0.82,a.shape[0]).reshape(-1,1,1)
    a[...,:3]=np.clip(a[...,:3]*grad,0,255)
    im=Image.fromarray(a.astype(np.uint8),'RGBA')
    im=outline(im,px=2)
    return im
mcount=0
for pat in [] if os.environ.get('SKIP_MOBS') else ['btv_mon_*_v04.png','btv_boss_*_v04.png','btv_pet_*_v04.png','btv_mount_*_v04.png']:
    for p in sorted(glob.glob(os.path.join(SPR,pat))):
        im=Image.open(p).convert('RGBA')
        canvas_size=im.size
        td=topdown(im)
        # fit back into original canvas, feet bottom-center, slight scale-up to fill
        td.thumbnail((canvas_size[0]-4,canvas_size[1]-4),Image.LANCZOS)
        canvas=Image.new('RGBA',canvas_size,(0,0,0,0))
        canvas.alpha_composite(td,((canvas_size[0]-td.width)//2,canvas_size[1]-td.height-2))
        canvas.save(p); mcount+=1
print('mob/boss/pet/mount foreshortened',mcount)

# --- 3) original vegetation / rock sprites (soft painted, 128px) ---
rng=random.Random(20261229)
def veg_grass(hue_shift=0):
    im=Image.new('RGBA',(128,128),(0,0,0,0)); d=ImageDraw.Draw(im)
    for _ in range(46):
        x=64+rng.gauss(0,26); y=112+rng.gauss(0,6); h=rng.uniform(26,58); lean=rng.gauss(0,10)
        g=rng.randint(52,92)+hue_shift; col=(int(g*0.62),g,42,235)
        d.line([x,y,x+lean,y-h],fill=col,width=3)
        d.line([x,y,x+lean*1.6,y-h*0.7],fill=(col[0]+18,col[1]+22,60,220),width=2)
    return im.filter(ImageFilter.GaussianBlur(0.6))
def veg_flowers():
    im=veg_grass(); d=ImageDraw.Draw(im)
    for _ in range(16):
        x=64+rng.gauss(0,30); y=104+rng.gauss(0,14); r=rng.uniform(3,6)
        col=rng.choice([(240,230,240,255),(245,200,90,255),(230,150,170,255),(200,190,250,255)])
        for k in range(5):
            ang=k*TAU if False else k*1.256
            d.ellipse([x+math.cos(ang)*r-r*0.7,y+math.sin(ang)*r*0.6-r*0.5,x+math.cos(ang)*r+r*0.7,y+math.sin(ang)*r*0.6+r*0.5],fill=col)
        d.ellipse([x-2,y-2,x+2,y+2],fill=(250,220,120,255))
    return im
def veg_rock():
    im=Image.new('RGBA',(128,128),(0,0,0,0)); d=ImageDraw.Draw(im)
    for cx,cy,rx,ry in [(64,92,44,30),(40,100,26,18),(90,102,24,16)]:
        d.ellipse([cx-rx,cy-ry,cx+rx,cy+ry],fill=(96,92,88,255))
        d.ellipse([cx-rx*0.8,cy-ry*1.05,cx+rx*0.55,cy+ry*0.35],fill=(138,132,124,255))
        d.ellipse([cx-rx*0.45,cy-ry*0.95,cx+rx*0.1,cy-ry*0.25],fill=(172,166,156,255))
    return im.filter(ImageFilter.GaussianBlur(0.8))
def veg_bush():
    im=Image.new('RGBA',(128,128),(0,0,0,0)); d=ImageDraw.Draw(im)
    for _ in range(60):
        x=64+rng.gauss(0,28); y=84+rng.gauss(0,20); r=rng.uniform(10,24)
        g=rng.randint(42,78); d.ellipse([x-r,y-r*0.75,x+r,y+r*0.75],fill=(g//2,g,48,240))
    for _ in range(24):
        x=64+rng.gauss(0,26); y=72+rng.gauss(0,16); r=rng.uniform(5,11)
        d.ellipse([x-r,y-r*0.7,x+r,y+r*0.7],fill=(58,96,54,235))
    return im.filter(ImageFilter.GaussianBlur(0.7))
def veg_moss():
    im=Image.new('RGBA',(128,128),(0,0,0,0)); d=ImageDraw.Draw(im)
    for _ in range(36):
        x=64+rng.gauss(0,34); y=64+rng.gauss(0,26); rx=rng.uniform(12,30); ry=rx*0.45
        g=rng.randint(46,80); d.ellipse([x-rx,y-ry,x+rx,y+ry],fill=(g//2,g,52,110))
    return im.filter(ImageFilter.GaussianBlur(3))
veg={'grass_a':veg_grass(),'grass_b':veg_grass(-18),'flowers':veg_flowers(),'rock':veg_rock(),'bush':veg_bush(),'moss':veg_moss()}
for name,im in veg.items():
    im.save(os.path.join(SPR,f'btv_prop_veg_{name}_v05.png'))
print('veg sprites',len(veg))

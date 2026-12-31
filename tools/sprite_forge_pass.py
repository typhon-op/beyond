#!/usr/bin/env python3
"""Agent Sprite Forge pass: icon optical normalization, tome/weapon variants,
shared tile edge profile. Existing art only, deterministic."""
from PIL import Image, ImageEnhance, ImageFilter, ImageDraw
import os, colorsys, shutil, glob
ROOT=os.path.expanduser('~/workspace/graphic-design-office')
SPR=os.path.join(ROOT,'game/assets/sprites')
BK=os.path.join(ROOT,'backups/sprite-forge-20261229T150615Z/assets')
os.makedirs(BK,exist_ok=True)
def backup(p):
    d=os.path.join(BK,os.path.basename(p))
    if not os.path.exists(d): shutil.copy2(p,d)
def save_import(p):
    imp=p+'.import'
    if os.path.exists(imp): return
    src=os.path.join(SPR,'btv_wpn_tome_lightning_v04.png.import')
    if os.path.exists(src):
        txt=open(src).read().replace('btv_wpn_tome_lightning_v04.png',os.path.basename(p))
        open(imp,'w').write(txt)
# 1 icons v01 -> v04 128 optical normalized with bronze ring
n=0
for p in glob.glob(os.path.join(SPR,'btv_icon_*_v01.png')):
    out=p.replace('_v01.png','_v04.png')
    if os.path.exists(out): continue
    im=Image.open(p).convert('RGBA'); bbox=im.getchannel('A').getbbox()
    if not bbox: continue
    crop=im.crop(bbox); crop.thumbnail((92,92),Image.LANCZOS)
    # enlarge small glyphs
    scale=min(92/crop.width,92/crop.height)
    if scale>1: crop=crop.resize((int(crop.width*scale),int(crop.height*scale)),Image.NEAREST)
    canvas=Image.new('RGBA',(128,128),(0,0,0,0)); d=ImageDraw.Draw(canvas)
    d.ellipse((4,4,124,124),fill=(24,18,14,235),outline=(176,132,62,255),width=5)
    d.ellipse((12,12,116,116),outline=(92,66,34,255),width=2)
    canvas.alpha_composite(crop,((128-crop.width)//2,(128-crop.height)//2))
    canvas.save(out); save_import(out); n+=1
print('icons',n)
# 2 tomes recolored from painted tome
def recolor(src,out,hue,sat=1.0,val=1.0):
    im=Image.open(src).convert('RGBA'); px=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,a=px[x,y]
            if a==0: continue
            h,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255)
            if s>0.12:
                r2,g2,b2=colorsys.hsv_to_rgb(hue,min(1,s*sat),min(1,v*val))
                px[x,y]=(int(r2*255),int(g2*255),int(b2*255),a)
    im.save(out); save_import(out)
tomes={'ash':(0.08,0.35,0.9),'ember':(0.05,1.1,1.05),'frost':(0.55,0.8,1.05),'heat':(0.02,1.15,1.1),'shadow':(0.75,0.7,0.75),'void':(0.82,0.9,0.85)}
for k,(h,s,v) in tomes.items():
    recolor(os.path.join(SPR,'btv_wpn_tome_lightning_v04.png'),os.path.join(SPR,f'btv_wpn_tome_{k}_v04.png'),h,s,v)
print('tomes',len(tomes))
# weapon tint variants
variants=[('storm_sword','cold_sword',0.55),('storm_sword','void_blade',0.82),('storm_sword','salt_sword',0.12),('mirage_spear','reed_spear',0.30),('builder_hammer','judge_hammer',0.10),('staff_ash','staff_root',0.30),('staff_void','staff_shadow',0.75),('staff_ember','staff_heat',0.02),('staff_lightning','staff_tower',0.13)]
for src,out,h in variants:
    sp=os.path.join(SPR,f'btv_wpn_{src}_v04.png')
    if os.path.exists(sp): recolor(sp,os.path.join(SPR,f'btv_wpn_{out}_v04.png'),h,0.9,1.0)
print('weapons',len(variants))
# 3 tiles shared edge: blend outer 10px toward family mean edge colour
families={}
for p in glob.glob(os.path.join(SPR,'btv_tile_*_v05.png')):
    base=os.path.basename(p); fam='_'.join(base.split('_')[:-2]); families.setdefault(fam,[]).append(p)
changed=0
for fam,files in families.items():
    if len(files)<2: continue
    # mean colour
    cols=[]
    for p in files:
        im=Image.open(p).convert('RGB'); cols.append(im.resize((1,1)).getpixel((0,0)))
    mean=tuple(sum(c[i] for c in cols)//len(cols) for i in range(3))
    for p in files:
        backup(p); im=Image.open(p).convert('RGBA'); w,h=im.size; px=im.load()
        for y in range(h):
            for x in range(w):
                d=min(x,y,w-1-x,h-1-y)
                if d<10:
                    t=(10-d)/10*0.45; r,g,b,a=px[x,y]
                    px[x,y]=(int(r*(1-t)+mean[0]*t),int(g*(1-t)+mean[1]*t),int(b*(1-t)+mean[2]*t),a)
        im.save(p); changed+=1
print('tiles',changed,'families',len(families))

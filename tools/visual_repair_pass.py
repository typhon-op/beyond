#!/usr/bin/env python3
"""Visual repair (Lucas, both screenshots): fix at asset source.
Pale jagged rocks/nodes, grey slab vs dark scorched tiles, flat bushes,
sticker vegetation, bright cobble path, pale signpost, orange decals."""
from PIL import Image, ImageFilter
import glob, os, random
S='game/assets/sprites/'
random.seed(29)
def save(im,p): im.save(p); print('graded',os.path.basename(p))
def grade(p, mul=1.0, warm=(1,1,1), desat=0.0, target=None, pull=0.0):
    im=Image.open(p).convert('RGBA'); px=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,a=px[x,y]
            if a==0: continue
            lum=.299*r+.587*g+.114*b
            if target is not None: f=1+pull*(target/max(lum,1)-1); r,g,b=r*f,g*f,b*f
            r,g,b=[c+(lum-c)*desat for c in (r,g,b)]
            px[x,y]=tuple(max(0,min(255,int(c*mul*w))) for c,w in zip((r,g,b),warm))+(a,)
    save(im,p); return im
# terrain families converge: ash slab down/warm, scorched dark patches up
for p in glob.glob(S+'btv_tile_ash_ground_*_v05.png'): grade(p,mul=.88,warm=(1.06,.98,.88),desat=.18,target=96,pull=.45)
for p in glob.glob(S+'btv_tile_scorched_ground_*_v05.png'): grade(p,mul=1.04,warm=(1.05,.97,.90),desat=.15,target=88,pull=.40)
grade(S+'btv_mx_tile_path_v04.png',mul=.74,warm=(1.04,.98,.90),desat=.30,target=92,pull=.35)
grade(S+'btv_tile_hub_wash_v05.png',mul=.96,warm=(1.05,.99,.92),desat=.1)
# white jagged structures: veg rock + resource nodes into warm world palette
grade(S+'btv_prop_veg_rock_v05.png',mul=.58,warm=(1.08,1.0,.90),desat=.25)
for n in ['iron_node_v01','iron_node_rich_v01','salt_deposit_v01','frost_iron_node_v01','ice_crystal_v01','salted_copper_node_v01','sandglass_node_v01','storm_ore_node_v01','void_node_v01']:
    p=S+'btv_prop_'+n+'.png'
    if os.path.exists(p): grade(p,mul=.66,warm=(1.06,1.0,.92),desat=.22)
grade(S+'btv_mx_prop_signpost_v01.png',mul=.72,warm=(1.08,.98,.86),desat=.15)
grade(S+'btv_prop_ash_tree_v01.png',mul=.82,warm=(1.05,.99,.92),desat=.15)
if os.path.exists(S+'btv_decal_ember_patch_v01.png'): grade(S+'btv_decal_ember_patch_v01.png',mul=.78,desat=.35)
# vegetation stickers: desaturate/darken, feather alpha, bush texture speckle+base shade
for n,m in [('bush',.82),('moss',.9),('grass_a',.88),('grass_b',.88),('flowers',.9)]:
    p=S+f'btv_prop_veg_{n}_v05.png'; im=grade(p,mul=m,warm=(.96,1.0,.94),desat=.28)
    a=im.split()[3].filter(ImageFilter.GaussianBlur(1.2)); im.putalpha(a)
    if n=='bush':
        px=im.load()
        for y in range(im.height):
            for x in range(im.width):
                r,g,b,al=px[x,y]
                if al>10:
                    shade=.72+.28*(1-y/im.height); sp=random.uniform(.82,1.18)
                    px[x,y]=(min(255,int(r*shade*sp)),min(255,int(g*shade*sp)),min(255,int(b*shade)),al)
    save(im,p)
# detail overlays quieter
for p in glob.glob(S+'btv_tile_detail_*_v05.png'): grade(p,mul=.85,desat=.3)
print('done')

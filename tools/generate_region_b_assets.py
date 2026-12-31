#!/usr/bin/env python3
from PIL import Image, ImageDraw
import os, random
OUT=os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites"); os.makedirs(OUT,exist_ok=True)
random.seed(42)
C=dict(char=(27,30,36,255),char2=(42,46,54,255),ash=(138,141,147,255),bone=(216,210,196,255),copper=(140,90,43,255),copperb=(196,127,66,255),blue=(111,199,232,255),blued=(46,110,158,255),ember=(232,106,44,255),yellow=(242,181,84,255),rust=(122,46,34,255),iron=(185,196,204,255),sand=(217,179,128,255),sandd=(166,124,78,255),sandl=(237,227,200,255),mirage=(78,140,140,255),shade=(74,58,94,255),frost=(207,227,236,255),ice=(94,140,168,255),irond=(58,65,73,255),snow=(232,238,242,255))
def img(w,h): return Image.new("RGBA",(w,h),(0,0,0,0))
def save(im,name): im.save(os.path.join(OUT,name)); return name
def speckle(d,w,h,cols,n=40):
 for _ in range(n): x,y=random.randrange(w),random.randrange(h); d.point((x,y),fill=random.choice(cols))
def tile(name,base,cols,n=50):
 im=img(32,32);d=ImageDraw.Draw(im);d.rectangle([0,0,31,31],fill=base);speckle(d,32,32,cols,n);return save(im,name)
assets=[]
# desert tiles
assets.append(tile("btv_tile_sand_a_v01.png",C['sand'],[C['sandd'],C['sandl']]))
assets.append(tile("btv_tile_sand_b_v01.png",C['sandd'],[C['sand'],C['copper']]))
assets.append(tile("btv_tile_sand_cracked_v01.png",C['sand'],[C['sandd']],20))
im=img(32,32);d=ImageDraw.Draw(im);d.rectangle([0,0,31,31],fill=C['sand']);d.line([(2,16),(12,12),(20,20),(30,14)],fill=C['rust'],width=2);assets.append(save(im,"btv_tile_sand_cracked_v01.png"))
assets.append(tile("btv_tile_shade_pool_v01.png",C['shade'],[C['char2'],C['mirage']],25))
assets.append(tile("btv_tile_mirage_pool_v01.png",C['mirage'],[C['blue'],C['sandl']],35))
assets.append(tile("btv_tile_oasis_water_v01.png",C['blued'],[C['blue'],C['bone']],30))
assets.append(tile("btv_tile_quicksand_v01.png",C['sandd'],[C['sand'],C['rust']],60))
# heights tiles
assets.append(tile("btv_tile_snow_a_v01.png",C['snow'],[C['frost'],C['ash']],30))
assets.append(tile("btv_tile_ice_a_v01.png",C['ice'],[C['frost'],C['blue']],35))
assets.append(tile("btv_tile_ice_cracked_v01.png",C['frost'],[C['ice'],C['bone']],20))
assets.append(tile("btv_tile_iron_stone_v01.png",C['irond'],[C['char2'],C['iron']],40))
assets.append(tile("btv_tile_forge_floor_v01.png",C['char2'],[C['ember'],C['rust'],C['irond']],35))
assets.append(tile("btv_tile_frost_rock_v01.png",C['ash'],[C['frost'],C['irond']],40))
def prop(name,w,h,draw):
 im=img(w,h);d=ImageDraw.Draw(im);draw(d,w,h);return save(im,name)
# props desert
assets.append(prop("btv_prop_sandglass_node_v01.png",32,32,lambda d,w,h:(d.polygon([(4,28),(12,10),(20,6),(28,28)],fill=C['sandd'],outline=C['char']),d.polygon([(12,20),(16,8),(20,20)],fill=C['mirage'],outline=C['char']))))
assets.append(prop("btv_prop_desert_palm_v01.png",32,64,lambda d,w,h:(d.line([(16,62),(18,28)],fill=C['copper'],width=5),[d.line([(18,28),(18+dx,28+dy)],fill=C['sandd'],width=3) for dx,dy in [(-14,-8),(-8,-14),(0,-16),(10,-12),(14,-4)]],d.ellipse([12,24,24,34],fill=C['ember'],outline=C['char']))))
assets.append(prop("btv_prop_old_well_v01.png",48,48,lambda d,w,h:(d.rectangle([8,24,40,44],fill=C['ash'],outline=C['char']),d.ellipse([10,18,38,30],fill=C['char'],outline=C['copper']),d.line([(10,24),(10,6),(38,6),(38,24)],fill=C['copper'],width=3),d.rectangle([20,10,28,20],fill=C['copperb'],outline=C['char']))))
assets.append(prop("btv_prop_shade_pillar_v01.png",32,64,lambda d,w,h:(d.rectangle([10,8,22,60],fill=C['sandd'],outline=C['char']),d.rectangle([6,4,26,12],fill=C['copper'],outline=C['char']),d.polygon([(4,62),(28,62),(22,50),(10,50)],fill=C['shade']))))
assets.append(prop("btv_prop_salt_deposit_v01.png",32,32,lambda d,w,h:d.polygon([(4,28),(12,14),(20,10),(28,28)],fill=C['bone'],outline=C['char'])))
# props heights
assets.append(prop("btv_prop_frost_iron_node_v01.png",32,32,lambda d,w,h:(d.polygon([(4,28),(12,8),(22,6),(28,28)],fill=C['irond'],outline=C['char']),d.line([(10,24),(16,10),(22,22)],fill=C['iron'],width=3),d.line([(8,16),(24,14)],fill=C['frost'],width=2))))
assets.append(prop("btv_prop_frost_pine_v01.png",32,64,lambda d,w,h:(d.rectangle([14,44,18,62],fill=C['copper'],outline=C['char']),d.polygon([(16,2),(4,30),(28,30)],fill=C['ice'],outline=C['char']),d.polygon([(16,16),(2,46),(30,46)],fill=C['frost'],outline=C['char']))))
assets.append(prop("btv_prop_forge_vent_v01.png",32,48,lambda d,w,h:(d.rectangle([6,28,26,46],fill=C['irond'],outline=C['char']),d.ellipse([10,22,22,32],fill=C['ember'],outline=C['char']),d.polygon([(16,2),(11,22),(21,22)],fill=C['yellow']))))
assets.append(prop("btv_prop_ice_crystal_v01.png",32,48,lambda d,w,h:(d.polygon([(16,2),(8,44),(24,44)],fill=C['frost'],outline=C['char']),d.polygon([(6,20),(2,44),(12,44)],fill=C['ice'],outline=C['char']))))
assets.append(prop("btv_prop_iron_construct_v01.png",32,48,lambda d,w,h:(d.rectangle([8,14,24,38],fill=C['irond'],outline=C['char']),d.rectangle([11,4,21,14],fill=C['iron'],outline=C['char']),d.point((14,9),fill=C['ember']),d.point((18,9),fill=C['ember']),d.rectangle([10,38,14,46],fill=C['char2']),d.rectangle([18,38,22,46],fill=C['char2']))))
def creature(name,w,h,body,accent,tele=False,boss=False):
 im=img(w,h);d=ImageDraw.Draw(im);cx=w//2
 d.ellipse([cx-w//3,h//4,cx+w//3,h-6],fill=body,outline=C['char'],width=2)
 d.ellipse([cx-8,4,cx+8,20],fill=body,outline=C['char'],width=2)
 d.point((cx-4,12),fill=accent);d.point((cx+4,12),fill=accent)
 if tele: d.line([(cx-w//2,6),(cx,0),(cx+w//2,6)],fill=C['ember'],width=3)
 # distinct silhouette details
 d.line([(cx-w//3,h-8),(cx-w//2,h-2)],fill=C['char'],width=3);d.line([(cx+w//3,h-8),(cx+w//2,h-2)],fill=C['char'],width=3)
 d.polygon([(cx-10,8),(cx-16,0),(cx-4,4)],fill=accent,outline=C['char']);d.polygon([(cx+10,8),(cx+16,0),(cx+4,4)],fill=accent,outline=C['char'])
 d.line([(cx-w//3,h//2),(cx-w//2,h//3)],fill=body,width=5);d.line([(cx+w//3,h//2),(cx+w//2,h//3)],fill=body,width=5)
 d.rectangle([cx-6,h//2+6,cx+6,h//2+10],fill=accent,outline=C['char'])
 if boss: d.rectangle([cx-14,h//2,cx+14,h//2+8],fill=C['copper'],outline=C['char']);d.ellipse([cx-5,h//3,cx+5,h//3+10],fill=C['blue'],outline=C['char'])
 return save(im,name)
mons=[("sand_crawler",32,32,C['sandd'],C['ember']),("shade_thief",32,48,C['shade'],C['mirage']),("heat_blower",32,48,C['rust'],C['yellow']),("bone_camel",48,48,C['bone'],C['ember']),("frost_wolf",32,32,C['frost'],C['ice']),("foundry_guard",32,48,C['irond'],C['ember']),("ice_sculptor",32,48,C['ice'],C['bone']),("iron_bear",48,48,C['char2'],C['iron'])]
for n,w,h,b,a in mons:
 assets.append(creature(f"btv_mon_{n}_idle_v01.png",w,h,b,a))
 assets.append(creature(f"btv_mon_{n}_telegraph_v01.png",w,h,b,a,True))
for boss,body,acc in [("almarid",C['sandd'],C['yellow']),("albanna",C['irond'],C['frost'])]:
 for v,t in [("idle",False),("telegraph",True),("attack",True),("hurt",False)]:
  assets.append(creature(f"btv_boss_{boss}_{v}_v01.png",64,64,body,acc,t,True))
def icon(name,draw):
 im=img(32,32);d=ImageDraw.Draw(im);draw(d);return save(im,name)
icons={
"sandglass":lambda d:d.polygon([(16,3),(7,28),(25,28)],fill=C['mirage'],outline=C['char']),
"shade_cloth":lambda d:d.rectangle([7,6,25,26],fill=C['shade'],outline=C['char']),
"water_flask":lambda d:(d.rectangle([12,8,20,28],fill=C['blued'],outline=C['char']),d.rectangle([14,3,18,8],fill=C['copper'],outline=C['char'])),
"mirage_spear":lambda d:(d.line([(8,28),(24,8)],fill=C['copper'],width=3),d.polygon([(24,2),(28,10),(20,10)],fill=C['mirage'],outline=C['char'])),
"frost_iron":lambda d:d.polygon([(6,24),(14,8),(24,12),(26,24)],fill=C['iron'],outline=C['char']),
"frost_fur":lambda d:d.ellipse([6,8,26,26],fill=C['frost'],outline=C['char']),
"ice_crystal":lambda d:d.polygon([(16,2),(8,28),(24,28)],fill=C['blue'],outline=C['char']),
"builder_hammer":lambda d:(d.line([(10,28),(20,12)],fill=C['copper'],width=4),d.rectangle([14,4,28,14],fill=C['iron'],outline=C['char'])),
"heat_heart":lambda d:d.ellipse([8,8,24,26],fill=C['ember'],outline=C['char']),
"foundry_heart":lambda d:d.rectangle([8,8,24,26],fill=C['irond'],outline=C['ember']),
}
for n,fn in icons.items(): assets.append(icon(f"btv_icon_{n}_v01.png",fn))
# contact sheet
cols=8;cell=72;rows=(len(assets)+cols-1)//cols
sheet=Image.new("RGBA",(cols*cell,rows*cell),(27,30,36,255))
for i,name in enumerate(assets):
 im=Image.open(os.path.join(OUT,name)); im.thumbnail((64,64))
 sheet.alpha_composite(im,((i%cols)*cell+4,(i//cols)*cell+4))
sheet.save(os.path.join(OUT,"btv_preview_region_b_contact_sheet_v01.png"))
print(len(assets),"assets"); print("\n".join(assets))

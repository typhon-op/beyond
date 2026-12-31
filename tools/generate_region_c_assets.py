#!/usr/bin/env python3
"""Region C assets: drowned ruins, Veil throne, Waste/Tree. Original Pillow code-art."""
from PIL import Image, ImageDraw
import os, random
OUT=os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
os.makedirs(OUT,exist_ok=True); random.seed(7)
C=dict(void=(20,22,29,255),char=(27,30,36,255),mid=(42,46,54,255),ash=(74,74,79,255),ashl=(138,141,147,255),bone=(216,210,196,255),cop=(140,90,43,255),copb=(196,127,66,255),blue=(111,199,232,255),blued=(46,110,158,255),emb=(232,106,44,255),emby=(242,181,68,255),slate=(38,49,59,255),teal=(31,74,74,255),teall=(58,122,116,255),bolt=(242,226,138,255),ink=(74,58,94,255),veil=(106,74,140,255),iron=(185,196,204,255),rust=(122,46,34,255))
def img(w,h): return Image.new("RGBA",(w,h),(0,0,0,0))
def save(im,n): im.save(os.path.join(OUT,n)); return n
def R(d,x,y,w,h,c): d.rectangle([x,y,x+w-1,y+h-1],fill=c)
def tile(name,base,acc,water=False):
 im=img(32,32); d=ImageDraw.Draw(im); R(d,0,0,32,32,base)
 for _ in range(46):
  x,y=random.randrange(32),random.randrange(32); R(d,x,y,2,1,acc)
 for i in range(0,32,8): R(d,i,0,1,32,C['char']); R(d,0,i,32,1,C['char'])
 if water:
  for y in (6,15,24):
   for x in range(2,30,7): R(d,x,y,4,1,C['teall'])
 return save(im,name)
def prop(name,w,h,fn):
 im=img(w,h); d=ImageDraw.Draw(im); fn(d,w,h); return save(im,name)
def creature(name,w,h,body,accent,tele=False,boss=False):
 im=img(w,h); d=ImageDraw.Draw(im); cx=w//2
 # robe/body silhouette
 d.polygon([(cx-9,h-2),(cx-6,14),(cx,8),(cx+6,14),(cx+9,h-2)],fill=body,outline=C['char'])
 R(d,cx-5,4,10,10,C['char']); R(d,cx-3,8,2,2,accent); R(d,cx+2,8,2,2,accent) # eyes
 R(d,cx-2,16,4,h-20,accent) # core stripe
 if tele: d.line([(cx-12,18),(cx-18,6)],fill=accent,width=3); d.line([(cx+12,18),(cx+18,6)],fill=accent,width=3); R(d,cx-19,3,4,4,C['bolt']); R(d,cx+15,3,4,4,C['bolt'])
 else: d.line([(cx-8,20),(cx-14,h-8)],fill=body,width=3); d.line([(cx+8,20),(cx+14,h-8)],fill=body,width=3)
 if boss:
  R(d,cx-8,0,16,4,C['cop']); R(d,cx-2,0,4,6,accent) # crown/shard
  for x in (cx-14,cx+11): R(d,x,h-14,3,12,C['iron']) # chains/anchors read
 return save(im,name)
def icon(name,fn):
 im=img(32,32); d=ImageDraw.Draw(im); fn(d); return save(im,name)
names=[]
# tiles
for s,b,a,w in [('drowned_stone_a',C['slate'],C['ash'],False),('drowned_stone_b',C['mid'],C['teal'],False),('drowned_water',C['teal'],C['slate'],True),('void_floor_a',C['void'],C['veil'],False),('void_floor_b',C['char'],C['mid'],False),('waste_ash_a',C['ash'],C['char'],False),('waste_ash_b',C['mid'],C['emb'],False)]:
 names.append(tile(f'btv_tile_{s}_v01.png',b,a,w))
# props
names.append(prop('btv_prop_lightning_rod_v01.png',32,64,lambda d,w,h:(R(d,15,18,2,44,C['iron']),R(d,10,62,12,2,C['cop']),d.polygon([(16,2),(11,18),(21,18)],fill=C['bolt'],outline=C['char']))))
names.append(prop('btv_prop_contract_desk_v01.png',48,48,lambda d,w,h:(R(d,4,26,40,14,C['cop']),R(d,8,18,32,10,C['bone']),R(d,12,21,24,2,C['ink']),R(d,12,25,18,2,C['ink']),R(d,6,40,4,7,C['char']),R(d,38,40,4,7,C['char']))))
names.append(prop('btv_prop_archive_pillar_v01.png',32,64,lambda d,w,h:(R(d,8,8,16,52,C['ash']),R(d,5,4,22,6,C['ashl']),R(d,5,58,22,6,C['ashl']),R(d,14,14,4,40,C['teal']))))
names.append(prop('btv_prop_storm_ore_node_v01.png',32,32,lambda d,w,h:(d.polygon([(4,28),(8,12),(16,6),(26,14),(28,28)],fill=C['slate'],outline=C['char']),R(d,12,14,3,3,C['bolt']),R(d,20,19,3,3,C['bolt']),R(d,15,22,2,2,C['iron']))))
names.append(prop('btv_prop_throne_v01.png',64,64,lambda d,w,h:(R(d,16,6,32,48,C['ash']),R(d,14,4,36,8,C['cop']),R(d,28,14,8,14,C['veil']),R(d,12,42,40,10,C['char']),R(d,10,52,8,10,C['cop']),R(d,46,52,8,10,C['cop']),R(d,29,30,6,6,C['blue']))))
names.append(prop('btv_prop_cold_seat_v01.png',32,48,lambda d,w,h:(R(d,8,10,16,28,C['mid']),R(d,6,6,20,6,C['ash']),R(d,6,34,20,6,C['char']),R(d,14,16,4,10,C['blued']))))
names.append(prop('btv_prop_veil_crack_v01.png',64,64,lambda d,w,h:(d.line([(32,2),(26,18),(36,30),(28,46),(34,62)],fill=C['veil'],width=4),d.line([(32,2),(26,18),(36,30),(28,46),(34,62)],fill=C['blue'],width=1))))
names.append(prop('btv_prop_void_node_v01.png',32,32,lambda d,w,h:(d.polygon([(16,3),(27,16),(16,29),(5,16)],fill=C['void'],outline=C['veil']),R(d,14,14,4,4,C['blue']))))
def tree(d,w,h):
 d.polygon([(42,126),(48,66),(56,126)],fill=C['mid'],outline=C['ashl'])
 for x,y in [(50,72),(30,44),(70,40),(18,24),(82,20),(50,30)]:
  d.line([(50,74),(x,y)],fill=C['ash'],width=5)
 for x,y in [(28,42),(68,38),(48,28)]:
  R(d,x,y,5,6,C['emb']); R(d,x+1,y+1,2,2,C['emby']) # fruit
 for x in (20,38,58,76): d.line([(50,124),(x,127)],fill=C['emb'],width=2) # roots
names.append(prop('btv_prop_tree_eternal_ash_v01.png',96,128,tree))
names.append(prop('btv_prop_root_heart_v01.png',64,64,lambda d,w,h:(d.ellipse([16,14,48,50],fill=C['rust'],outline=C['char']),R(d,29,27,6,8,C['emby']),[d.line([(32,48),(x,62)],fill=C['emb'],width=3) for x in (12,24,40,52)])))
names.append(prop('btv_prop_seal_circle_v01.png',32,32,lambda d,w,h:d.ellipse([3,3,28,28],outline=C['blue'],width=3)))
# monsters + bosses
for nm,body,acc in [('shahid_alhibr',C['ink'],C['bolt']),('kalb_alahd',C['slate'],C['teall']),('thuban_albarq',C['teal'],C['bolt']),('zill_al_arsh',C['void'],C['veil']),('haris_alfaragh',C['char'],C['blue']),('hamsa_saghira',C['ink'],C['emb']),('jidhr_jai',C['rust'],C['emb']),('ramad_mashi',C['ash'],C['emby'])]:
 names.append(creature(f'btv_mon_{nm}_idle_v01.png',32,48,body,acc))
 names.append(creature(f'btv_mon_{nm}_telegraph_v01.png',32,48,body,acc,True))
for nm,body,acc in [('katib_alahd',C['ink'],C['bolt']),('almalik_alsabi',C['void'],C['veil']),('qalb_aljidhr',C['rust'],C['emb'])]:
 for var,tele in [('idle',False),('telegraph',True),('attack',True),('hurt',False)]:
  names.append(creature(f'btv_boss_{nm}_{var}_v01.png',64,64,body,acc,tele,True))
# icons
icons={
 'storm_ore':lambda d:(d.polygon([(8,26),(12,8),(22,6),(26,24)],fill=C['slate'],outline=C['char']),R(d,15,12,3,6,C['bolt'])),
 'contract_page':lambda d:(R(d,8,4,16,24,C['bone']),R(d,11,9,10,2,C['ink']),R(d,11,14,10,2,C['ink']),R(d,18,22,4,4,C['rust'])),
 'lightning_tome':lambda d:(R(d,7,6,18,21,C['ink']),d.polygon([(17,8),(12,18),(16,18),(14,26),(21,15),(17,15)],fill=C['bolt'])),
 'shard_covenant':lambda d:d.polygon([(16,3),(24,16),(16,29),(8,16)],fill=C['blue'],outline=C['char']),
 'void_iron':lambda d:(d.polygon([(8,26),(12,8),(22,6),(26,24)],fill=C['void'],outline=C['veil']),R(d,15,13,3,3,C['blue'])),
 'crown_void':lambda d:(d.polygon([(5,24),(7,10),(13,18),(16,7),(20,18),(26,10),(27,24)],fill=C['cop'],outline=C['char']),R(d,14,17,4,4,C['veil'])),
 'fruit_ash':lambda d:(d.ellipse([9,9,23,27],fill=C['emb'],outline=C['char']),R(d,15,4,2,6,C['char']),R(d,13,13,3,3,C['emby'])),
 'seal_nail':lambda d:(d.polygon([(14,3),(18,3),(17,22),(16,29),(15,22)],fill=C['iron'],outline=C['char']),R(d,9,3,14,4,C['cop'])),
 'pristine_gem':lambda d:d.polygon([(16,3),(26,13),(16,29),(6,13)],fill=C['blue'],outline=C['bone']),
 'mythic_gem':lambda d:d.polygon([(16,3),(26,13),(16,29),(6,13)],fill=C['veil'],outline=C['emby']),
}
for k,fn in icons.items(): names.append(icon(f'btv_icon_{k}_v01.png',fn))
# contact sheet
cols=8; cell=72; rows=(len(names)+cols-1)//cols
sheet=Image.new('RGBA',(cols*cell,rows*cell),(27,30,36,255))
for i,n in enumerate(names):
 im=Image.open(os.path.join(OUT,n)); im.thumbnail((cell-6,cell-6))
 sheet.alpha_composite(im,((i%cols)*cell+3,(i//cols)*cell+3))
sheet.save(os.path.join(OUT,'btv_preview_region_c_contact_sheet_v01.png'))
print(len(names),'assets'); print('\n'.join(names))

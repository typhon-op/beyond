from PIL import Image, ImageDraw
import os, random
OUT=os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
os.makedirs(OUT,exist_ok=True)
C=dict(char=(27,30,36,255),moss=(62,92,58,255),deep=(20,32,28,255),poison=(127,176,105,255),violet=(59,46,79,255),bone=(216,210,196,255),copper=(196,127,66,255),dcopper=(140,90,43,255),blue=(111,199,232,255),ember=(232,106,44,255),water=(31,58,61,255),mud=(107,74,47,255),reed=(94,122,74,255),salt=(216,210,196,255),iron=(185,196,204,255),rust=(122,46,34,255))
def img(w,h): return Image.new("RGBA",(w,h),(0,0,0,0))
def save(im,n): im.save(os.path.join(OUT,n)); return n
names=[]
def tile(name,base,acc,seed):
    random.seed(seed); im=Image.new("RGBA",(32,32),base); d=ImageDraw.Draw(im)
    for _ in range(40): x,y=random.randrange(32),random.randrange(32); d.point((x,y),fill=acc)
    for _ in range(6): x,y=random.randrange(28),random.randrange(28); d.rectangle([x,y,x+3,y+1],fill=acc)
    names.append(save(im,name))
tile("btv_tile_forest_ground_a_v01.png",C['deep'],C['moss'],1); tile("btv_tile_forest_ground_b_v01.png",(24,38,32,255),C['violet'],2)
tile("btv_tile_web_ground_v01.png",(30,28,40,255),C['bone'],3); tile("btv_tile_poison_pool_v01.png",(28,52,36,255),C['poison'],4)
tile("btv_tile_marsh_mud_a_v01.png",C['mud'],(84,58,38,255),5); tile("btv_tile_marsh_water_v01.png",C['water'],(52,96,102,255),6)
tile("btv_tile_copper_salt_ground_v01.png",(92,70,50,255),C['salt'],7); tile("btv_tile_reed_bank_v01.png",(70,84,54,255),C['reed'],8)
def sprite(name,w,h,draw):
    im=img(w,h); d=ImageDraw.Draw(im); draw(d,w,h); names.append(save(im,name))
# monsters forest
sprite("btv_mon_ayn_alzill_idle_v01.png",32,32,lambda d,w,h:(d.ellipse([4,8,28,24],fill=C['violet'],outline=C['char']),d.ellipse([11,11,21,21],fill=C['bone']),d.ellipse([14,14,18,18],fill=C['poison'])))
sprite("btv_mon_ayn_alzill_telegraph_v01.png",32,32,lambda d,w,h:(d.ellipse([2,6,30,26],fill=C['violet'],outline=C['ember']),d.ellipse([10,10,22,22],fill=C['ember']),d.ellipse([14,14,18,18],fill=C['char'])))
sprite("btv_mon_nasij_saghir_idle_v01.png",32,32,lambda d,w,h:([d.line([(16,16),(x,y)],fill=C['char'],width=2) for x,y in [(2,26),(6,30),(26,30),(30,26),(2,8),(30,8)]],d.ellipse([9,9,23,23],fill=C['deep'],outline=C['char']),d.ellipse([13,13,19,19],fill=C['poison'])))
sprite("btv_mon_difdaa_alatma_idle_v01.png",32,32,lambda d,w,h:(d.ellipse([5,12,27,27],fill=C['moss'],outline=C['char']),d.ellipse([8,7,14,14],fill=C['poison'],outline=C['char']),d.ellipse([18,7,24,14],fill=C['poison'],outline=C['char'])))
sprite("btv_mon_haris_alsitar_idle_v01.png",32,48,lambda d,w,h:(d.rectangle([10,14,22,40],fill=C['violet'],outline=C['char']),d.ellipse([11,3,21,14],fill=C['char'],outline=C['bone']),d.line([(22,18),(29,34)],fill=C['iron'],width=3)))
# monsters marsh
sprite("btv_mon_ghatis_saghir_idle_v01.png",32,32,lambda d,w,h:(d.ellipse([6,10,26,26],fill=C['water'],outline=C['char']),d.polygon([(16,4),(11,14),(21,14)],fill=C['copper'],outline=C['char']),d.ellipse([13,16,19,20],fill=C['bone'])))
sprite("btv_mon_saratan_alnuhas_idle_v01.png",32,32,lambda d,w,h:(d.ellipse([7,11,25,25],fill=C['dcopper'],outline=C['char']),d.ellipse([1,5,11,15],fill=C['copper'],outline=C['char']),d.ellipse([21,5,31,15],fill=C['copper'],outline=C['char'])))
sprite("btv_mon_sayyad_alqasab_idle_v01.png",32,48,lambda d,w,h:(d.rectangle([11,15,21,40],fill=C['reed'],outline=C['char']),d.ellipse([11,4,21,15],fill=C['mud'],outline=C['char']),d.line([(21,10),(28,38)],fill=C['bone'],width=2)))
sprite("btv_mon_wahsh_altin_idle_v01.png",32,48,lambda d,w,h:(d.ellipse([6,12,26,42],fill=C['mud'],outline=C['char']),d.ellipse([12,5,20,15],fill=C['mud'],outline=C['char']),d.ellipse([13,9,15,11],fill=C['copper']),d.ellipse([17,9,19,11],fill=C['copper'])))
# bosses 64
def boss(name,body,accent,tele=False):
    def dr(d,w,h):
        d.ellipse([12,18,52,58],fill=body,outline=C['ember'] if tele else C['char'],width=2)
        d.ellipse([22,4,42,24],fill=C['char'],outline=accent,width=2)
        d.ellipse([27,12,31,16],fill=accent); d.ellipse([35,12,39,16],fill=accent)
        for x in (6,14,50,58): d.line([(32,36),(x,60)],fill=C['char'],width=3)
        d.ellipse([28,34,36,42],fill=C['blue'],outline=C['bone'])
    sprite(name,64,64,dr)
boss("btv_boss_nassaj_alzill_idle_v01.png",C['violet'],C['poison']); boss("btv_boss_nassaj_alzill_telegraph_v01.png",C['violet'],C['ember'],True)
boss("btv_boss_alghawwas_idle_v01.png",C['water'],C['copper']); boss("btv_boss_alghawwas_telegraph_v01.png",C['water'],C['ember'],True)
# props
sprite("btv_prop_darkwood_tree_v01.png",32,64,lambda d,w,h:(d.rectangle([14,34,18,62],fill=C['char']),d.ellipse([2,2,30,38],fill=C['deep'],outline=C['moss'])))
sprite("btv_prop_poison_herb_v01.png",32,32,lambda d,w,h:([d.line([(16,30),(x,8)],fill=C['poison'],width=2) for x in (6,12,20,26)],d.ellipse([12,4,20,12],fill=C['poison'],outline=C['char'])))
sprite("btv_prop_brazier_light_v01.png",32,48,lambda d,w,h:(d.rectangle([12,28,20,44],fill=C['dcopper'],outline=C['char']),d.ellipse([9,8,23,28],fill=C['ember']),d.ellipse([13,14,19,26],fill=(242,181,68,255))))
sprite("btv_prop_reed_clump_v01.png",32,48,lambda d,w,h:([d.line([(x,46),(x-2,8)],fill=C['reed'],width=2) for x in (8,14,20,26)]))
sprite("btv_prop_salted_copper_node_v01.png",32,32,lambda d,w,h:(d.polygon([(4,28),(10,10),(22,6),(28,28)],fill=(74,74,79,255),outline=C['char']),d.line([(10,20),(20,12)],fill=C['copper'],width=3),d.point((14,10),fill=C['salt'])))
sprite("btv_prop_copper_bell_v01.png",32,48,lambda d,w,h:(d.rectangle([14,2,18,12],fill=C['char']),d.polygon([(16,10),(8,34),(24,34)],fill=C['copper'],outline=C['char']),d.ellipse([13,34,19,40],fill=C['dcopper'])))
# icons
for n,col in [("darkwood",C['deep']),("poison_herb",C['poison']),("shadow_silk",C['violet']),("glowcap",C['blue']),("salted_copper",C['copper']),("reed",C['reed']),("copper_fish",C['copper']),("mud_pearl",C['bone']),("antidote",C['poison']),("marsh_boots",C['mud'])]:
    sprite(f"btv_icon_{n}_v01.png",32,32,lambda d,w,h,col=col:(d.ellipse([7,7,25,25],fill=col,outline=C['char'],width=2),d.ellipse([12,11,18,17],fill=C['bone'])))
# contact sheet
ims=[Image.open(os.path.join(OUT,n)) for n in names]
cols=6; rows=(len(ims)+cols-1)//cols; sheet=Image.new("RGBA",(cols*72,rows*72),(27,30,36,255))
for i,im in enumerate(ims):
    t=im.copy(); t.thumbnail((64,64)); sheet.alpha_composite(t,((i%cols)*72+4,(i//cols)*72+4))
sheet.save(os.path.join(OUT,"btv_preview_region_a_contact_sheet_v01.png"))
print(len(names),"assets + contact sheet"); print("\n".join(names))

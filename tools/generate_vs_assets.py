#!/usr/bin/env python3
"""Vertical Slice assets, Beyond the Veil. Palette-locked cycle1-style.md. Deterministic Pillow code-art."""
import os, math, random
from PIL import Image, ImageDraw
OUT=os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
os.makedirs(OUT,exist_ok=True)
C=dict(deep=(27,30,36,255),mid=(42,46,54,255),ashd=(74,74,79,255),ashl=(138,141,147,255),
bone=(216,210,196,255),cop=(140,90,43,255),copb=(196,127,66,255),blue=(111,199,232,255),
blued=(46,110,158,255),ember=(232,106,44,255),emby=(242,181,68,255),rust=(122,46,34,255),
hp=(192,57,43,255),stam=(94,158,78,255),iron=(185,196,204,255),scorch=(58,42,36,255),
vein=(255,122,51,255),smoke=(90,74,68,200),lava=(255,154,60,255),skin=(176,124,84,255),
skinl=(205,156,110,255),teal=(64,145,140,255))
def img(w,h): return Image.new("RGBA",(w,h),(0,0,0,0))
def save(im,name):
    im.save(os.path.join(OUT,name)); return name
made=[]
def S(im,name): made.append((name,im.size)); return save(im,name)
def R(d,x0,y0,x1,y1,c): d.rectangle([x0,y0,x1,y1],fill=C[c])
def E(d,x0,y0,x1,y1,c): d.ellipse([min(x0,x1),min(y0,y1),max(x0,x1),max(y0,y1)],fill=C[c])
def L(d,pts,c,w=1): d.line(pts,fill=C[c],width=w)
def P(d,pts,c): d.polygon(pts,fill=C[c])
def outline(im):
    # 1px charcoal outline around opaque pixels
    a=im.split()[3]; px=a.load(); w,h=im.size; out=img(w,h); od=ImageDraw.Draw(out)
    for y in range(h):
        for x in range(w):
            if px[x,y]==0 and any(0<=x+dx<w and 0<=y+dy<h and px[x+dx,y+dy]>0 for dx,dy in((1,0),(-1,0),(0,1),(0,-1))):
                od.point((x,y),fill=C['deep'])
    out.alpha_composite(im); return out
def shadow(d,cx,cy,rx): d.ellipse([cx-rx,cy-3,cx+rx,cy+3],fill=(27,30,36,110))

# ---------- NPCs 32x48 ----------
def npc_qatir(bob=0):
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,45,11); y=bob
    # large chained jinn smith: broad ember-cracked torso, no legs (smoke tail)
    P(d,[(10,34+y),(22,34+y),(19,45),(13,45)],'smoke'); P(d,[(12,36+y),(20,36+y),(17,44),(15,44)],'ember')
    R(d,7,16+y,25,35+y,'mid'); R(d,7,16+y,25,20+y,'ashd')  # torso
    for x,yy in[(11,24),(18,27),(14,31),(21,22)]: L(d,[(x,yy+y),(x+3,yy+3+y)],'vein',1)
    E(d,11,5+y,21,16+y,'scorch'); E(d,13,8+y,15,10+y,'emby'); E(d,18,8+y,20,10+y,'emby') # head/eyes
    P(d,[(11,6+y),(8,1+y),(14,4+y)],'rust'); P(d,[(21,6+y),(24,1+y),(18,4+y)],'rust') # horns
    R(d,3,18+y,7,31+y,'mid'); R(d,25,18+y,29,31+y,'mid') # arms
    E(d,2,30+y,7,35+y,'scorch'); E(d,25,30+y,30,35+y,'scorch') # fists
    # chains across chest + wrists
    for i in range(6): E(d,8+i*3,21+y+(i%2),11+i*3,24+y+(i%2),'iron')
    for i in range(3): E(d,3+i*2,28+y,5+i*2,30+y,'iron'); E(d,25+i*2,28+y,27+i*2,30+y,'iron')
    R(d,13,32+y,19,35+y,'cop'); E(d,15,33+y,17,34+y,'copb')
    return outline(im)
def npc_barbur(bob=0):
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,45,10); y=bob
    L(d,[(24,30),(30,6)],'cop',2); L(d,[(30,6),(30,20)],'bone',1); E(d,29,20,31,22,'copb') # rod+line
    R(d,11,34,14,45,'deep'); R(d,18,34,21,45,'deep'); R(d,10,44,15,46,'cop'); R(d,17,44,22,46,'cop')
    P(d,[(9,18+y),(23,18+y),(24,36),(8,36)],'teal'); R(d,9,18+y,23,21+y,'blued') # hunched coat
    R(d,8,30,24,33,'cop') # belt
    E(d,11,7+y,21,18+y,'skin'); P(d,[(9,9+y),(23,9+y),(20,4+y),(12,4+y)],'cop') # hat
    E(d,13,12+y,14,13+y,'deep'); E(d,18,12+y,19,13+y,'deep')
    P(d,[(13,15+y),(19,15+y),(17,21+y),(15,21+y)],'ashl') # beard
    L(d,[(22,22+y),(25,29)],'teal',4); E(d,24,28,27,31,'skin') # arm to rod
    R(d,4,36,9,44,'cop'); L(d,[(4,36),(9,36)],'copb',2) # creel basket
    return outline(im)
def npc_shuaa(bob=0):
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,45,10); y=bob
    R(d,11,35,14,45,'deep'); R(d,18,35,21,45,'deep'); R(d,10,44,15,46,'rust'); R(d,17,44,22,46,'rust')
    P(d,[(9,17+y),(23,17+y),(25,37),(7,37)],'rust'); R(d,9,17+y,23,20+y,'copb')
    R(d,7,24+y,12,32+y,'cop'); R(d,20,24+y,25,32+y,'teal') # packs/pouches
    E(d,11,6+y,21,17+y,'skinl'); P(d,[(10,8+y),(22,8+y),(19,2+y),(13,2+y)],'bone') # turban
    E(d,15,3+y,17,5+y,'blue')
    E(d,13,11+y,14,12+y,'deep'); E(d,18,11+y,19,12+y,'deep'); L(d,[(14,15+y),(18,15+y)],'rust',1)
    L(d,[(23,22+y),(27,28)],'rust',3); R(d,25,27,29,34,'cop'); R(d,26,28,28,33,'emby'); E(d,26,29,28,32,'blue') # lantern cold? merchant lantern warm core blue accent
    for i in range(4): E(d,12+i*2,21+y,13+i*2,22+y,'copb') # coin necklace
    return outline(im)
for fn,name in[(npc_qatir,'qatir'),(npc_barbur,'barbur'),(npc_shuaa,'shuaa')]:
    S(fn(0),f'btv_npc_{name}_idle_v01.png'); S(fn(1),f'btv_npc_{name}_idle_2_v01.png')

# ---------- Boss حارس الجسر 64x64 ----------
def boss(mode='idle'):
    im=img(64,64); d=ImageDraw.Draw(im); shadow(d,32,60,22)
    tele=mode=='telegraph'; hurt=mode=='hurt'; atk=mode=='attack'
    # legs planted on bridge, massive torso, bridge-post shoulders, chain belt, ember core
    R(d,20,44,27,59,'deep'); R(d,37,44,44,59,'deep'); R(d,18,57,29,61,'cop'); R(d,35,57,46,61,'cop')
    P(d,[(16,20),(48,20),(52,46),(12,46)],'mid'); R(d,16,20,48,26,'ashd')
    for x in range(18,48,6): R(d,x,28,x+3,42,'scorch')
    E(d,26,30,38,42,'ember' if tele else 'rust'); E(d,29,33,35,39,'emby' if tele else 'ember')
    # head: helm with bridge arch
    E(d,24,6,40,20,'scorch'); R(d,22,4,42,9,'cop'); R(d,30,0,34,6,'copb')
    E(d,27,12,29,14,'emby'); E(d,35,12,37,14,'emby')
    if tele: L(d,[(26,17),(38,17)],'vein',2)
    # arms: telegraph both raised, attack one slam down, idle down
    if tele:
        L(d,[(16,24),(6,8)],'mid',9); L(d,[(48,24),(58,8)],'mid',9)
        E(d,1,2,11,12,'scorch'); E(d,53,2,63,12,'scorch')
        for x in(6,58): E(d,x-2,4,x+2,8,'vein')
    elif atk:
        L(d,[(16,24),(8,44)],'mid',9); E(d,2,42,14,54,'scorch')
        L(d,[(48,24),(56,36)],'mid',9); E(d,51,34,61,44,'scorch')
        for i in range(5): L(d,[(8,54),(2+i*4,62)],'vein',2)
    else:
        L(d,[(16,24),(9,42)],'mid',9); L(d,[(48,24),(55,42)],'mid',9)
        E(d,3,40,15,52,'scorch'); E(d,49,40,61,52,'scorch')
    # chains from wrists to belt (weakness: bridge chains)
    for i in range(7):
        E(d,12+i*2,44+int(math.sin(i)*1),15+i*2,47+int(math.sin(i)*1),'iron')
        E(d,40+i*2,44+int(math.cos(i)*1),43+i*2,47+int(math.cos(i)*1),'iron')
    R(d,24,44,40,48,'cop'); E(d,30,45,34,47,'blue') # shard socket cold blue
    if hurt:
        for x,y in[(20,24),(42,30),(30,14)]: L(d,[(x,y),(x+5,y+5)],'bone',2); L(d,[(x+5,y),(x,y+5)],'bone',2)
    return outline(im)
for m in['idle','telegraph','attack','hurt']:
    S(boss(m),f'btv_boss_haris_aljisr_{m}_v01.png')
# death dissolve 3f
for f in range(1,4):
    im=boss('hurt'); px=im.load(); rnd=random.Random(f)
    for y in range(64):
        for x in range(64):
            if px[x,y][3]>0 and rnd.random()<f*0.22: px[x,y]=(0,0,0,0)
    d=ImageDraw.Draw(im)
    for i in range(f*6): E(d,rnd.randint(8,54),rnd.randint(38,60),rnd.randint(9,55),rnd.randint(39,61),'ashl' if i%3 else 'ember')
    S(im,f'btv_boss_haris_aljisr_death_{f}_v01.png')
# boss sheet
sheet=img(64*4,64)
for i,m in enumerate(['idle','telegraph','attack','hurt']): sheet.alpha_composite(boss(m),(i*64,0))
S(sheet,'btv_boss_haris_aljisr_sheet_v01.png')

# ---------- Bridge arena tiles/props ----------
def tile_base(c='scorch'):
    im=img(32,32); d=ImageDraw.Draw(im); R(d,0,0,31,31,c); return im,d
for v in['a','b']:
    im,d=tile_base(); rnd=random.Random(v)
    for y in range(0,32,8):
        R(d,0,y,31,y+6,'scorch' if (y//8)%2==0 else 'mid'); L(d,[(0,y+7),(31,y+7)],'deep',1)
        for x in range(4,32,12): E(d,x,y+2,x+1,y+3,'iron')
    for i in range(8): d.point((rnd.randint(0,31),rnd.randint(0,31)),fill=C['ashd'])
    S(im,f'btv_tile_bridge_plank_{v}_v01.png')
# post, rail, chains, anchor, gate
im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,45,9); R(d,12,6,20,45,'cop'); R(d,12,6,15,45,'copb'); R(d,9,2,23,8,'scorch'); E(d,14,0,18,4,'ember'); R(d,10,20,22,24,'iron'); S(outline(im),'btv_prop_bridge_post_v01.png')
im=img(32,32); d=ImageDraw.Draw(im); R(d,0,10,31,14,'cop'); R(d,0,22,31,25,'scorch')
for x in(2,14,26): R(d,x,8,x+4,28,'cop')
S(outline(im),'btv_prop_bridge_rail_v01.png')
for orient in['h','v']:
    im=img(32,32); d=ImageDraw.Draw(im)
    for i in range(6):
        if orient=='h': E(d,1+i*5,13+(i%2)*2,7+i*5,19+(i%2)*2,'ashl'); E(d,3+i*5,15+(i%2)*2,5+i*5,17+(i%2)*2,'deep')
        else: E(d,13+(i%2)*2,1+i*5,19+(i%2)*2,7+i*5,'ashl'); E(d,15+(i%2)*2,3+i*5,17+(i%2)*2,5+i*5,'deep')
    S(outline(im),f'btv_prop_bridge_chain_{orient}_v01.png')
im=img(32,32); d=ImageDraw.Draw(im); shadow(d,16,28,10); P(d,[(8,28),(24,28),(20,12),(12,12)],'ashd'); E(d,12,6,20,14,'iron'); E(d,14,8,18,12,'deep'); L(d,[(20,12),(29,20)],'iron',3); S(outline(im),'btv_prop_chain_anchor_v01.png')
im=img(64,64); d=ImageDraw.Draw(im)
for x in(4,52): R(d,x,8,x+8,62,'cop'); R(d,x,8,x+3,62,'copb')
R(d,2,4,62,12,'scorch'); E(d,28,0,36,8,'ember')
for i in range(8): E(d,10+i*6,14,15+i*6,19,'iron')
P(d,[(24,62),(40,62),(36,34),(28,34)],'mid'); E(d,29,40,35,46,'blue')
S(outline(im),'btv_prop_bridge_gate_v01.png')
# lava pool tile
im,d=tile_base('rust'); rnd=random.Random(7)
for i in range(10): E(d,rnd.randint(0,24),rnd.randint(0,24),rnd.randint(4,28),rnd.randint(4,28),'ember' if i%3 else 'lava')
for i in range(10): d.point((rnd.randint(0,31),rnd.randint(0,31)),fill=C['emby'])
S(im,'btv_tile_lava_pool_v01.png')

# ---------- Hub props ----------
def board():
    im=img(48,48); d=ImageDraw.Draw(im); shadow(d,24,45,16); R(d,8,34,12,45,'cop'); R(d,36,34,40,45,'cop')
    R(d,4,6,44,36,'cop'); R(d,7,9,41,33,'scorch'); R(d,4,6,44,9,'copb')
    for (x,y) in[(10,12),(24,11),(12,23),(27,22)]:
        R(d,x,y,x+9,y+8,'bone'); L(d,[(x+2,y+3),(x+7,y+3)],'ashd',1); L(d,[(x+2,y+5),(x+6,y+5)],'ashd',1); E(d,x+4,y,x+5,y+1,'hp')
    E(d,22,2,26,6,'blue'); return outline(im)
S(board(),'btv_prop_board_of_whispers_v01.png')
def shrine():
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,45,11); P(d,[(7,45),(25,45),(21,28),(11,28)],'ashd'); R(d,9,26,23,30,'mid')
    P(d,[(16,4),(21,16),(18,26),(14,26),(11,16)],'blue'); P(d,[(16,10),(19,18),(17,25),(15,25),(13,18)],'bone')
    for x in(6,24): E(d,x,34,x+2,36,'blue')
    return outline(im)
S(shrine(),'btv_prop_flame_shrine_v01.png')
def stall():
    im=img(64,48); d=ImageDraw.Draw(im); shadow(d,32,45,24)
    for x in(6,54): R(d,x,16,x+4,45,'cop')
    P(d,[(2,16),(62,16),(54,4),(10,4)],'rust')
    for x in range(8,58,10): P(d,[(x,15),(x+5,15),(x+3,6),(x,6)],'bone')
    R(d,6,32,58,38,'cop'); R(d,6,38,58,45,'scorch')
    for i,c in enumerate(['blue','emby','teal','hp','iron','copb']): R(d,10+i*8,24,15+i*8,32,c); R(d,11+i*8,22,14+i*8,24,'cop')
    E(d,56,18,61,26,'cop'); R(d,57,20,60,25,'emby')
    return outline(im)
S(stall(),'btv_prop_merchant_stall_v01.png')
def forge():
    im=img(48,48); d=ImageDraw.Draw(im); shadow(d,24,45,17); P(d,[(8,45),(40,45),(36,24),(12,24)],'ashd')
    E(d,14,14,34,28,'deep'); E(d,17,17,31,26,'ember'); E(d,20,19,28,25,'emby')
    R(d,34,4,40,24,'mid'); E(d,33,2,41,7,'smoke')
    return outline(im)
S(forge(),'btv_prop_forge_v01.png')
def pool():
    im=img(64,32); d=ImageDraw.Draw(im); E(d,2,4,62,28,'blued'); E(d,6,7,58,25,'teal')
    for x,y in[(14,13),(30,18),(46,11),(38,21)]: L(d,[(x,y),(x+6,y)],'blue',1)
    E(d,44,14,47,16,'bone'); return im
S(pool(),'btv_prop_fishing_pool_v01.png')

# ---------- Fishing ----------
def rod_icon():
    im=img(32,32); d=ImageDraw.Draw(im); L(d,[(6,27),(27,4)],'cop',3); L(d,[(27,4),(27,18)],'bone',1); E(d,25,18,29,22,'copb'); E(d,8,23,12,27,'iron'); return outline(im)
S(rod_icon(),'btv_icon_fishing_rod_v01.png')
def fish(body='teal',fin='blue',cooked=False):
    im=img(32,32); d=ImageDraw.Draw(im); P(d,[(4,16),(14,8),(26,11),(29,16),(26,21),(14,24)],body)
    P(d,[(5,16),(1,9),(2,16),(1,23)],fin); P(d,[(15,10),(19,5),(21,11)],fin)
    E(d,23,14,25,16,'deep'); L(d,[(12,11),(12,21)],fin,2); L(d,[(17,10),(17,22)],fin,1)
    if cooked: L(d,[(8,8),(10,4)],'ashl',1); L(d,[(15,8),(17,4)],'ashl',1)
    return outline(im)
S(fish(),'btv_icon_fish_raw_v01.png'); S(fish('copb','rust',True),'btv_icon_fish_cooked_v01.png'); S(fish('blue','bone'),'btv_icon_fish_spirit_v01.png')
S(fish('copb','ember'),'btv_icon_fish_copper_v01.png')

# ---------- Icons skills/perks ----------
def icon(draw_fn,name):
    im=img(32,32); d=ImageDraw.Draw(im); draw_fn(d); S(outline(im),name)
icon(lambda d:(L(d,[(8,24),(24,8)],'iron',4),L(d,[(24,24),(8,8)],'copb',4)),'btv_icon_skill_melee_v01.png')
icon(lambda d:(P(d,[(16,3),(20,13),(29,16),(20,19),(16,29),(12,19),(3,16),(12,13)],'blue'),E(d,14,14,18,18,'bone')),'btv_icon_skill_magic_v01.png')
icon(lambda d:(P(d,[(6,26),(12,12),(22,10),(27,20),(22,27)],'ashd'),L(d,[(13,20),(19,14)],'iron',2)),'btv_icon_skill_mining_v01.png')
icon(lambda d:(R(d,14,14,18,28,'cop'),E(d,7,3,25,17,'stam')),'btv_icon_skill_woodcutting_v01.png')
icon(lambda d:(L(d,[(6,27),(27,4)],'cop',3),L(d,[(27,4),(27,16)],'bone',1),E(d,24,16,28,20,'teal')),'btv_icon_skill_fishing_v01.png')
icon(lambda d:(R(d,6,18,26,22,'iron'),P(d,[(10,22),(22,22),(19,27),(13,27)],'ashd'),L(d,[(20,6),(24,16)],'cop',3),R(d,16,3,26,8,'mid')),'btv_icon_skill_smithing_v01.png')
icon(lambda d:(L(d,[(8,26),(22,8)],'bone',3),P(d,[(20,4),(27,6),(23,12)],'iron'),R(d,5,22,11,28,'cop')),'btv_icon_skill_carving_v01.png')
icon(lambda d:(E(d,5,14,27,27,'mid'),R(d,4,13,28,16,'iron'),E(d,12,9,20,15,'ember'),L(d,[(11,9),(13,5)],'ashl',1)),'btv_icon_skill_cooking_v01.png')
icon(lambda d:(R(d,8,5,24,27,'rust'),R(d,11,8,21,24,'bone'),P(d,[(16,11),(19,17),(16,21),(13,17)],'blue')),'btv_icon_skill_spellbinding_v01.png')
# perks
icon(lambda d:(E(d,9,8,23,22,'skin'),R(d,12,20,20,28,'skin')),'btv_icon_perk_strength_v01.png')
icon(lambda d:(E(d,5,5,27,27,'rust'),E(d,10,10,22,22,'bone'),E(d,14,14,18,18,'hp')),'btv_icon_perk_accuracy_v01.png')
icon(lambda d:P(d,[(16,3),(27,7),(25,20),(16,29),(7,20),(5,7)],'iron'),'btv_icon_perk_defence_v01.png')
icon(lambda d:P(d,[(17,2),(8,18),(15,18),(12,30),(25,12),(17,12)],'emby'),'btv_icon_perk_crit_v01.png')
icon(lambda d:(E(d,8,8,24,24,'emby'),L(d,[(10,10),(22,22)],'rust',3)),'btv_icon_perk_stun_v01.png')
icon(lambda d:P(d,[(16,3),(24,16),(21,26),(11,26),(8,16)],'hp'),'btv_icon_perk_bleed_v01.png')
icon(lambda d:(R(d,12,4,20,9,'cop'),P(d,[(12,9),(20,9),(25,24),(20,28),(12,28),(7,24)],'stam')),'btv_icon_perk_poison_v01.png')
icon(lambda d:(R(d,5,13,27,19,'mid'),R(d,7,15,20,17,'iron'),P(d,[(23,11),(28,16),(23,21)],'blue')),'btv_icon_perk_meter_v01.png')
icon(lambda d:(L(d,[(6,22),(16,10),(26,22)],'blue',4),L(d,[(6,27),(16,17),(26,27)],'blued',3)),'btv_icon_perk_dodge_v01.png')
icon(lambda d:(P(d,[(16,4),(27,24),(5,24)],'copb'),E(d,14,15,18,19,'bone')),'btv_icon_perk_xp_v01.png')
icon(lambda d:(R(d,7,10,25,27,'cop'),P(d,[(7,10),(16,4),(25,10)],'copb'),R(d,14,16,18,22,'iron')),'btv_icon_bank_v01.png')
icon(lambda d:(R(d,7,5,25,27,'bone'),L(d,[(11,11),(21,11)],'ashd',2),L(d,[(11,16),(21,16)],'ashd',2),E(d,20,22,23,25,'hp')),'btv_icon_board_v01.png')
icon(lambda d:(P(d,[(16,3),(21,14),(18,27),(14,27),(11,14)],'blue'),R(d,8,26,24,29,'ashd')),'btv_icon_shrine_v01.png')
icon(lambda d:(E(d,6,6,26,26,'mid'),E(d,10,10,22,22,'ashl'),P(d,[(16,16),(21,10),(18,16)],'hp')),'btv_icon_map_v01.png')
icon(lambda d:(R(d,6,8,26,26,'cop'),P(d,[(6,8),(16,3),(26,8)],'rust')),'btv_icon_inventory_v01.png')

# ---------- Monster move/death ----------
# load existing idle, derive move (shift/bob+lean) and death dissolve
def derive(src_name,out_name,dx=0,dy=0,dissolve=0,seed=1):
    src=Image.open(os.path.join(OUT,src_name)).convert('RGBA'); w,h=src.size
    im=img(w,h); im.alpha_composite(src,(dx,dy))
    if dissolve:
        px=im.load(); rnd=random.Random(seed)
        for y in range(h):
            for x in range(w):
                if px[x,y][3]>0 and rnd.random()<dissolve: px[x,y]=(0,0,0,0)
        d=ImageDraw.Draw(im)
        for i in range(int(dissolve*30)): 
            x,y=rnd.randint(2,w-4),rnd.randint(h//2,h-3); E(d,x,y,x+1,y+1,'ashl' if i%3 else 'ember')
    S(im,out_name)
for mon in['jamra_zahifa','raqis_aldukhan','nafikh_aljamr']:
    derive(f'btv_mon_{mon}_idle_v01.png',f'btv_mon_{mon}_move_1_v01.png',dx=-1,dy=-1)
    derive(f'btv_mon_{mon}_idle_v01.png',f'btv_mon_{mon}_move_2_v01.png',dx=1,dy=0)
    for f,dis in[(1,.25),(2,.55),(3,.85)]:
        derive(f'btv_mon_{mon}_idle_v01.png',f'btv_mon_{mon}_death_{f}_v01.png',dy=f,dissolve=dis,seed=f*7+len(mon))

# ---------- Animated blue flame 4f ----------
def flame(f):
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,45,10)
    R(d,9,36,23,45,'ashd'); R(d,7,34,25,38,'mid'); E(d,11,32,21,37,'blued')
    sway=[0,2,0,-2][f]; hgt=[24,27,25,28][f]
    P(d,[(16+sway,34-hgt),(22,24),(19,34),(13,34),(10,24)],'blued')
    P(d,[(16+sway,38-hgt),(20,26),(18,34),(14,34),(12,26)],'blue')
    P(d,[(16+sway,42-hgt),(18,29),(17,34),(15,34),(14,29)],'bone')
    for i in range(3): E(d,10+((f*5+i*7)%13),18-((f*3+i*4)%10),11+((f*5+i*7)%13),19-((f*3+i*4)%10),'blue')
    return outline(im)
for f in range(4): S(flame(f),f'btv_prop_blue_flame_anim_{f+1}_v01.png')
sheet=img(128,48)
for f in range(4): sheet.alpha_composite(flame(f),(f*32,0))
S(sheet,'btv_prop_blue_flame_sheet_v01.png')

# ---------- Contact sheet ----------
cols=8; cell=72; rows=math.ceil(len(made)/cols)
sheet=Image.new('RGBA',(cols*cell,rows*cell),(27,30,36,255)); d=ImageDraw.Draw(sheet)
for i,(name,size) in enumerate(made):
    x,y=(i%cols)*cell,(i//cols)*cell
    d.rectangle([x+1,y+1,x+cell-2,y+cell-2],outline=C['ashd'])
    im=Image.open(os.path.join(OUT,name)).convert('RGBA')
    scale=min(2,(cell-8)//max(1,im.width),(cell-8)//max(1,im.height)); scale=max(1,scale)
    im2=im.resize((im.width*scale,im.height*scale),Image.NEAREST)
    sheet.alpha_composite(im2,(x+(cell-im2.width)//2,y+(cell-im2.height)//2))
sheet.save(os.path.join(OUT,'btv_preview_vs_contact_sheet_v01.png'))
print(f"made {len(made)} assets + contact sheet {sheet.size}")
for n,s in made: print(n,s)

#!/usr/bin/env python3
"""v2.3 derived art: tint/transform existing painted masters. NOT hand-painted.
Creates pet frames, held weapons, lair doors/tiles/props/mural, key/heart icons,
armor/helm overlays. Run from repo root."""
from PIL import Image, ImageDraw, ImageEnhance
import os, colorsys
S = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "sprites")
S = os.path.normpath(S)
def load(n):
    p=os.path.join(S,n)
    return Image.open(p).convert("RGBA") if os.path.exists(p) else None
def save(im,n):
    im.save(os.path.join(S,n)); return n
def tint(im, rgb, amt=0.55):
    out=im.copy(); px=out.load()
    for y in range(out.height):
        for x in range(out.width):
            r,g,b,a=px[x,y]
            if a>10:
                lum=(r+g+b)/3
                px[x,y]=(int(r*(1-amt)+rgb[0]*lum/255*amt*1.6),int(g*(1-amt)+rgb[1]*lum/255*amt*1.6),int(b*(1-amt)+rgb[2]*lum/255*amt*1.6),a)
    return out
def emblem(im,color,r=14):
    d=ImageDraw.Draw(im); cx,cy=im.width//2,im.height//3
    d.ellipse([cx-r,cy-r,cx+r,cy+r],fill=color+(230,),outline=(240,220,180,255),width=3)
    d.ellipse([cx-r//2,cy-r//2,cx+r//2,cy+r//2],fill=(30,25,35,255))
    return im
made=[]
# pets: master + palette
pets={
 "ink_wisp":("shadow_owl",(90,110,220)),"throne_hound":("ash_pup",(120,100,190)),
 "root_sprout":("copper_crab",(90,190,90)),"lantern_moth":("shadow_owl",(240,190,90)),
 "salt_gecko":("copper_crab",(240,240,230)),"reed_heron":("sahd_falcon",(140,200,170)),
 "ember_fox":("ash_pup",(240,120,60)),"well_toad":("copper_crab",(90,170,190)),
 "veil_cat":("shadow_owl",(150,130,220)),"storm_eel":("sahd_falcon",(240,220,110)),
 "ash_beetle":("copper_crab",(170,150,130)),"mirror_wisp":("shadow_owl",(170,230,220)),
 "cinder_imp":("ash_pup",(250,100,50))}
for pid,(master,col) in pets.items():
    for frame in ["idle","move_1","move_2"]:
        im=load(f"btv_pet_{master}_{frame}_v04.png")
        if im: made.append(save(emblem(tint(im,col),col,12),f"btv_pet_{pid}_{frame}_v04.png"))
    im=load(f"btv_pet_{master}_move_2_v04.png")
    if im:
        atk=tint(im,col).rotate(-14,resample=Image.BICUBIC,expand=False)
        made.append(save(emblem(atk,col,16),f"btv_pet_{pid}_attack_v04.png"))
    im=load(f"btv_pet_{pid}_idle_v04.png")
    if im: made.append(save(im.resize((128,128)),f"btv_icon_item_pet_{pid}_v04.png"))
for pid in ["ash_pup","shadow_owl","copper_crab","sahd_falcon","frost_pup"]:
    im=load(f"btv_pet_{pid}_move_2_v04.png")
    if im: made.append(save(im.rotate(-14,resample=Image.BICUBIC),f"btv_pet_{pid}_attack_v04.png"))
# held weapons + new weapon icons
icon_map={"cold_hammer":"builder_hammer","crossing_hammer":"builder_hammer","judge_hammer":"judge_hammer","anvil_hammer":"builder_hammer","frost_hammer":"frost_hammer","tide_hammer":"frost_hammer","builder_hammer":"builder_hammer","cold_sword":"cold_sword","sandglass_sword":"storm_sword","storm_sword":"storm_sword","void_blade":"void_blade","salt_sword":"salt_sword","ash_spear":"mirage_spear","diver_spear":"mirage_spear","mirage_spear":"mirage_spear","reed_spear":"reed_spear","storm_pen":"mirage_spear","well_quill":"mirage_spear","darkwood_bow":"shadow_bow","shadow_dagger":"shadow_bow"}
weapons=list(icon_map)+["staff_ash","staff_ember","staff_shadow","staff_poison","staff_heat","staff_frost","staff_lightning","staff_void","staff_tower","staff_root","heartroot_maul","ruinroot_scythe","mirror_kingslayer","ashgrip_greatsword"]
new_col={"heartroot_maul":(110,180,90),"ruinroot_scythe":(160,140,90),"mirror_kingslayer":(180,230,220),"ashgrip_greatsword":(250,120,60)}
for w in weapons:
    src=icon_map.get(w,w)
    im=load(f"btv_wpn_{src}_v04.png") or load("btv_wpn_builder_hammer_v04.png")
    if w in new_col: im=emblem(tint(im,new_col[w],0.45),new_col[w],18)
    made.append(save(im,f"btv_held_{w}_v04.png"))
    if w in new_col: made.append(save(im,f"btv_wpn_{w}_v04.png"))
# weapon icon path for new weapons handled in core_util edit
# lair families doors/tiles, mural, props, keys, hearts
fams={"foundry":(220,120,60),"cave_forest":(80,160,100),"cave_marsh":(70,170,160),"ruin_desert":(220,180,110),"ruin":(190,160,120),"ruin_void":(150,120,220),"cave_ash":(180,160,140),"cave_east":(120,150,230),"ruin_white":(240,240,230),"ruin_drowned":(90,170,200),"tower":(200,170,230)}
gate=load("btv_prop_bridge_gate_v04.png") or load("btv_prop_bridge_gate_v01.png")
tile=load("btv_tile_ruined_stone_v04.png") or load("btv_tile_ash_ground_a_v04.png")
for fam,col in fams.items():
    if gate: made.append(save(emblem(tint(gate,col,0.4),col,20),f"btv_prop_lair_door_{fam}_v04.png"))
    if tile: made.append(save(tint(tile.resize((128,128)),col,0.35),f"btv_tile_lair_{fam}_v04.png"))
bosses=["bridge","nassaj","ghawwas","marid","banna","katib","seventh","rootheart","nebula","salt","reed","anvil","canyon","balcony","drowned","waste_deep","proud","qabid"]
brazier=load("btv_prop_brazier_v05.png") or gate
cols=[(230,140,70),(140,120,220),(80,190,200),(240,200,110),(170,210,240),(220,180,120),(160,130,240),(120,200,110)]
for i,b in enumerate(bosses):
    col=cols[i%len(cols)]
    if brazier: made.append(save(emblem(tint(brazier.resize((128,160)),col,0.45),col,16),f"btv_prop_lair_{b}_v04.png"))
    heart=load("btv_icon_heart_v04.png") or load("btv_icon_shard_v04.png")
    if heart: made.append(save(emblem(tint(heart.resize((128,128)),col,0.5),col,14),f"btv_icon_item_heart_{b if b!='qabid' else 'ashgrasper'}_v04.png"))
mural=load("btv_prop_archive_pillar_v04.png") or gate
if mural: made.append(save(emblem(tint(mural.resize((192,144)),(210,170,110),0.35),(240,200,120),26),"btv_prop_lair_mural_v04.png"))
key_src=load("btv_icon_shard_covenant_v04.png") or load("btv_icon_shard_v04.png")
for i,k in enumerate(["valley","forest","marsh","desert","heights","ruins","throne","waste","nebula","salt","reed","anvil","canyon","balcony","drowned","waste_deep"]):
    if key_src: made.append(save(emblem(tint(key_src.resize((128,128)),cols[i%len(cols)],0.5),cols[i%len(cols)],14),f"btv_icon_item_key_lair_{k}_v04.png"))
# armor/helm overlays from hero frames
sets={"ash_smith":(190,140,90),"marsh":(150,130,80),"desert":(220,190,130),"frost":(190,220,240),"archive":(90,110,180),"void":(110,90,180)}
frames=["idle","walk_1","walk_2","walk_3","walk_4","atk1_strike"]
for look,col in sets.items():
    for frame in frames:
        for facing in ["down","up","left","right"]:
            im=load(f"btv_char_hero_{frame}_{facing}_v05.png")
            if not im: continue
            for layer,(y0,y1) in {"armor":(0.34,0.78),"helm":(0.05,0.36)}.items():
                out=Image.new("RGBA",im.size,(0,0,0,0)); px=im.load(); op=out.load()
                for y in range(int(im.height*y0),int(im.height*y1)):
                    for x in range(im.width):
                        r,g,b,a=px[x,y]
                        if a>20:
                            lum=(r+g+b)/3
                            op[x,y]=(int(col[0]*lum/165),int(col[1]*lum/165),int(col[2]*lum/165),min(195,a))
                d=ImageDraw.Draw(out)
                yy=int(im.height*(y0+0.04)); d.line([(im.width*0.3,yy),(im.width*0.7,yy)],fill=(245,215,160,220),width=4)
                made.append(save(out,f"btv_hero_{layer}_{look}_{frame}_{facing}_v04.png"))
print(len(made),"derived art files")

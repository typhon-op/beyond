#!/usr/bin/env python3
"""Beyond the Veil sprite quality upgrade v02.
Hero 64x96, NPC 64x96, mobs 64x64, pets 64x64, mounts 96x64.
Palette locked (cycle1-style.md). Original procedural art (Pillow).
Bosses already v02 128x128 via generate_boss_v02.py; this adds boss move frames.
"""
import math, os
from PIL import Image, ImageDraw, ImageEnhance, ImageFont

OUT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
os.makedirs(OUT, exist_ok=True)
C = dict(char="#1B1E24", char2="#2A2E36", ash_d="#4A4A4F", ash_l="#8A8D93",
 bone="#D8D2C4", copper_d="#8C5A2B", copper="#C47F42", flame="#6FC7E8",
 flame_d="#2E6E9E", ember="#E86A2C", ember_y="#F2B544", rust="#7A2E22",
 red="#C0392B", green="#5E9E4E", iron="#B9C4CC", scorch="#3A2A24",
 vein="#FF7A33", teal="#2E7E7A", sand="#D8B878", violet="#5A4A7A",
 ink="#232838", skin="#C98A5E", skin_d="#9A6238", cloth="#E4DCC8",
 moss="#4E7A4A", mud="#5A4632", ice="#A8D8E8", gold="#F2B544")

def hx(h,a=255):
    if isinstance(h,tuple): return h
    h=h.lstrip('#'); return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def poly(d,pts,fill,outline=None,w=2):
    d.polygon(pts,fill=hx(fill))
    if outline: d.line(pts+[pts[0]],fill=hx(outline),width=w,joint="curve")
def ell(d,box,fill,outline=None,w=2):
    d.ellipse(box,fill=hx(fill),outline=hx(outline) if outline else None,width=w)
def rect(d,box,fill,outline=None,w=2):
    d.rectangle(box,fill=hx(fill) if fill else None,outline=hx(outline) if outline else None,width=w)
def line(d,pts,fill,w=3):
    d.line(pts,fill=hx(fill),width=w,joint="curve")
def glow(im,cx,cy,r,color,a=70):
    ov=Image.new("RGBA",im.size,(0,0,0,0)); d=ImageDraw.Draw(ov)
    for i in range(r,0,-3):
        d.ellipse([cx-i,cy-i,cx+i,cy+i],fill=hx(color,int(a*(1-i/r)+6)))
    im.alpha_composite(ov)
def shadow(d,cx,cy,w):
    ell(d,[cx-w,cy-4,cx+w,cy+4],(18,16,22,110))
def eyes(d,x,y,gap,color,pose,r=2):
    for s in (-1,1):
        ex=x+s*gap
        if pose=="hurt":
            line(d,[(ex-r,y-r),(ex+r,y+r)],color,2); line(d,[(ex-r,y+r),(ex+r,y-r)],color,2)
        else:
            ell(d,[ex-r,y-r,ex+r,y+r],color); ell(d,[ex-1,y-1,ex+1,y+1],C['bone'])
def save(im,name):
    im.save(os.path.join(OUT,name)); return name
def finish(im,pose):
    if pose=="hurt":
        ov=Image.new("RGBA",im.size,(192,57,43,55)); im.alpha_composite(ov)
    if pose=="death":
        im=ImageEnhance.Color(im.convert("RGB")).enhance(0.35).convert("RGBA")
        # restore alpha from original-ish: use luminance mask of non-black? caller handles via alpha paste
    return im
def deathify(im):
    a=im.getchannel('A')
    gray=ImageEnhance.Color(im.convert("RGB")).enhance(0.3).convert("RGBA")
    gray.putalpha(a)
    d=ImageDraw.Draw(gray)
    for x,y in [(14,58),(30,62),(46,57),(22,52),(40,52)]:
        ell(d,[x-3,y-2,x+3,y+2],(138,141,147,160))
    return gray

# ---------- HUMANOID 64x96 (hero + NPC) ----------
def humanoid(spec, direction="down", frame="idle", phase=0):
    im=Image.new("RGBA",(64,96),(0,0,0,0)); d=ImageDraw.Draw(im)
    bob=[0,-1,0,-2][phase%4] if frame=="walk" else (0 if phase%2==0 else -1)
    if frame=="death": bob=10+phase*4
    lean=3 if frame=="attack" else (-3 if frame=="hurt" else 0)
    cx=32+lean; top=8+bob
    shadow(d,32,92,20)
    skin=spec.get('skin',C['skin']); cloth=spec['cloth']; cloth_d=spec.get('cloth_d',C['char2'])
    pants=spec.get('pants',C['char2']); accent=spec['accent']
    # legs with walk phase
    lp=[0,6,0,-6][phase%4] if frame=="walk" else 0
    for s,off in ((-1,lp),(1,-lp)):
        hip=(cx+s*7,62+bob); foot=(cx+s*9+ (off if direction in('left','right') else s*abs(off)//2),90)
        line(d,[hip,(foot[0],76+bob),foot],C['char'],11)
        line(d,[hip,(foot[0],76+bob),foot],pants,7)
        poly(d,[(foot[0]-6,90),(foot[0]+7,90),(foot[0]+7,94),(foot[0]-6,94)],C['scorch'],C['char'],1)  # boot
    # robe skirt for robed NPCs
    if spec.get('robe'):
        poly(d,[(cx-15,52+bob),(cx+15,52+bob),(cx+19,88),(cx+6,82),(cx,90),(cx-7,82),(cx-19,88)],cloth,C['char'],2)
        poly(d,[(cx-15,52+bob),(cx,52+bob),(cx-4,86),(cx-19,88)],cloth_d)
        line(d,[(cx,54+bob),(cx,84)],accent,2)
    # torso: broad shoulders, shading, belt, trim
    poly(d,[(cx-17,34+bob),(cx+17,34+bob),(cx+14,64+bob),(cx-14,64+bob)],cloth,C['char'],2)
    poly(d,[(cx-17,34+bob),(cx-2,34+bob),(cx-4,64+bob),(cx-14,64+bob)],cloth_d)
    line(d,[(cx-14,58+bob),(cx+14,58+bob)],C['copper_d'],5)
    rect(d,[cx-4,55+bob,cx+4,61+bob],C['gold'],C['char'],1)
    if spec.get('apron'):
        poly(d,[(cx-11,40+bob),(cx+11,40+bob),(cx+13,66+bob),(cx-13,66+bob)],C['copper_d'],C['char'],2)
        poly(d,[(cx-11,40+bob),(cx,40+bob),(cx-2,66+bob),(cx-13,66+bob)],"#6E4420")
        rect(d,[cx-7,52+bob,cx+7,60+bob],None,C['copper'],2)
        line(d,[(cx-11,40+bob),(cx-15,34+bob)],C['copper'],3); line(d,[(cx+11,40+bob),(cx+15,34+bob)],C['copper'],3)
    if spec.get('sash'):
        line(d,[(cx-15,38+bob),(cx+14,56+bob)],accent,6); line(d,[(cx-15,38+bob),(cx+14,56+bob)],C['gold'],2)
    if spec.get('pack'):
        rect(d,[cx+13,36+bob,cx+24,58+bob],C['copper_d'],C['char'],2)
        rect(d,[cx+15,40+bob,cx+22,48+bob],C['sand'],C['char'],1)
        ell(d,[cx+15,50+bob,cx+22,57+bob],C['teal'],C['char'],1)
    # arms
    swing=[0,5,0,-5][phase%4] if frame=="walk" else 0
    arm_raise = frame in ("attack","mine","chop")
    for s in (-1,1):
        sx,sy=cx+s*16,38+bob
        if s==1 and arm_raise:
            ex,ey=cx+24,20+bob
        elif s==1 and spec.get('prop') in ('staff','rod','lantern'):
            ex,ey=cx+22,58+bob
        else:
            ex,ey=cx+s*21,60+bob+(swing if s==-1 else -swing)
        line(d,[(sx,sy),(ex,ey)],C['char'],11); line(d,[(sx,sy),(ex,ey)],cloth,7)
        line(d,[(sx,sy),(cx+s*19,48+bob)],skin,6)  # rolled sleeve forearm hint
        ell(d,[ex-4,ey-4,ex+4,ey+4],skin,C['char'],1)
    # props in right hand
    hx_,hy_=(cx+24,20+bob) if arm_raise else (cx+22,58+bob)
    prop=spec.get('prop')
    if prop=='hammer' or frame in('attack','mine','chop'):
        ang=-30 if arm_raise else 20
        ex,ey=hx_+int(16*math.sin(math.radians(ang+40))),hy_-16 if arm_raise else hy_+8
        line(d,[(hx_,hy_),(ex,ey)],C['scorch'],5)
        poly(d,[(ex-10,ey-7),(ex+10,ey-7),(ex+10,ey+5),(ex-10,ey+5)],C['iron'],C['char'],2)
        line(d,[(ex-10,ey-1),(ex+10,ey-1)],C['copper'],3)
        if frame=="attack":
            d.arc([cx-6,2,cx+34,44],start=-70,end=50,fill=hx(C['bone'],200),width=4)
            d.arc([cx-2,6,cx+30,40],start=-70,end=50,fill=hx(C['flame'],160),width=2)
    elif prop=='staff':
        line(d,[(hx_,hy_+26),(hx_+3,hy_-34)],C['scorch'],5)
        glow(im,hx_+3,hy_-38,12,C['flame'],80)
        poly(d,[(hx_+3,hy_-48),(hx_+10,hy_-38),(hx_+3,hy_-28),(hx_-4,hy_-38)],C['flame'],C['flame_d'],2)
    elif prop=='rod':
        line(d,[(hx_-6,hy_+18),(hx_+18,hy_-30)],C['copper_d'],3)
        line(d,[(hx_+18,hy_-30),(hx_+18,hy_-6)],C['bone'],1)
        ell(d,[hx_+15,hy_-9,hx_+21,hy_-3],C['red'],C['char'],1)
    elif prop=='lantern':
        line(d,[(hx_,hy_),(hx_,hy_+6)],C['char'],2)
        glow(im,hx_,hy_+14,13,C['ember_y'],80)
        rect(d,[hx_-6,hy_+6,hx_+6,hy_+22],C['ember_y'],C['copper_d'],2)
        line(d,[(hx_,hy_+6),(hx_,hy_+22)],C['copper_d'],2)
    elif prop=='scales':
        line(d,[(hx_,hy_-16),(hx_,hy_+16)],C['copper'],3)
        line(d,[(hx_-13,hy_-14),(hx_+13,hy_-14)],C['copper'],3)
        for s in (-1,1):
            line(d,[(hx_+s*13,hy_-14),(hx_+s*8,hy_-2)],C['bone'],1); line(d,[(hx_+s*13,hy_-14),(hx_+s*18,hy_-2)],C['bone'],1)
            d.pieslice([hx_+s*13-9,hy_-8,hx_+s*13+9,hy_+6],0,180,fill=hx(C['gold']),outline=hx(C['char']))
    elif prop=='stone_hammer':
        line(d,[(hx_,hy_+18),(hx_+8,hy_-14)],C['scorch'],6)
        poly(d,[(hx_-2,hy_-24),(hx_+20,hy_-20),(hx_+18,hy_-6),(hx_-4,hy_-8)],C['ash_d'],C['char'],2)
    # head
    hy=top+12
    ell(d,[cx-11,hy-12,cx+11,hy+12],skin,C['char'],2)
    if direction=='down':
        eyes(d,cx,hy,5,C['char'],frame,2)
        line(d,[(cx-3,hy+7),(cx+3,hy+7)],C['skin_d'],2)
        if spec.get('beard'):
            poly(d,[(cx-9,hy+4),(cx+9,hy+4),(cx+5,hy+20),(cx,hy+24),(cx-5,hy+20)],spec['beard'],C['char'],1)
            line(d,[(cx-3,hy+8),(cx+3,hy+8)],C['skin_d'],2)
    elif direction=='up':
        poly(d,[(cx-11,hy-12),(cx+11,hy-12),(cx+9,hy+10),(cx-9,hy+10)],spec.get('hair',C['scorch']))
    else:
        s=1 if direction=='right' else -1
        ell(d,[cx+s*3-2,hy-2,cx+s*3+2,hy+2],C['char'])
        poly(d,[(cx+s*10,hy),(cx+s*15,hy+3),(cx+s*10,hy+5)],skin,C['char'],1)
        if spec.get('beard'):
            poly(d,[(cx+s*2,hy+5),(cx+s*11,hy+5),(cx+s*8,hy+20),(cx,hy+18)],spec['beard'],C['char'],1)
    # headwear
    hw=spec.get('headwear')
    if hw=='wrap':
        poly(d,[(cx-13,hy-8),(cx+13,hy-8),(cx+10,hy-18),(cx-8,hy-19)],accent,C['char'],2)
        line(d,[(cx-13,hy-11),(cx+13,hy-11)],C['gold'],3)
        poly(d,[(cx+10,hy-14),(cx+17,hy+2),(cx+11,hy+4)],accent,C['char'],1)
    elif hw=='hood':
        poly(d,[(cx,hy-22),(cx+16,hy-4),(cx+13,hy+14),(cx+8,hy+2),(cx-8,hy+2),(cx-13,hy+14),(cx-16,hy-4)],cloth_d,C['char'],2)
        if direction=='down': eyes(d,cx,hy,5,C['flame'],frame,2)
    elif hw=='veil':
        poly(d,[(cx-12,hy-17),(cx+12,hy-17),(cx+15,hy+18),(cx+7,hy+10),(cx-7,hy+10),(cx-15,hy+18)],accent,C['char'],2)
        ell(d,[cx-8,hy-9,cx+8,hy+9],skin,C['char'],1)
        if direction=='down': eyes(d,cx,hy,5,C['char'],frame,2)
        ell(d,[cx-3,hy-20,cx+3,hy-14],C['gold'],C['char'],1)
    elif hw=='cap':
        poly(d,[(cx-12,hy-9),(cx+12,hy-9),(cx+8,hy-18),(cx-8,hy-18)],accent,C['char'],2)
        line(d,[(cx-14,hy-9),(cx+14,hy-9)],C['copper'],3)
    if spec.get('ember_cracks'):
        for pts in [[(cx-12,40+bob),(cx-6,48+bob),(cx-10,56+bob)],[(cx+10,42+bob),(cx+5,52+bob)]]:
            line(d,pts,C['vein'],2)
        glow(im,cx,48+bob,14,C['ember'],45)
    if frame=="hurt":
        ov=Image.new("RGBA",im.size,(192,57,43,50)); im.alpha_composite(ov)
    if frame=="death":
        im=deathify(im.rotate(-18,expand=False,center=(32,80)))
    return im

HERO=dict(cloth=C['cloth'],cloth_d="#C9BFA6",pants=C['char2'],accent=C['copper'],apron=True,headwear='wrap',prop='hammer',beard=C['scorch'])
NPCS={
 'rasif':dict(cloth=C['char2'],cloth_d=C['ink'],accent=C['flame_d'],robe=True,headwear='hood',prop='staff',beard=C['ash_l']),
 'qatir':dict(cloth=C['scorch'],cloth_d=C['char'],accent=C['ember'],apron=True,headwear='cap',prop='hammer',beard=C['char'],ember_cracks=True,skin="#8A5A3A"),
 'barbur':dict(cloth=C['teal'],cloth_d="#1E5652",accent=C['sand'],headwear='cap',prop='rod',beard=C['ash_l'],sash=True),
 'shuaa':dict(cloth=C['violet'],cloth_d="#3E3158",accent=C['gold'],headwear='wrap',prop='lantern',pack=True,sash=True),
 'salama':dict(cloth=C['sand'],cloth_d=C['copper_d'],accent=C['teal'],robe=True,headwear='veil',prop='scales'),
 'hajar':dict(cloth=C['ash_d'],cloth_d=C['char2'],accent=C['copper'],apron=True,headwear='cap',prop='stone_hammer',beard=C['ash_d'],skin="#A87A52"),
}

# ---------- CREATURES 64x64 ----------
# spec: archetype, main, dark, accent, eye, extra
MOBS={
 'ayn_alzill':('eye',C['char'],C['violet'],C['flame'],C['flame']),
 'bone_camel':('camel',C['bone'],"#B8AE96",C['copper'],C['ember']),
 'difdaa_alatma':('frog',"#2E5A4A","#1E3E32",C['flame'],C['ember_y']),
 'foundry_guard':('golem',C['ash_d'],C['char2'],C['ember'],C['ember_y']),
 'frost_wolf':('wolf',C['ice'],"#6FA8C0",C['bone'],C['flame_d']),
 'ghatis_saghir':('diver',C['teal'],"#1E5652",C['copper'],C['flame']),
 'hamsa_saghira':('wisp',C['violet'],"#3E3158",C['flame'],C['bone']),
 'haris_alfaragh':('golem',C['violet'],C['ink'],C['flame'],C['flame']),
 'haris_alsitar':('spider',C['violet'],C['char'],C['bone'],C['flame']),
 'heat_blower':('humanoid',C['sand'],C['copper_d'],C['ember'],C['ember_y']),
 'ice_sculptor':('humanoid',C['ice'],"#6FA8C0",C['flame_d'],C['flame_d']),
 'iron_bear':('bear',C['ash_d'],C['char2'],C['iron'],C['ember']),
 'jamra_zahifa':('crawler',C['rust'],C['scorch'],C['ember'],C['ember_y']),
 'jidhr_jai':('root',C['mud'],C['scorch'],C['moss'],C['ember_y']),
 'kalb_alahd':('wolf',C['ash_d'],C['char2'],C['gold'],C['flame']),
 'nafikh_aljamr':('humanoid',C['rust'],C['scorch'],C['ember_y'],C['ember_y']),
 'nasij_saghir':('spider',C['violet'],"#3E3158",C['bone'],C['flame']),
 'ramad_mashi':('humanoid',C['ash_l'],C['ash_d'],C['ember'],C['ember']),
 'raqis_aldukhan':('dancer',C['ash_l'],C['ash_d'],C['flame'],C['bone']),
 'sand_crawler':('crawler',C['sand'],C['copper_d'],C['rust'],C['char']),
 'saratan_alnuhas':('crab',C['copper'],C['copper_d'],C['teal'],C['char']),
 'sayyad_alqasab':('humanoid',C['moss'],"#33502E",C['sand'],C['ember_y']),
 'shade_thief':('humanoid',C['violet'],C['ink'],C['violet'],C['flame']),
 'shahid_alhibr':('humanoid',"#3A4460",C['ink'],C['bone'],C['flame']),
 'thuban_albarq':('serpent',C['teal'],"#1E5652",C['ember_y'],C['ember_y']),
 'wahsh_altin':('bear',C['mud'],"#3E2E1E",C['moss'],C['ember_y']),
 'zill_al_arsh':('dancer',C['violet'],C['ink'],C['violet'],C['flame']),
}

def creature(spec,pose="idle",phase=0,size=(64,64),saddle=False,small=False):
    arch,main,dark,accent,eyec=spec
    W,H=size; im=Image.new("RGBA",(W,H),(0,0,0,0)); d=ImageDraw.Draw(im)
    cx=W//2; bob=[0,-2,0,-1][phase%4] if pose=="move" else (0 if phase%2==0 else -1)
    if pose=="death": bob=8
    lean=3 if pose=="telegraph" else (-3 if pose=="hurt" else 0); cx+=lean
    shadow(d,W//2,H-5,W//3)
    if pose=="telegraph":
        d.ellipse([6,H-14,W-6,H-2],outline=hx(C['red']),width=3)
        d.ellipse([12,H-11,W-12,H-5],outline=hx(C['ember_y']),width=2)
    legph=[0,5,0,-5][phase%4] if pose=="move" else 0
    def legs(xs,y0,y1,col,wdt=7):
        for i,x in enumerate(xs):
            off=legph if i%2==0 else -legph
            line(d,[(x,y0),(x+off//2,(y0+y1)//2),(x+off,y1)],C['char'],wdt+4)
            line(d,[(x,y0),(x+off//2,(y0+y1)//2),(x+off,y1)],col,wdt)
    if arch in ('wolf','bear'):
        legs([cx-18,cx-8,cx+10,cx+20],44+bob,H-6,dark,8 if arch=='bear' else 6)
        ell(d,[cx-26,22+bob,cx+22,48+bob],main,C['char'],2)  # body
        ell(d,[cx-26,22+bob,cx-2,48+bob],dark)
        # fur spikes / plates
        for x in range(cx-22,cx+18,8):
            poly(d,[(x,26+bob),(x+4,16+bob),(x+8,26+bob)],dark,C['char'],1)
        if arch=='bear':
            for x in (cx-14,cx+2):
                poly(d,[(x,24+bob),(x+12,24+bob),(x+10,40+bob),(x+2,40+bob)],accent,C['char'],1)
        # head right
        ell(d,[cx+12,14+bob,cx+34,36+bob],main,C['char'],2)
        poly(d,[(cx+26,26+bob),(cx+40,30+bob),(cx+26,36+bob)],dark,C['char'],1)  # snout
        for s in (-1,1): poly(d,[(cx+16+s*2,16+bob),(cx+20+s*4,6+bob),(cx+24,16+bob)],dark,C['char'],1)
        eyes(d,cx+24,24+bob,0,eyec,pose,3) if False else ell(d,[cx+22,21+bob,cx+28,27+bob],eyec,C['char'],1)
        for x in (cx+30,cx+35): poly(d,[(x,32+bob),(x+3,32+bob),(x+1,38+bob)],C['bone'])
        line(d,[(cx-24,28+bob),(cx-34,18+bob)],dark,7)  # tail
        if saddle:
            poly(d,[(cx-12,20+bob),(cx+10,20+bob),(cx+8,34+bob),(cx-10,34+bob)],C['copper_d'],C['char'],2)
            rect(d,[cx-6,16+bob,cx+6,24+bob],C['red'],C['char'],1)
    elif arch=='camel':
        legs([cx-20,cx-10,cx+14,cx+24],40+bob,H-6,dark,6)
        ell(d,[cx-28,20+bob,cx+24,44+bob],main,C['char'],2)
        poly(d,[(cx-14,22+bob),(cx-4,8+bob),(cx+6,22+bob)],dark,C['char'],2)  # hump
        line(d,[(cx+18,30+bob),(cx+32,12+bob)],C['char'],13); line(d,[(cx+18,30+bob),(cx+32,12+bob)],main,9)
        ell(d,[cx+26,4+bob,cx+44,18+bob],main,C['char'],2)
        ell(d,[cx+34,9+bob,cx+39,14+bob],eyec)
        for x in (cx-18,cx-2,cx+12): line(d,[(x,26+bob),(x+4,38+bob)],dark,2)  # ribs
        if saddle:
            poly(d,[(cx-16,16+bob),(cx+8,16+bob),(cx+6,32+bob),(cx-14,32+bob)],C['teal'],C['char'],2)
            line(d,[(cx-16,24+bob),(cx+8,24+bob)],C['gold'],3)
    elif arch=='frog':
        for s in (-1,1):
            ell(d,[cx+s*22-10,42+bob,cx+s*22+10,58+bob],dark,C['char'],2)
            for k in (-6,0,6): line(d,[(cx+s*26,56+bob),(cx+s*32,60+bob+k//2)],main,3)
        ell(d,[cx-24,20+bob,cx+24,54+bob],main,C['char'],2)
        ell(d,[cx-14,34+bob,cx+14,54+bob],C['bone'])
        for s in (-1,1):
            ell(d,[cx+s*13-8,8+bob,cx+s*13+8,24+bob],main,C['char'],2)
            ell(d,[cx+s*13-4,12+bob,cx+s*13+4,20+bob],eyec,C['char'],1)
        d.arc([cx-14,28+bob,cx+14,44+bob],0,180,fill=hx(C['char']),width=3)
        for x,y in [(cx-18,30),(cx+16,26),(cx-8,22)]: ell(d,[x-3,y+bob-3,x+3,y+bob+3],accent)
        if saddle: rect(d,[cx-12,18+bob,cx+12,30+bob],C['copper_d'],C['char'],2)
    elif arch=='crab':
        for s in (-1,1):
            for j in range(3):
                line(d,[(cx+s*16,42+bob),(cx+s*(26+j*3),36+j*7+bob),(cx+s*30,56+bob)],dark,6)
            ell(d,[cx+s*24-11,14+bob,cx+s*24+11,34+bob],main,C['char'],2)  # claw
            poly(d,[(cx+s*24,14+bob),(cx+s*34,6+bob),(cx+s*30,20+bob)],accent,C['char'],1)
        ell(d,[cx-22,24+bob,cx+22,52+bob],main,C['char'],2)
        ell(d,[cx-22,24+bob,cx,52+bob],dark)
        for x in range(cx-16,cx+18,8): line(d,[(x,28+bob),(x,48+bob)],dark,2)
        for s in (-1,1):
            line(d,[(cx+s*7,26+bob),(cx+s*9,14+bob)],dark,4)
            ell(d,[cx+s*9-4,8+bob,cx+s*9+4,16+bob],eyec,C['char'],1)
    elif arch=='spider':
        for s in (-1,1):
            for j in range(4):
                line(d,[(cx+s*10,36+bob),(cx+s*(24+j*3),24+j*8+bob),(cx+s*30,58+bob)],C['char'],6)
                line(d,[(cx+s*10,36+bob),(cx+s*(24+j*3),24+j*8+bob),(cx+s*30,58+bob)],dark,3)
        ell(d,[cx-18,26+bob,cx+18,56+bob],main,C['char'],2)
        ell(d,[cx-12,10+bob,cx+12,32+bob],dark,C['char'],2)
        eyes(d,cx,20+bob,5,eyec,pose,3)
        for s in (-1,1):
            ell(d,[cx+s*10-2,14+bob,cx+s*10+2,18+bob],eyec); ell(d,[cx+s*9-2,26+bob,cx+s*9+2,30+bob],accent)
            poly(d,[(cx+s*5,30+bob),(cx+s*9,30+bob),(cx+s*6,38+bob)],C['bone'])
        poly(d,[(cx,36+bob),(cx+7,44+bob),(cx,52+bob),(cx-7,44+bob)],accent,C['char'],1)
    elif arch=='eye':
        for s in (-1,1):
            poly(d,[(cx+s*10,30+bob),(cx+s*30,14+bob),(cx+s*26,38+bob)],dark,C['char'],2)  # wing
            line(d,[(cx+s*8,46+bob),(cx+s*14,58+bob)],dark,4)
        glow(im,cx,32+bob,22,accent,60)
        ell(d,[cx-20,12+bob,cx+20,52+bob],C['bone'],C['char'],2)
        ell(d,[cx-13,19+bob,cx+13,45+bob],accent,C['char'],2)
        ell(d,[cx-6,25+bob,cx+6,39+bob],C['char'])
        ell(d,[cx-2,27+bob,cx+2,31+bob],C['bone'])
        for a in range(0,360,45):
            x1=cx+int(19*math.cos(math.radians(a))); y1=32+bob+int(19*math.sin(math.radians(a)))
            line(d,[(x1,y1),(cx+int(13*math.cos(math.radians(a))),32+bob+int(13*math.sin(math.radians(a))))],C['red'],2)
    elif arch=='wisp':
        glow(im,cx,30+bob,24,accent,80)
        poly(d,[(cx,6+bob),(cx+16,26+bob),(cx+12,48+bob),(cx+4,40+bob),(cx,54+bob),(cx-5,40+bob),(cx-13,48+bob),(cx-16,26+bob)],main,C['char'],2)
        poly(d,[(cx,6+bob),(cx+9,28+bob),(cx,46+bob),(cx-9,28+bob)],dark)
        eyes(d,cx,28+bob,6,eyec,pose,3)
        ell(d,[cx-3,38+bob,cx+3,44+bob],C['char'])
        for s in (-1,1): line(d,[(cx+s*13,34+bob),(cx+s*22,44+bob)],dark,6)
    elif arch=='serpent':
        pts=[(cx-24,52),(cx-10,40+bob),(cx+6,50),(cx+14,34+bob),(cx+8,20+bob)]
        line(d,pts,C['char'],17); line(d,pts,main,12); line(d,pts,accent,3)
        for x,y in pts[1:-1]: ell(d,[x-4,y-4,x+4,y+4],dark)
        ell(d,[cx,6+bob,cx+24,26+bob],main,C['char'],2)
        ell(d,[cx+13,12+bob,cx+18,17+bob],eyec)
        line(d,[(cx+22,18+bob),(cx+30,16+bob)],C['red'],3); line(d,[(cx+30,16+bob),(cx+34,12+bob)],C['red'],2); line(d,[(cx+30,16+bob),(cx+34,20+bob)],C['red'],2)
        poly(d,[(cx+8,8+bob),(cx+12,0+bob),(cx+16,8+bob)],accent,C['char'],1)
    elif arch=='crawler':
        legs([cx-16,cx-6,cx+8,cx+18],44+bob,H-6,dark,6)
        ell(d,[cx-26,24+bob,cx+24,50+bob],main,C['char'],2)
        for x in range(cx-20,cx+22,9):
            poly(d,[(x,28+bob),(x+4,14+bob),(x+9,28+bob)],accent,C['char'],1)
            line(d,[(x+4,30+bob),(x+4,46+bob)],dark,2)
        ell(d,[cx+16,28+bob,cx+34,44+bob],dark,C['char'],2)
        ell(d,[cx+25,32+bob,cx+30,37+bob],eyec)
        glow(im,cx-4,36+bob,12,accent,50)
    elif arch=='root':
        for s in (-1,1):
            line(d,[(cx+s*10,44+bob),(cx+s*24,58)],dark,8)
            line(d,[(cx+s*12,30+bob),(cx+s*28,20+bob)],dark,7)
            for k in (-6,0,6): line(d,[(cx+s*28,20+bob),(cx+s*34,14+bob+k)],main,3)
        poly(d,[(cx-16,58),(cx-10,18+bob),(cx,8+bob),(cx+12,18+bob),(cx+16,58)],main,C['char'],2)
        for pts in [[(cx-8,24+bob),(cx-4,40+bob)],[(cx+8,22+bob),(cx+4,44+bob)]]: line(d,pts,dark,3)
        glow(im,cx,36+bob,13,accent,60)
        ell(d,[cx-6,30+bob,cx+6,42+bob],C['ember_y'],C['rust'],2)
        eyes(d,cx,20+bob,6,eyec,pose,2)
        for x in (cx-14,cx+10): ell(d,[x-5,6+bob,x+5,14+bob],accent,C['char'],1)
    elif arch=='dancer':
        poly(d,[(cx,8+bob),(cx+18,34+bob),(cx+22,58),(cx+8,50),(cx,60),(cx-8,50),(cx-22,58),(cx-18,34+bob)],main,C['char'],2)
        poly(d,[(cx,8+bob),(cx+10,36+bob),(cx,54),(cx-10,36+bob)],dark)
        ell(d,[cx-10,12+bob,cx+10,32+bob],dark,C['char'],2)
        eyes(d,cx,22+bob,5,eyec,pose,3)
        for s in (-1,1):
            ey=18+bob if pose=="telegraph" else 42+bob
            line(d,[(cx+s*13,34+bob),(cx+s*26,ey)],dark,7)
            ell(d,[cx+s*26-4,ey-4,cx+s*26+4,ey+4],accent,C['char'],1)
        line(d,[(cx-12,44+bob),(cx+12,44+bob)],accent,3)
    elif arch=='diver':
        legs([cx-8,cx+8],44+bob,H-6,dark,7)
        poly(d,[(cx-15,28+bob),(cx+15,28+bob),(cx+12,50+bob),(cx-12,50+bob)],main,C['char'],2)
        ell(d,[cx-8,34+bob,cx+8,48+bob],C['copper'],C['char'],1)
        for s in (-1,1): line(d,[(cx+s*14,32+bob),(cx+s*24,46+bob)],dark,8)
        ell(d,[cx-14,4+bob,cx+14,32+bob],C['copper'],C['char'],2)  # helm
        ell(d,[cx-9,10+bob,cx+9,27+bob],C['ink'],C['copper_d'],2)
        eyes(d,cx,18+bob,4,eyec,pose,2)
        for x,y in [(cx-22,16),(cx+22,10),(cx+26,24)]: d.ellipse([x-3,y+bob-3,x+3,y+bob+3],outline=hx(C['flame']),width=2)
        line(d,[(cx+24,46+bob),(cx+30,20+bob)],C['iron'],3)
        poly(d,[(cx+30,12+bob),(cx+35,22+bob),(cx+26,22+bob)],C['iron'],C['char'],1)
    else:  # humanoid / golem
        big=arch=='golem'
        legs([cx-9,cx+9],46+bob,H-6,dark,9 if big else 7)
        wdt=19 if big else 15
        poly(d,[(cx-wdt,26+bob),(cx+wdt,26+bob),(cx+wdt-3,52+bob),(cx-wdt+3,52+bob)],main,C['char'],2)
        poly(d,[(cx-wdt,26+bob),(cx,26+bob),(cx-2,52+bob),(cx-wdt+3,52+bob)],dark)
        poly(d,[(cx,32+bob),(cx+7,40+bob),(cx,48+bob),(cx-7,40+bob)],accent,C['char'],1)
        line(d,[(cx-wdt+2,48+bob),(cx+wdt-2,48+bob)],C['copper_d'],4)
        for s in (-1,1):
            ey=16+bob if pose=="telegraph" else 50+bob
            line(d,[(cx+s*wdt,30+bob),(cx+s*(wdt+9),ey)],C['char'],13 if big else 10)
            line(d,[(cx+s*wdt,30+bob),(cx+s*(wdt+9),ey)],dark,9 if big else 7)
            ell(d,[cx+s*(wdt+9)-5,ey-5,cx+s*(wdt+9)+5,ey+5],main,C['char'],1)
            if big: ell(d,[cx+s*wdt-9,20+bob,cx+s*wdt+9,36+bob],C['copper_d'],C['char'],2)
        ell(d,[cx-11,6+bob,cx+11,28+bob],main,C['char'],2)
        poly(d,[(cx-12,12+bob),(cx+12,12+bob),(cx+9,4+bob),(cx-9,4+bob)],dark,C['char'],1)
        eyes(d,cx,18+bob,5,eyec,pose,2)
        if big:
            for pts in [[(cx-12,30+bob),(cx-6,38+bob)],[(cx+12,32+bob),(cx+7,42+bob)]]: line(d,pts,accent,2)
    if pose=="hurt":
        ov=Image.new("RGBA",im.size,(192,57,43,55)); im.alpha_composite(ov)
    if pose=="death":
        im=deathify(im)
    return im

PETS={
 'ash_pup':('wolf',C['ash_l'],C['ash_d'],C['ember'],C['char']),
 'shadow_owl':('eye',C['char'],C['violet'],C['flame'],C['flame']),
 'copper_crab':('crab',C['copper'],C['copper_d'],C['teal'],C['char']),
 'sahd_falcon':('dancer',C['sand'],C['copper_d'],C['ember'],C['char']),
 'frost_pup':('wolf',C['ice'],"#6FA8C0",C['bone'],C['flame_d']),
}
# falcon special-case via dancer is weak; override below with bird drawing
def falcon(pose,phase):
    im=Image.new("RGBA",(64,64),(0,0,0,0)); d=ImageDraw.Draw(im)
    bob=[0,-3,0,-2][phase%4] if pose=="move" else 0; cx=32
    shadow(d,32,59,16)
    flap=10 if phase%2 else 0
    for s in (-1,1):
        poly(d,[(cx+s*6,30+bob),(cx+s*30,16-flap+bob),(cx+s*28,34+bob),(cx+s*10,40+bob)],C['copper_d'],C['char'],2)
        for k in range(3): line(d,[(cx+s*12,32+bob),(cx+s*(24-k*3),22-flap+k*5+bob)],C['sand'],2)
    ell(d,[cx-11,20+bob,cx+11,48+bob],C['sand'],C['char'],2)
    ell(d,[cx-7,30+bob,cx+7,48+bob],C['bone'])
    ell(d,[cx-9,8+bob,cx+9,26+bob],C['copper'],C['char'],2)
    eyes(d,cx,16+bob,4,C['char'],pose,2)
    poly(d,[(cx-4,19+bob),(cx+4,19+bob),(cx,27+bob)],C['gold'],C['char'],1)
    poly(d,[(cx-8,46+bob),(cx+8,46+bob),(cx+4,58+bob),(cx-4,58+bob)],C['copper_d'],C['char'],1)
    return im

def owl(pose,phase):
    im=Image.new("RGBA",(64,64),(0,0,0,0)); d=ImageDraw.Draw(im)
    bob=[0,-3,0,-2][phase%4] if pose=="move" else 0; cx=32
    shadow(d,32,59,15)
    flap=8 if phase%2 else 0
    for s in (-1,1):
        poly(d,[(cx+s*10,28+bob),(cx+s*28,18-flap+bob),(cx+s*24,42+bob),(cx+s*10,44+bob)],C['violet'],C['char'],2)
        for k in range(3): line(d,[(cx+s*13,32+bob),(cx+s*(23-k*2),26-flap+k*6+bob)],C['flame_d'],2)
    ell(d,[cx-15,14+bob,cx+15,52+bob],C['char2'],C['char'],2)
    ell(d,[cx-10,32+bob,cx+10,52+bob],C['ash_l'])
    for s in (-1,1):
        poly(d,[(cx+s*12,16+bob),(cx+s*16,4+bob),(cx+s*6,12+bob)],C['violet'],C['char'],1)  # ear tufts
        ell(d,[cx+s*7-7,18+bob,cx+s*7+7,32+bob],C['bone'],C['char'],1)
        ell(d,[cx+s*7-3,22+bob,cx+s*7+3,28+bob],C['flame'],C['char'],1)
    poly(d,[(cx-4,30+bob),(cx+4,30+bob),(cx,37+bob)],C['gold'],C['char'],1)
    d.arc([20,40+bob,44,58+bob],0,180,fill=hx(C['gold']),width=3)  # collar
    ell(d,[cx-3,50+bob,cx+3,56+bob],C['flame'],C['char'],1)
    return im

MOUNTS={
 'ash_horse':('wolf',C['ash_l'],C['ash_d'],C['ember'],C['char']),
 'bone_camel':('camel',C['bone'],"#B8AE96",C['teal'],C['ember']),
 'iron_wolf':('wolf',C['ash_d'],C['char2'],C['iron'],C['ember']),
 'marsh_frog':('frog',"#2E5A4A","#1E3E32",C['flame'],C['ember_y']),
}
def horse(pose,phase):
    im=Image.new("RGBA",(96,64),(0,0,0,0)); d=ImageDraw.Draw(im)
    bob=[0,-2,0,-1][phase%4] if pose=="move" else 0; cx=44
    shadow(d,48,59,34); legph=[0,6,0,-6][phase%4] if pose=="move" else 0
    for i,x in enumerate([cx-26,cx-16,cx+16,cx+26]):
        off=legph if i%2==0 else -legph
        line(d,[(x,40+bob),(x+off//2,50),(x+off,58)],C['char'],10)
        line(d,[(x,40+bob),(x+off//2,50),(x+off,58)],C['ash_d'],6)
    ell(d,[cx-34,18+bob,cx+30,44+bob],C['ash_l'],C['char'],2)
    ell(d,[cx-34,18+bob,cx-4,44+bob],C['ash_d'])
    line(d,[(cx+22,28+bob),(cx+38,10+bob)],C['char'],16); line(d,[(cx+22,28+bob),(cx+38,10+bob)],C['ash_l'],11)
    poly(d,[(cx+32,4+bob),(cx+52,10+bob),(cx+50,20+bob),(cx+34,18+bob)],C['ash_l'],C['char'],2)
    ell(d,[cx+40,10+bob,cx+45,15+bob],C['ember'])
    for i in range(5): poly(d,[(cx+18+i*4,22+bob-i*3),(cx+14+i*4,10+bob-i*3),(cx+24+i*4,18+bob-i*3)],C['char'],C['char'],1)  # mane
    line(d,[(cx-32,24+bob),(cx-44,44+bob)],C['char'],8)  # tail
    poly(d,[(cx-14,16+bob),(cx+12,16+bob),(cx+10,34+bob),(cx-12,34+bob)],C['copper_d'],C['char'],2)
    rect(d,[cx-8,12+bob,cx+8,20+bob],C['red'],C['char'],1)
    line(d,[(cx-14,25+bob),(cx+12,25+bob)],C['gold'],3)
    return im

def sheet(title, rows, cell, path, label_w=110):
    # rows: list of (label, [images])
    cols=max(len(r[1]) for r in rows)
    W=label_w+cols*cell; H=28+len(rows)*cell
    im=Image.new("RGB",(W,H),(24,26,32)); d=ImageDraw.Draw(im)
    try: font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",13)
    except: font=ImageFont.load_default()
    d.text((8,6),title,fill=(216,210,196),font=font)
    for ri,(label,imgs) in enumerate(rows):
        y=28+ri*cell
        d.text((6,y+cell//2-7),label,fill=(242,181,68),font=font)
        for ci,img in enumerate(imgs):
            x=label_w+ci*cell
            # checker
            for yy in range(y,y+cell,16):
                for xx in range(x,x+cell,16):
                    if ((xx+yy)//16)%2==0: d.rectangle([xx,yy,xx+15,yy+15],fill=(42,46,54))
            thumb=img.copy(); thumb.thumbnail((cell-6,cell-6),Image.NEAREST)
            im.paste(thumb,(x+(cell-thumb.width)//2,y+(cell-thumb.height)//2),thumb)
    im.save(os.path.join(OUT,path)); print(path,im.size)

def main():
    counts={}
    # HERO
    rows=[]
    for direction in ('down','up','left','right'):
        imgs=[]
        for i in range(2):
            img=humanoid(HERO,direction,'idle',i); save(img,f"btv_char_hero_idle_{direction}{'_2' if i else ''}_v02.png"); imgs.append(img)
        for i in range(1,5):
            img=humanoid(HERO,direction,'walk',i); save(img,f"btv_char_hero_walk_{direction}_{i}_v02.png"); imgs.append(img)
        img=humanoid(HERO,direction,'attack',0); save(img,f"btv_char_hero_attack_{direction}_v02.png"); imgs.append(img)
        rows.append((f"hero {direction}",imgs))
    extra=[]
    for name,frame,ph in [('hurt','hurt',0),('mine_1','mine',0),('mine_2','mine',1),('chop_1','chop',0),('chop_2','chop',1),
                          ('death_1','death',0),('death_2','death',1),('death_3','death',2)]:
        img=humanoid(HERO,'down',frame,ph); save(img,f"btv_char_hero_{name}_v02.png"); extra.append(img)
    rows.append(("hero actions",extra)); counts['hero']=36
    sheet("Beyond the Veil Hero v02 64x96 | idle x2 walk x4 attack / actions",(rows),104,"btv_preview_hero_v02_contact_sheet.png")
    # NPC
    rows=[]
    for slug,spec in NPCS.items():
        imgs=[]
        for i in range(3):
            img=humanoid(spec,'down','idle',i)
            save(img,f"btv_npc_{slug}_idle{'' if i==0 else '_'+str(i+1)}_v02.png"); imgs.append(img)
        rows.append((slug,imgs))
    counts['npc']=len(NPCS)*3
    sheet("Beyond the Veil NPC v02 64x96 idle x3 (incl. new salama/hajar)",rows,104,"btv_preview_npc_v02_contact_sheet.png")
    # MOBS
    rows=[]
    for slug,spec in MOBS.items():
        imgs=[]
        for frame,ph in [('idle',0),('move_1',1),('move_2',3),('telegraph',0),('hurt',0),('death',0)]:
            pose='move' if frame.startswith('move') else frame
            img=creature(spec,pose,ph)
            save(img,f"btv_mon_{slug}_{frame}_v02.png"); imgs.append(img)
        rows.append((slug,imgs))
    counts['mobs']=len(MOBS)*6
    sheet("Beyond the Veil Mobs v02 64x64 | idle move1 move2 telegraph hurt death",rows,72,"btv_preview_mobs_v02_contact_sheet.png",label_w=130)
    # PETS + MOUNTS
    rows=[]
    for slug,spec in PETS.items():
        imgs=[]
        for frame,ph in [('idle',0),('move_1',1),('move_2',3)]:
            pose='move' if frame.startswith('move') else 'idle'
            img=falcon(pose,ph) if slug=='sahd_falcon' else owl(pose,ph) if slug=='shadow_owl' else creature(spec,pose,ph)
            save(img,f"btv_pet_{slug}_{frame}_v02.png"); imgs.append(img)
        rows.append((f"pet {slug}",imgs))
    for slug,spec in MOUNTS.items():
        imgs=[]
        for frame,ph in [('idle',0),('move_1',1),('move_2',3)]:
            pose='move' if frame.startswith('move') else 'idle'
            img=horse(pose,ph) if slug=='ash_horse' else creature(spec,pose,ph,size=(96,64),saddle=True)
            save(img,f"btv_mount_{slug}_{frame}_v02.png"); imgs.append(img)
        rows.append((f"mount {slug}",imgs))
    counts['pets']=15; counts['mounts']=12
    sheet("Beyond the Veil Pets 64x64 + Mounts 96x64 v02 | idle move1 move2",rows,104,"btv_preview_pets_mounts_v02_contact_sheet.png",label_w=150)
    # BOSS move frames from existing v02 idle (bob + dust) to complete animation set
    boss_rows=[]; n=0
    for f in sorted(os.listdir(OUT)):
        if f.startswith('btv_boss_') and f.endswith('_idle_v02.png'):
            slug=f[len('btv_boss_'):-len('_idle_v02.png')]
            base=Image.open(os.path.join(OUT,f)).convert('RGBA')
            imgs=[base]
            for i,dy in enumerate((-3,2),1):
                img=Image.new("RGBA",base.size,(0,0,0,0)); img.alpha_composite(base,(0,dy))
                d=ImageDraw.Draw(img)
                for x in (30,64,98): ell(d,[x-8,116,x+8,122],(138,141,147,120))
                save(img,f"btv_boss_{slug}_move_{i}_v02.png"); imgs.append(img); n+=1
            boss_rows.append((slug,imgs))
    counts['boss_move_new']=n
    sheet("Beyond the Veil Bosses v02 128x128 | idle move1 move2 (full set: boss sheet)",boss_rows,136,"btv_preview_boss_v02_move_sheet.png",label_w=130)
    # v01 vs v02 comparison
    comp=[]
    for label,v1,v2 in [
        ("hero","btv_char_hero_idle_down_v01.png","btv_char_hero_idle_down_v02.png"),
        ("rasif","btv_npc_rasif_idle_v01.png","btv_npc_rasif_idle_v02.png"),
        ("frost_wolf","btv_mon_frost_wolf_idle_v01.png","btv_mon_frost_wolf_idle_v02.png"),
        ("albanna","btv_boss_albanna_idle_v01.png","btv_boss_albanna_idle_v02.png")]:
        imgs=[]
        for p in (v1,v2):
            imgs.append(Image.open(os.path.join(OUT,p)).convert('RGBA'))
        comp.append((label+" v01|v02",imgs))
    sheet("Sprite upgrade comparison v01 (left) vs v02 (right), same display cell",comp,150,"btv_preview_v01_vs_v02_sheet.png",label_w=150)
    print(counts, "total new", sum(counts.values()))

if __name__=="__main__":
    main()

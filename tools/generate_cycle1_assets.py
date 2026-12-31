#!/usr/bin/env python3
"""Beyond the Veil Cycle 1 pixel assets — deterministic code-art, palette-locked.
Design team: Yasmina/Omar/Salma/Youssef/Zineb. Light top-left, charcoal outlines."""
import math, os, random
from PIL import Image, ImageDraw

OUT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/sprites")
os.makedirs(OUT, exist_ok=True)

def C(h, a=255):
    h=h.lstrip('#'); return (int(h[0:2],16),int(h[2:4],16),int(h[4:6],16),a)
# Locked palette
CH=C('#1B1E24'); CHM=C('#2A2E36'); ASHD=C('#4A4A4F'); ASHL=C('#8A8D93')
BONE=C('#D8D2C4'); COP=C('#8C5A2B'); COPB=C('#C47F42'); BLUE=C('#6FC7E8')
BLUED=C('#2E6E9E'); EMB=C('#E86A2C'); EMBY=C('#F2B544'); RUST=C('#7A2E22')
HP=C('#C0392B'); IRON=C('#B9C4CC'); SCOR=C('#3A2A24'); VEIN=C('#FF7A33')
LAVA=C('#FF9A3C'); SMOKE=C('#5A4A44')
SKIN=C('#C68863'); SKIND=C('#9A5F42'); HAIR=C('#3A2A24')
TRANS=(0,0,0,0)

def img(w,h): return Image.new('RGBA',(w,h),TRANS)
def save(im,name):
    im.save(os.path.join(OUT,name)); return name
def P(d,pts,fill,outline=CH,width=1):
    d.polygon(pts,fill=fill)
    if outline: d.line(pts+[pts[0]],fill=outline,width=width,joint='curve')
def E(d,box,fill,outline=CH,width=1):
    d.ellipse(box,fill=fill,outline=outline,width=width)
def R(d,box,fill,outline=None,width=1):
    d.rectangle(box,fill=fill,outline=outline,width=width)
def L(d,pts,fill,width=1): d.line(pts,fill=fill,width=width,joint='curve')
def px(d,x,y,c): 
    if 0<=x<200 and 0<=y<200: d.point((x,y),fill=c)
def speckle(d,w,h,colors,n,seed,box=None):
    rnd=random.Random(seed)
    x0,y0,x1,y1=box or (0,0,w-1,h-1)
    for _ in range(n):
        x=rnd.randint(x0,x1); y=rnd.randint(y0,y1)
        d.point((x,y),fill=rnd.choice(colors))
def shadow(d,cx,cy,rx=10):
    E(d,[cx-rx,cy-2,cx+rx,cy+2],C('#1B1E24',90),outline=None)

# ---------- HERO 32x48 ----------
def hero(direction='down', phase=0, attack=False):
    im=img(32,48); d=ImageDraw.Draw(im)
    bob = 1 if phase==1 else 0
    shadow(d,16,46,9)
    # legs / boots (walk phases offset feet)
    if direction in ('left','right'):
        s = 1 if direction=='right' else -1
        cx=16
        if phase==0: feet=[(cx-3,45),(cx+4,45)]
        elif phase==1: feet=[(cx-5,44),(cx+5,45)]
        else: feet=[(cx+1,45),(cx-4,44)]
        for i,(fx,fy) in enumerate(feet):
            hipx=cx+( -1 if i==0 else 2)
            L(d,[(hipx,33+bob),(fx,fy-2)],CHM,5); L(d,[(hipx,33+bob),(fx,fy-2)],CH,1)
            R(d,[fx-2,fy-2,fx+3,fy],HAIR,CH)  # boot
        # torso profile
        P(d,[(cx-5,17+bob),(cx+5,17+bob),(cx+6,34+bob),(cx-4,34+bob)],BONE)
        P(d,[(cx+1,19+bob),(cx+6,20+bob),(cx+6,34+bob),(cx+1,34+bob)],COP) # apron front
        R(d,[cx-5,27+bob,cx+6,29+bob],HAIR) # belt
        # head profile
        E(d,[cx-5,5+bob,cx+6,17+bob],SKIN)
        # headscarf wrap + tail back
        P(d,[(cx-6,8+bob),(cx-2,3+bob),(cx+5,4+bob),(cx+7,9+bob),(cx+2,10+bob),(cx-4,10+bob)],COPB)
        P(d,[(cx-6*s,8+bob),(cx-10*s,16+bob),(cx-5*s,17+bob)],COP)
        # nose + eye + beard
        px(d,cx+6*s,11+bob,SKIND); px(d,cx+3*s,10+bob,CH)
        P(d,[(cx+2*s,13+bob),(cx+6*s,13+bob),(cx+4*s,18+bob),(cx+1*s,16+bob)],HAIR)
        # arm + hammer (front)
        hx,hy = (cx+11*s, 14+bob) if attack else (cx+9*s,30+bob)
        L(d,[(cx+2*s,20+bob),(cx+7*s,26+bob if not attack else 18+bob)],SKIN,4)
        L(d,[(cx+7*s,26+bob if not attack else 18+bob),(hx,hy)],COP,3) # handle
        # hammer head bright iron
        R(d,[hx-4,hy-3,hx+4,hy+2],IRON,CH); R(d,[hx-4,hy-3,hx,hy-1],BONE)
        if attack: # swing arc
            d.arc([cx-2,2,cx+15*s if s>0 else cx+2,30],start=-60 if s>0 else 120,end=50 if s>0 else 230,fill=C('#B9C4CC',180),width=2)
    else:
        up = direction=='up'
        # legs
        if phase==0: feet=[(11,45),(20,45)]
        elif phase==1: feet=[(10,44),(21,45)]
        else: feet=[(12,45),(19,44)]
        for i,(fx,fy) in enumerate(feet):
            hipx=13 if i==0 else 19
            P(d,[(hipx-3,32+bob),(hipx+3,32+bob),(fx+2,fy-2),(fx-2,fy-2)],CHM)
            R(d,[fx-3,fy-2,fx+3,fy],HAIR,CH)
        # arms behind torso sides
        # left arm
        L(d,[(8,20+bob),(6,30+bob)],BONE,5); L(d,[(6,28+bob),(6,33+bob)],SKIN,4)
        # torso shirt broad shoulders
        P(d,[(7,17+bob),(25,17+bob),(24,34+bob),(8,34+bob)],BONE)
        L(d,[(9,19+bob),(9,32+bob)],ASHL,1)
        if up:
            # apron straps cross on back
            L(d,[(10,18+bob),(22,32+bob)],COP,3); L(d,[(22,18+bob),(10,32+bob)],COP,3)
            R(d,[8,30+bob,24,33+bob],COP,CH)
        else:
            # apron front
            P(d,[(11,20+bob),(21,20+bob),(23,34+bob),(9,34+bob)],COP)
            P(d,[(11,20+bob),(15,20+bob),(14,34+bob),(9,34+bob)],COPB) # lit side
            R(d,[13,27+bob,19,31+bob],C('#6E4520'),CH) # pocket
            L(d,[(11,20+bob),(10,17+bob)],COP,2); L(d,[(21,20+bob),(22,17+bob)],COP,2)
        R(d,[8,32+bob,24,34+bob],HAIR) # belt
        R(d,[15,32+bob,17,34+bob],COPB,CH)
        # satchel
        R(d,[4,29+bob,9,35+bob],COP,CH); R(d,[4,29+bob,9,31+bob],COPB)
        # head
        E(d,[10,5+bob,22,17+bob],SKIN if not up else SKIND)
        if not up:
            px(d,13,11+bob,CH); px(d,19,11+bob,CH) # eyes
            L(d,[(12,9+bob),(14,9+bob)],HAIR,1); L(d,[(18,9+bob),(20,9+bob)],HAIR,1)
            px(d,16,13+bob,SKIND)
            P(d,[(12,14+bob),(20,14+bob),(18,19+bob),(14,19+bob)],HAIR) # beard
        # headscarf
        P(d,[(9,9+bob),(11,3+bob),(21,3+bob),(23,9+bob),(20,8+bob),(12,8+bob)],COPB)
        L(d,[(10,7+bob),(22,7+bob)],COP,2)
        if up: P(d,[(13,8+bob),(19,8+bob),(18,16+bob),(14,16+bob)],COP) # scarf tail
        # right arm + hammer
        if attack:
            L(d,[(24,20+bob),(28,13+bob)],SKIN,4)
            L(d,[(28,13+bob),(29,5+bob)],COP,3)
            R(d,[24,1,31,6],IRON,CH); R(d,[24,1,27,3],BONE)
            d.arc([14,0,31,26],start=-80,end=30,fill=C('#B9C4CC',170),width=2)
        else:
            L(d,[(24,20+bob),(27,29+bob)],BONE,5); L(d,[(27,27+bob),(27,32+bob)],SKIN,4)
            L(d,[(27,31+bob),(28,38+bob)],COP,3)
            R(d,[24,36+bob,31,41+bob],IRON,CH); R(d,[24,36+bob,27,38+bob],BONE)
    return im

def rasif():
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,46,9)
    # robe
    P(d,[(11,15),(21,15),(25,45),(7,45)],CHM)
    P(d,[(11,15),(15,15),(13,45),(7,45)],ASHD) # lit fold
    L(d,[(16,20),(16,44)],CH,1); L(d,[(12,24),(11,44)],CH,1); L(d,[(20,24),(21,44)],CH,1)
    R(d,[10,27,22,29],COP,CH); R(d,[15,27,17,29],BLUE,CH) # belt + blue gem
    # hood + shadow face
    P(d,[(8,16),(10,4),(16,1),(22,4),(24,16),(20,18),(12,18)],ASHD)
    E(d,[11,6,21,17],CH,outline=BLUED)
    px(d,13,11,BLUE); px(d,14,11,BLUE); px(d,18,11,BLUE); px(d,19,11,BLUE) # cold eyes
    L(d,[(13,15),(19,15)],BLUED,1)
    # sleeves/hands
    L(d,[(10,19),(6,30)],CHM,5); E(d,[4,29,8,33],ASHL)
    L(d,[(22,19),(26,27)],CHM,5)
    # staff with blue flame
    L(d,[(27,8),(27,45)],COP,2); L(d,[(26,8),(26,45)],COPB,1)
    P(d,[(27,0),(30,5),(28,9),(27,7),(25,9),(24,5)],BLUE,outline=BLUED)
    P(d,[(27,3),(29,6),(27,8),(25,6)],BONE,outline=None)
    # hem trim
    L(d,[(8,43),(24,43)],BLUED,1)
    return im

# ---------- MONSTERS ----------
def crawler(telegraph=False):
    im=img(32,32); d=ImageDraw.Draw(im); shadow(d,16,28,12)
    # legs
    for i,x in enumerate([7,13,20,25]):
        L(d,[(x,21),(x-3,28)],CH,2); L(d,[(x,21),(x+3,28)],HAIR,2)
    # tail
    P(d,[(3,18),(0,13),(6,15)],SCOR)
    # body segmented
    E(d,[3,10,27,24],SCOR)
    E(d,[5,9,24,20],C('#4A332A'))
    for x in [10,15,20]:
        d.arc([x-4,9,x+4,23],start=270,end=90,fill=CH,width=1)
    # glowing cracks
    col = EMBY if telegraph else VEIN
    L(d,[(8,14),(12,16),(11,19)],col,1); L(d,[(16,12),(18,15),(16,18)],col,1); L(d,[(21,14),(23,17)],col,1)
    speckle(d,32,32,[EMB,EMBY],14 if telegraph else 7,7,box=(6,11,24,21))
    # head + jaws right
    E(d,[21,12,31,23],C('#4A332A'))
    P(d,[(27,15),(32,17),(27,19)],BONE) # fang jaw
    P(d,[(27,19),(31,22),(26,22)],ASHL)
    px(d,26,15,EMBY); px(d,27,15,EMB)
    # back ember spines
    for x in [8,13,18]:
        P(d,[(x,10),(x+2,5),(x+4,10)],EMB if telegraph else RUST)
    return im

def dancer(telegraph=False):
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,46,8)
    smoke=C('#5A4A44',215); smoke2=C('#8A8D93',190); dark=C('#2A2E36',225)
    # wispy tail robe
    P(d,[(10,18),(22,18),(24,36),(19,31),(16,45),(13,32),(8,38)],smoke,outline=CH)
    P(d,[(12,18),(16,18),(15,38),(11,34)],smoke2,outline=None)
    # arms ribbon-like
    if telegraph:
        L(d,[(11,22),(3,14)],smoke,5); L(d,[(21,22),(29,14)],smoke,5)
        for x,y in [(4,12),(28,12),(6,8),(26,8)]: px(d,x,y,EMBY)
    else:
        L(d,[(11,22),(5,30)],smoke,5); L(d,[(21,22),(27,28)],smoke,5)
    # head smoke + bone mask
    E(d,[9,3,23,18],dark)
    E(d,[11,5,21,16],BONE)
    E(d,[13,9,15,12],CH,outline=None); E(d,[17,9,19,12],CH,outline=None)
    px(d,14,10,EMB); px(d,18,10,EMB)
    L(d,[(14,14),(18,14)],CH,1)
    L(d,[(16,5),(16,16)],ASHL,1) # mask crack
    # ember core chest
    E(d,[13,21,19,27],EMB if telegraph else RUST)
    E(d,[15,23,17,25],EMBY,outline=None)
    speckle(d,32,48,[smoke2,ASHL],16,11,box=(7,16,25,40))
    return im

def blower(telegraph=False):
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,46,11)
    # legs/feet
    R(d,[9,40,14,46],SCOR,CH); R(d,[18,40,23,46],SCOR,CH)
    # bulky body furnace
    E(d,[5,14,27,43],C('#4A332A'))
    E(d,[7,15,20,34],C('#5A4034'),outline=None) # lit side
    # belly ember core
    E(d,[11,26,21,38],RUST)
    E(d,[13,28,19,36],EMB if telegraph else VEIN,outline=None)
    E(d,[15,30,17,34],EMBY,outline=None)
    L(d,[(8,22),(12,25)],VEIN,1); L(d,[(24,22),(20,25)],VEIN,1)
    # arms
    L(d,[(7,22),(2,32)],SCOR,6); E(d,[0,31,6,37],ASHD)
    L(d,[(25,22),(30,32)],SCOR,6); E(d,[26,31,32,37],ASHD)
    for x in [1,3,5,27,29,31]: px(d,x,37,BONE) # claws
    # head, cheeks (glow on telegraph)
    E(d,[8,2,24,17],C('#5A4034'))
    cheek = EMBY if telegraph else EMB
    E(d,[8,10,14,16],cheek,outline=RUST); E(d,[18,10,24,16],cheek,outline=RUST)
    px(d,12,8,EMBY); px(d,20,8,EMBY); px(d,12,9,CH); px(d,20,9,CH)
    # mouth nozzle
    E(d,[14,12,18,16],CH,outline=EMB if telegraph else RUST)
    if telegraph:
        for x,y in [(16,18),(13,20),(19,20)]: px(d,x,y,EMBY)
    # horns / smoke tufts
    P(d,[(9,4),(6,0),(12,2)],ASHD); P(d,[(23,4),(26,0),(20,2)],ASHD)
    # shield ring hint (elemental) faint blue-grey arc
    d.arc([2,4,30,44],start=200,end=340,fill=C('#B9C4CC',120),width=1)
    return im

# ---------- TILES / PROPS ----------
def tile_base(base, speck, seed, cracks=2):
    im=img(32,32); d=ImageDraw.Draw(im); R(d,[0,0,31,31],base)
    speckle(d,32,32,speck,34,seed)
    rnd=random.Random(seed+99)
    for _ in range(cracks):
        x,y=rnd.randint(3,28),rnd.randint(3,28); pts=[(x,y)]
        for i in range(4):
            x=max(0,min(31,x+rnd.randint(-5,5))); y=max(0,min(31,y+rnd.randint(-2,5))); pts.append((x,y))
        L(d,pts,CH,1)
    return im

def ash_ground(variant='a'):
    seed={'a':1,'b':2,'c':3}[variant]
    im=tile_base(C('#6E6A63'),[ASHD,ASHL,BONE,CHM],seed,cracks=1)
    d=ImageDraw.Draw(im)
    if variant=='b':
        for x,y in [(6,8),(22,20),(14,26)]: E(d,[x,y,x+7,y+3],ASHL,outline=None)
    if variant=='c':
        for x,y in [(4,22),(20,6)]: P(d,[(x,y),(x+6,y+2),(x+3,y+5)],ASHD)
    return im

def cracked_circle():
    im=ash_ground('a'); d=ImageDraw.Draw(im)
    # stone ring segment (tileable-ish center motif)
    d.ellipse([3,3,28,28],outline=ASHD,width=3)
    d.ellipse([3,3,28,28],outline=BONE,width=1)
    d.ellipse([9,9,22,22],outline=CHM,width=2)
    # radial cracks + rune ticks blue
    for ang in range(0,360,45):
        x1=16+int(7*math.cos(math.radians(ang))); y1=16+int(7*math.sin(math.radians(ang)))
        x2=16+int(13*math.cos(math.radians(ang))); y2=16+int(13*math.sin(math.radians(ang)))
        L(d,[(x1,y1),(x2,y2)],CH,1)
        px(d,x2,y2,BLUE)
    E(d,[14,14,18,18],BLUED,outline=BLUE)
    return im

def ruined_stone():
    im=tile_base(ASHD,[CHM,ASHL,C('#5A5A60')],5,cracks=2); d=ImageDraw.Draw(im)
    # flagstone seams
    L(d,[(0,10),(31,10)],CH,1); L(d,[(0,21),(31,21)],CH,1)
    L(d,[(10,0),(10,10)],CH,1); L(d,[(22,10),(22,21)],CH,1); L(d,[(8,21),(8,31)],CH,1)
    L(d,[(1,9),(30,9)],ASHL,1)
    return im

def scorched(variant='a'):
    seed=21 if variant=='a' else 22
    im=tile_base(SCOR,[CH,C('#4A332A'),RUST,SMOKE],seed,cracks=2); d=ImageDraw.Draw(im)
    if variant=='b':
        speckle(d,32,32,[EMB,VEIN],10,seed+5)
    return im

def ember_rock_tile():
    im=scorched('a'); d=ImageDraw.Draw(im)
    # basalt rocks
    for (x,y,w,h) in [(2,18,13,11),(16,8,14,12),(10,22,12,9)]:
        P(d,[(x,y+h),(x+2,y+3),(x+w//2,y),(x+w-2,y+4),(x+w,y+h)],CHM)
        P(d,[(x+2,y+3),(x+w//2,y),(x+w//2,y+h),(x,y+h)],ASHD,outline=None)
        L(d,[(x+3,y+h-3),(x+w//2,y+h//2)],VEIN,1)
    speckle(d,32,32,[EMBY,EMB],8,31)
    return im

def lava_crack_decal():
    im=img(32,32); d=ImageDraw.Draw(im)
    # glowing crack branching
    main=[(1,26),(8,20),(13,21),(18,13),(24,12),(30,5)]
    L(d,main,RUST,4); L(d,main,VEIN,2); L(d,main,LAVA,1)
    L(d,[(13,21),(16,27),(21,29)],VEIN,2); L(d,[(18,13),(22,18)],VEIN,2)
    speckle(d,32,32,[EMBY,EMB],12,41)
    return im

def blue_flame():
    im=img(32,48); d=ImageDraw.Draw(im); shadow(d,16,45,11)
    # stone brazier
    P(d,[(6,34),(26,34),(22,42),(10,42)],ASHD)
    P(d,[(6,34),(16,34),(14,42),(10,42)],ASHL,outline=None)
    R(d,[5,32,27,35],CHM,CH); R(d,[12,42,20,45],CHM,CH)
    # logs
    L(d,[(10,32),(22,30)],HAIR,3); L(d,[(22,32),(10,30)],COP,3)
    # blue flame layers
    P(d,[(16,2),(23,16),(21,30),(16,33),(11,30),(9,16)],BLUED,outline=CH)
    P(d,[(16,7),(21,17),(19,29),(16,31),(13,29),(11,17)],BLUE,outline=None)
    P(d,[(16,14),(19,21),(17,29),(15,29),(13,21)],BONE,outline=None)
    for x,y in [(8,12),(24,10),(20,4),(11,20)]: px(d,x,y,BLUE)
    return im

def iron_node(rich=False):
    im=img(32,32); d=ImageDraw.Draw(im); shadow(d,16,29,12)
    rocks=[(3,26,12,12),(14,28,16,18),(22,27,9,10)]
    for x,base,w,h in rocks:
        P(d,[(x,base),(x+2,base-h+4),(x+w//2,base-h),(x+w-2,base-h+5),(x+w,base)],ASHD)
        P(d,[(x+2,base-h+4),(x+w//2,base-h),(x+w//2,base),(x,base)],ASHL,outline=None)
    # cold iron veins bright
    L(d,[(16,12),(19,18),(17,24)],IRON,2); L(d,[(10,18),(13,22)],IRON,2); L(d,[(23,19),(25,24)],IRON,1)
    for x,y in [(16,12),(19,18),(10,18),(25,20)]:
        px(d,x,y,BONE)
    if rich:
        speckle(d,32,32,[IRON,BONE,BLUE],16,51,box=(6,8,27,26))
        E(d,[20,8,25,13],IRON) # exposed nugget
    speckle(d,32,32,[CHM,ASHL],20,52,box=(4,14,28,28))
    return im

def ash_tree():
    im=img(32,64); d=ImageDraw.Draw(im); shadow(d,16,61,11)
    # roots
    L(d,[(15,58),(7,62)],HAIR,3); L(d,[(17,58),(25,62)],HAIR,3)
    # gnarled trunk
    P(d,[(12,62),(14,34),(15,20),(18,20),(19,34),(21,62)],C('#4A3A30'))
    P(d,[(12,62),(14,34),(15,20),(16,20),(16,62)],C('#6B5546'),outline=None)
    L(d,[(16,55),(15,38)],CH,1); L(d,[(18,48),(17,30)],CH,1)
    # branches
    for pts in [[(16,24),(6,12),(2,6)],[(17,20),(25,10),(30,5)],[(16,30),(5,24)],[(18,28),(27,22)],[(16,18),(14,6)]]:
        L(d,pts,C('#4A3A30'),3); L(d,pts,CH,1)
    # pale ash leaf clusters sparse
    rnd=random.Random(61)
    for cx,cy in [(5,8),(27,7),(14,5),(7,22),(26,20),(16,12)]:
        for _ in range(14):
            x=cx+rnd.randint(-4,4); y=cy+rnd.randint(-3,3)
            if 0<=x<32 and 0<=y<64: px(d,x,y,rnd.choice([ASHL,BONE,ASHD]))
    # ember scar
    L(d,[(16,44),(17,50)],VEIN,1)
    return im

def anvil():
    im=img(32,32); d=ImageDraw.Draw(im); shadow(d,16,29,11)
    R(d,[10,24,22,28],HAIR,CH) # stump
    P(d,[(4,14),(20,12),(29,15),(20,18),(20,24),(12,24),(12,18),(5,18)],ASHD)
    P(d,[(4,14),(20,12),(29,15),(12,16)],IRON,outline=None)
    px(d,8,13,BONE); px(d,20,12,BONE)
    return im

def chest():
    im=img(32,32); d=ImageDraw.Draw(im); shadow(d,16,29,11)
    R(d,[5,13,27,28],COP,CH); R(d,[5,13,27,18],COPB,CH)
    for x in [9,16,23]: L(d,[(x,13),(x,28)],HAIR,1)
    R(d,[14,17,18,22],COPB,CH); px(d,16,19,CH)
    L(d,[(6,14),(26,14)],BONE,1)
    return im

# ---------- ICONS 32x32 ----------
def icon_canvas():
    im=img(32,32); return im, ImageDraw.Draw(im)

def icon_ore():
    im,d=icon_canvas(); shadow(d,16,28,10)
    P(d,[(5,26),(8,12),(16,6),(25,12),(27,26)],ASHD)
    P(d,[(8,12),(16,6),(16,26),(5,26)],ASHL,outline=None)
    L(d,[(13,12),(17,17),(15,23)],IRON,2); L(d,[(20,13),(22,19)],IRON,1)
    px(d,13,11,BONE); px(d,22,12,BONE)
    return im
def icon_wood():
    im,d=icon_canvas(); shadow(d,16,28,11)
    for i,(x,y) in enumerate([(4,20),(7,13),(15,18)]):
        R(d,[x,y,x+18,y+7],COP,CH)
        E(d,[x+14,y,x+20,y+7],BONE) # cut end
        E(d,[x+16,y+2,x+18,y+5],COPB,outline=None)
        L(d,[(x+2,y+2),(x+13,y+2)],COPB,1)
    return im
def icon_sword():
    im,d=icon_canvas()
    # diagonal blade bottom-left to top-right
    P(d,[(10,22),(24,4),(28,3),(27,8),(14,25)],IRON)
    L(d,[(13,21),(25,6)],BONE,1)
    L(d,[(8,19),(15,26)],COPB,3) # guard
    L(d,[(10,24),(5,29)],HAIR,4) # grip
    E(d,[2,26,7,31],COPB) # pommel
    return im
def icon_hammer():
    im,d=icon_canvas()
    L(d,[(9,27),(20,12)],COP,5); L(d,[(9,27),(20,12)],COPB,2)
    P(d,[(13,5),(27,3),(29,10),(16,13)],IRON)
    P(d,[(13,5),(20,4),(19,11),(16,13)],BONE,outline=None)
    R(d,[24,3,29,10],ASHL,CH)
    return im
def icon_dinar():
    im,d=icon_canvas(); shadow(d,16,29,9)
    E(d,[6,4,26,27],COPB); E(d,[8,6,24,25],C('#E0A35C'),outline=COP)
    d.ellipse([11,9,21,22],outline=COP,width=1)
    # flame stamp
    P(d,[(16,11),(19,16),(17,20),(15,20),(13,16)],COP,outline=None)
    px(d,10,8,BONE); px(d,11,7,BONE)
    return im
def icon_potion():
    im,d=icon_canvas(); shadow(d,16,29,8)
    R(d,[13,3,19,7],COP,CH) # cork
    R(d,[12,7,20,11],ASHL,CH) # neck glass
    E(d,[7,10,25,29],C('#B9C4CC',120),outline=CH)
    # red liquid
    P(d,[(9,18),(23,18),(24,24),(20,28),(12,28),(8,24)],HP,outline=None)
    E(d,[11,15,14,20],BONE,outline=None) # highlight (alpha-ish pale)
    for x,y in [(14,22),(18,25),(20,20)]: px(d,x,y,EMBY)
    return im
def icon_shard():
    im,d=icon_canvas()
    P(d,[(16,2),(24,12),(20,29),(12,29),(8,12)],BLUE)
    P(d,[(16,2),(16,29),(12,29),(8,12)],BONE,outline=None)
    P(d,[(16,2),(24,12),(16,16)],BLUED,outline=None)
    L(d,[(16,2),(16,29)],BLUED,1)
    for x,y in [(6,6),(26,8),(24,24)]: px(d,x,y,BLUE)
    return im
def icon_lantern():
    im,d=icon_canvas(); shadow(d,16,29,8)
    d.arc([11,1,21,10],start=180,end=360,fill=COPB,width=2)
    R(d,[10,8,22,11],COP,CH); R(d,[10,25,22,28],COP,CH)
    R(d,[11,11,21,25],C('#F2B544',160),outline=CH)
    P(d,[(16,13),(19,19),(16,24),(13,19)],EMBY,outline=EMB)
    for x in [11,21]: L(d,[(x,11),(x,25)],COP,2)
    return im
def icon_pickaxe():
    im,d=icon_canvas()
    L(d,[(10,28),(19,11)],COP,4)
    d.arc([3,2,29,20],start=200,end=340,fill=IRON,width=4)
    d.arc([3,2,29,20],start=200,end=340,fill=BONE,width=1)
    return im
def icon_axe():
    im,d=icon_canvas()
    L(d,[(9,28),(20,8)],COP,4); L(d,[(9,28),(20,8)],COPB,1)
    P(d,[(18,4),(29,7),(27,17),(19,14)],IRON)
    P(d,[(24,6),(29,7),(27,17),(23,14)],BONE,outline=None)
    return im
def icon_heart():
    im,d=icon_canvas()
    P(d,[(16,27),(5,16),(6,7),(12,5),(16,10),(20,5),(26,7),(27,16)],HP)
    E(d,[8,8,13,13],C('#E86A5C'),outline=None); px(d,10,9,BONE)
    return im

def main():
    made=[]
    # Hero frames + sheet
    frames={}
    for direction in ['down','up','left','right']:
        frames[(direction,'idle')]=hero(direction,0)
        frames[(direction,'walk1')]=hero(direction,1)
        frames[(direction,'walk2')]=hero(direction,2)
        made.append(save(frames[(direction,'idle')],f'btv_char_hero_idle_{direction}_v01.png'))
        made.append(save(frames[(direction,'walk1')],f'btv_char_hero_walk_{direction}_1_v01.png'))
        made.append(save(frames[(direction,'walk2')],f'btv_char_hero_walk_{direction}_2_v01.png'))
    atk_down=hero('down',0,attack=True); atk_right=hero('right',0,attack=True)
    atk_left=atk_right.transpose(Image.FLIP_LEFT_RIGHT)
    made.append(save(atk_down,'btv_char_hero_attack_down_v01.png'))
    made.append(save(atk_right,'btv_char_hero_attack_right_v01.png'))
    made.append(save(atk_left,'btv_char_hero_attack_left_v01.png'))
    # sheet: rows down/up/left/right, cols idle,walk1,walk2,attack(up=idle raised? use idle)
    sheet=img(32*4,48*4)
    atks={'down':atk_down,'up':frames[('up','idle')],'left':atk_left,'right':atk_right}
    for r,direction in enumerate(['down','up','left','right']):
        for c,fr in enumerate([frames[(direction,'idle')],frames[(direction,'walk1')],frames[(direction,'walk2')],atks[direction]]):
            sheet.paste(fr,(c*32,r*48),fr)
    made.append(save(sheet,'btv_char_hero_sheet_v01.png'))
    made.append(save(rasif(),'btv_npc_rasif_idle_v01.png'))
    made.append(save(crawler(),'btv_mon_jamra_zahifa_idle_v01.png'))
    made.append(save(crawler(True),'btv_mon_jamra_zahifa_telegraph_v01.png'))
    made.append(save(dancer(),'btv_mon_raqis_aldukhan_idle_v01.png'))
    made.append(save(dancer(True),'btv_mon_raqis_aldukhan_telegraph_v01.png'))
    made.append(save(blower(),'btv_mon_nafikh_aljamr_idle_v01.png'))
    made.append(save(blower(True),'btv_mon_nafikh_aljamr_telegraph_v01.png'))
    made.append(save(ash_ground('a'),'btv_tile_ash_ground_a_v01.png'))
    made.append(save(ash_ground('b'),'btv_tile_ash_ground_b_v01.png'))
    made.append(save(ash_ground('c'),'btv_tile_ash_ground_c_v01.png'))
    made.append(save(cracked_circle(),'btv_tile_cracked_circle_v01.png'))
    made.append(save(ruined_stone(),'btv_tile_ruined_stone_v01.png'))
    made.append(save(scorched('a'),'btv_tile_scorched_ground_a_v01.png'))
    made.append(save(scorched('b'),'btv_tile_scorched_ground_b_v01.png'))
    made.append(save(ember_rock_tile(),'btv_tile_ember_rock_v01.png'))
    made.append(save(lava_crack_decal(),'btv_tile_lava_crack_decal_v01.png'))
    made.append(save(blue_flame(),'btv_prop_blue_flame_brazier_v01.png'))
    made.append(save(iron_node(),'btv_prop_iron_node_v01.png'))
    made.append(save(iron_node(True),'btv_prop_iron_node_rich_v01.png'))
    made.append(save(ash_tree(),'btv_prop_ash_tree_v01.png'))
    made.append(save(anvil(),'btv_prop_anvil_v01.png'))
    made.append(save(chest(),'btv_prop_bank_chest_v01.png'))
    for name,fn in [('ore',icon_ore),('wood',icon_wood),('sword',icon_sword),('hammer',icon_hammer),
                    ('dinar',icon_dinar),('potion',icon_potion),('shard',icon_shard),('lantern',icon_lantern),
                    ('pickaxe',icon_pickaxe),('axe',icon_axe),('heart',icon_heart)]:
        made.append(save(fn(),f'btv_icon_{name}_v01.png'))
    # Contact sheet preview 4x on charcoal + ash checker
    names=[n for n in made if 'sheet' not in n]
    cols=6; scale=3; cell=160
    rows=math.ceil(len(names)/cols)
    prev=Image.new('RGBA',(cols*cell,rows*cell),CHM)
    pd=ImageDraw.Draw(prev)
    for i,n in enumerate(names):
        im=Image.open(os.path.join(OUT,n))
        big=im.resize((im.width*scale,im.height*scale),Image.NEAREST)
        x=(i%cols)*cell+(cell-big.width)//2; y=(i//cols)*cell+(cell-big.height)//2
        if i%2: pd.rectangle([(i%cols)*cell,(i//cols)*cell,(i%cols+1)*cell-1,(i//cols+1)*cell-1],fill=C('#3A3F47'))
        prev.paste(big,(x,y),big)
    prev.save(os.path.join(OUT,'btv_preview_contact_sheet_v01.png'))
    print(f"{len(made)} assets + preview")
    for n in made+['btv_preview_contact_sheet_v01.png']:
        p=os.path.join(OUT,n); im=Image.open(p)
        print(f"{n} {im.width}x{im.height} {os.path.getsize(p)}B alpha={im.mode}")

if __name__=='__main__':
    main()

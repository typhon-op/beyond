#!/usr/bin/env python3
"""Beyond the Veil v2.5 Jinn-world art. Generates ONLY game/assets/sprites/btv_jinn_*.png
plus shots-jinn-v25/contact.png. Procedural/PIL originals + processed wave-2 sources:
vinish.dev ash/fog/lava tiles (CC BY 4.0), Kenney smoke/light masks (CC0),
Delapouite two-coins via game-icons.net (CC BY 3.0), chabull trees (CC-BY 3.0).
No CraftPix/Sova. Perpetual dusk: charcoal/black-sand, ember, copper/bronze,
black marble, basalt, cold blue-grey shadow. No text, no demons/angels."""
import io, math, os, random, zipfile
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game/assets/sprites")
W2 = os.path.join(ROOT, "assets-open-source-wave2")
SS = 2  # supersample
os.makedirs(OUT, exist_ok=True)
made = []

# palette
INK=(16,14,18); CHAR=(34,30,36); BASALT=(52,50,58); BASALT_L=(84,80,92)
MARBLE=(24,23,30); MARBLE_L=(58,56,70); COPPER=(150,82,48); COPPER_L=(214,140,84)
COPPER_D=(92,48,30); BRONZE=(128,92,52); BRONZE_L=(196,150,92); BRONZE_D=(74,52,30)
EMBER=(255,122,40); EMBER_L=(255,196,96); ASH=(148,142,140); ASH_D=(92,88,90)
SAND=(40,37,40); COLD=(96,112,132); MIST=(168,182,198); CLOTH=(62,38,52)
CLOTH_L=(104,62,78); TEAL=(52,96,92)

def rng(seed): return random.Random(seed)
def canvas(w,h): return Image.new("RGBA",(w*SS,h*SS),(0,0,0,0))
def finish(img,name,grain=5):
    img=img.resize((img.width//SS,img.height//SS),Image.LANCZOS)
    if grain:
        a=np.array(img).astype(np.int16)
        n=np.random.default_rng(sum(name.encode())*7919%99999).integers(-grain,grain+1,a.shape[:2])[...,None]
        m=a[...,3:4]>8
        a[...,:3]=np.clip(a[...,:3]+n*m,0,255)
        img=Image.fromarray(a.astype(np.uint8))
    p=os.path.join(OUT,name); img.save(p,optimize=True); made.append(name); return img
def save_raw(img,name):
    p=os.path.join(OUT,name); img.save(p,optimize=True); made.append(name); return img
def S(v): return int(round(v*SS))
def shadow(img,cx,cy,rx,ry,alpha=110):
    sh=Image.new("RGBA",img.size,(0,0,0,0)); d=ImageDraw.Draw(sh)
    d.ellipse([S(cx-rx),S(cy-ry),S(cx+rx),S(cy+ry)],fill=(5,4,8,alpha))
    img.alpha_composite(sh.filter(ImageFilter.GaussianBlur(S(6))))
def glow(img,cx,cy,r,color,alpha=120):
    g=Image.new("RGBA",img.size,(0,0,0,0)); d=ImageDraw.Draw(g)
    for i in range(24,0,-1):
        rr=r*i/24; d.ellipse([S(cx-rr),S(cy-rr*0.82),S(cx+rr),S(cy+rr*0.82)],
                              fill=color+(int(alpha*(1-i/25)**1.6),))
    img.alpha_composite(g.filter(ImageFilter.GaussianBlur(S(4))))
def speckle(img,box,colors,n,seed=1,rmin=0.6,rmax=2.2,alpha=(40,150)):
    R=rng(seed); lay=Image.new("RGBA",img.size,(0,0,0,0)); d=ImageDraw.Draw(lay); x0,y0,x1,y1=box
    for _ in range(n):
        x,y=R.uniform(x0,x1),R.uniform(y0,y1); r=R.uniform(rmin,rmax)
        c=R.choice(colors); d.ellipse([S(x-r),S(y-r*0.7),S(x+r),S(y+r*0.7)],fill=c+(R.randint(*alpha),))
    img.alpha_composite(lay)
def dabs(img,box,colors,n,seed=2,w=(4,16),alpha=(25,80)):
    R=rng(seed); lay=Image.new("RGBA",img.size,(0,0,0,0)); d=ImageDraw.Draw(lay); x0,y0,x1,y1=box
    for _ in range(n):
        x,y=R.uniform(x0,x1),R.uniform(y0,y1); ww=R.uniform(*w); hh=ww*R.uniform(0.25,0.5)
        c=R.choice(colors); d.ellipse([S(x-ww/2),S(y-hh/2),S(x+ww/2),S(y+hh/2)],fill=c+(R.randint(*alpha),))
    img.alpha_composite(lay)
def poly(d,pts,fill): d.polygon([(S(x),S(y)) for x,y in pts],fill=fill)
def line(d,pts,fill,width=2): d.line([(S(x),S(y)) for x,y in pts],fill=fill,width=max(1,int(S(width))),joint="curve")
def ell(d,box,fill=None,outline=None,width=1):
    d.ellipse([S(box[0]),S(box[1]),S(box[2]),S(box[3])],fill=fill,outline=outline,width=max(1,int(S(width))))
def rrect(d,box,rad,fill=None,outline=None,width=1):
    d.rounded_rectangle([S(box[0]),S(box[1]),S(box[2]),S(box[3])],radius=S(rad),fill=fill,outline=outline,width=max(1,int(S(width))))
def arc(d,box,a0,a1,fill,width=2): d.arc([S(box[0]),S(box[1]),S(box[2]),S(box[3])],a0,a1,fill=fill,width=max(1,int(S(width))))
def grad_disc(size,cx,cy,r,inner,outer,light=(-0.45,-0.55)):
    yy,xx=np.mgrid[0:size[1],0:size[0]].astype(np.float32)
    dx=(xx-cx*SS)/(r*SS); dy=(yy-cy*SS)/(r*SS); dist=np.sqrt(dx*dx+dy*dy)
    t=np.clip(dist,0,1)[...,None]
    base=np.array(inner)*(1-t)+np.array(outer)*t
    shade=np.clip(1+0.38*(-(dx*light[0]+dy*light[1]))-0.25*np.clip(dy,0,1),0.45,1.45)[...,None]
    rgb=np.clip(base*shade,0,255)
    alpha=np.clip((1-dist)*r*SS,0,1)*255
    return Image.fromarray(np.dstack([rgb,alpha]).astype(np.uint8))
def tint_alpha(src,color,alpha_scale=1.0):
    a=np.array(src.convert("RGBA"))[...,3].astype(np.float32)*alpha_scale
    out=np.zeros((*a.shape,4),np.uint8); out[...,:3]=color; out[...,3]=np.clip(a,0,255)
    return Image.fromarray(out)
def kenney(zipname,inner):
    with zipfile.ZipFile(os.path.join(W2,"source-kenney",zipname)) as z:
        return Image.open(io.BytesIO(z.read(inner))).convert("RGBA")
def paste_c(base,layer,cx,cy,w,h=None,rot=0):
    h=h or w; layer=layer.resize((S(w),S(h)),Image.LANCZOS)
    if rot: layer=layer.rotate(rot,resample=Image.BICUBIC,expand=True)
    base.alpha_composite(layer,(int(S(cx)-layer.width/2),int(S(cy)-layer.height/2)))
def flame(img,cx,cy,w,h,color,core,alpha=200,lean=0.0,seed=3):
    R=rng(seed); pts=[]
    for i in range(13):
        t=i/12; x=cx-w/2*math.sin(math.pi*min(1,t*1.15))*(1-t*0.55)+lean*t*t*w
        pts.append((x,cy-t*h))
    for i in range(12,-1,-1):
        t=i/12; x=cx+w/2*math.sin(math.pi*min(1,t*1.15))*(1-t*0.55)+lean*t*t*w
        pts.append((x,cy-t*h))
    lay=Image.new("RGBA",img.size,(0,0,0,0)); d=ImageDraw.Draw(lay)
    poly(d,pts,color+(alpha,))
    img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(S(2.2))))
    lay=Image.new("RGBA",img.size,(0,0,0,0)); d=ImageDraw.Draw(lay)
    poly(d,[(cx+(x-cx)*0.48,cy-(cy-y)*0.62) for x,y in pts],core+(min(255,alpha+40),))
    img.alpha_composite(lay.filter(ImageFilter.GaussianBlur(S(1.6))))
def stone_rect(img,box,base=BASALT,seed=4,courses=0):
    d=ImageDraw.Draw(img); x0,y0,x1,y1=box
    d.rectangle([S(x0),S(y0),S(x1),S(y1)],fill=base+(255,))
    dabs(img,box,[tuple(max(0,c-22) for c in base),tuple(min(255,c+26) for c in base),ASH_D],90,seed)
    R=rng(seed+9)
    if courses:
        ch=(y1-y0)/courses
        for i in range(1,courses):
            y=y0+i*ch; line(d,[(x0,y),(x1,y)],(18,16,22,170),1.6)
            off=(i%2)*(x1-x0)/6
            for j in range(4):
                x=x0+off+j*(x1-x0)/3
                if x0<x<x1: line(d,[(x,y-ch),(x,y)],(18,16,22,140),1.4)
    for _ in range(3):  # cracks
        x,y=R.uniform(x0+6,x1-6),R.uniform(y0+4,y0+(y1-y0)*0.4); pts=[(x,y)]
        for _ in range(4): x+=R.uniform(-6,6); y+=R.uniform(6,16); pts.append((x,y))
        line(d,pts,(14,12,18,190),1.1)
    line(d,[(x0,y0),(x1,y0)],tuple(min(255,c+44) for c in base)+(200,),2)
    line(d,[(x0,y1),(x1,y1)],(10,9,14,220),2.4)
def marble_veins(img,box,seed=5,n=7):
    R=rng(seed); d=ImageDraw.Draw(img); x0,y0,x1,y1=box
    for _ in range(n):
        x,y=R.uniform(x0,x1),y0; pts=[(x,y)]
        for _ in range(5): x+=R.uniform(-14,14); y+=(y1-y0)/5; pts.append((x,y))
        line(d,pts,(120,118,138,90),1.0); line(d,[(px+2,py) for px,py in pts],(70,68,86,80),0.7)

# ---------- currency ----------
def fals():
    img=canvas(128,128); shadow(img,64,108,42,9,120)
    d=ImageDraw.Draw(img)
    rrect(d,(22,18,106,102),12,COPPER_D+(255,))
    rrect(d,(25,20,103,99),10,COPPER+(255,))
    dabs(img,(27,22,101,97),[COPPER_L,(120,64,38)],46,11,alpha=(18,48))
    rrect(d,(31,26,97,93),8,None,(70,36,22,220),2.4)
    rrect(d,(34,29,94,90),7,None,COPPER_L+(150,),1.2)
    for cx,cy in [(44,40),(84,40),(44,80),(84,80)]:
        ell(d,(cx-4,cy-4,cx+4,cy+4),(84,42,26,255)); ell(d,(cx-2,cy-3,cx+2,cy+1),COPPER_L+(200,))
    for i in range(16):  # stamped ticks, no text
        a=i/16*2*math.pi; x,y=64+30*math.cos(a),60+27*math.sin(a)
        line(d,[(64+25*math.cos(a),60+22*math.sin(a)),(x,y)],(74,38,24,210),2)
    speckle(img,(26,22,102,98),[TEAL,ASH],44,12,alpha=(18,60))
    a=np.array(img); a[S(52):S(72),S(52):S(76)]=0  # square hole, truly transparent
    img=Image.fromarray(a); d=ImageDraw.Draw(img)
    rrect(d,(51,51,77,73),2,None,(46,24,16,255),3)
    line(d,[(52,72),(76,72)],COPPER_L+(190,),1.6); line(d,[(76,52),(76,72)],COPPER_L+(120,),1.4)
    finish(img,"btv_jinn_fals.png")
def seal_dirham():
    img=canvas(128,128); shadow(img,64,110,44,9,120)
    img.alpha_composite(grad_disc(img.size,64,62,46,BRONZE_L,BRONZE_D))
    d=ImageDraw.Draw(img)
    ell(d,(20,18,108,106),None,(52,36,20,255),3); ell(d,(25,23,103,101),None,BRONZE_L+(170,),1.6)
    ell(d,(33,31,95,93),None,(66,46,26,220),2.2)
    coins=Image.open(os.path.join(W2,"source-gameicons/items/dinar--delapouite-two-coins.png"))
    motif=tint_alpha(coins,(58,40,22),0.5); paste_c(img,motif,64,63,52)
    motif2=tint_alpha(coins,BRONZE_L,0.28); paste_c(img,motif2,63,61,52)
    for i in range(24):
        a=i/24*2*math.pi; x,y=64+40*math.cos(a),62+40*math.sin(a)
        ell(d,(x-1.6,y-1.6,x+1.6,y+1.6),(60,42,24,230))
    dabs(img,(24,22,104,102),[BRONZE_D,BRONZE_L],40,13,alpha=(16,44))
    speckle(img,(24,22,104,102),[ASH,BRONZE_L],36,14,alpha=(16,52))
    arc(d,(24,22,104,102),120,215,EMBER+(90,),3)  # burnt edge kiss
    finish(img,"btv_jinn_seal_dirham.png")
def ember_ring():
    img=canvas(128,128); shadow(img,64,110,42,9,120); glow(img,64,62,52,EMBER,70)
    img.alpha_composite(grad_disc(img.size,64,62,45,(58,54,62),(18,17,22)))
    a=np.array(img); yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
    hole=((xx-64*SS)**2+(yy-62*SS)**2)<(25*SS)**2; a[hole]=0; img=Image.fromarray(a)
    d=ImageDraw.Draw(img)
    ell(d,(19,17,109,107),None,(8,7,10,255),2.6); ell(d,(39,37,89,87),None,(8,7,10,255),2.6)
    arc(d,(22,20,106,104),150,255,(150,158,175,190),3.4)  # cold rim light
    for a0 in (18,58,205,300):  # copper band wraps
        arc(d,(21,19,107,105),a0,a0+22,(116,62,36,255),9)
        arc(d,(21,19,107,105),a0+2,a0+24,COPPER_L+(220,),3.4)
        arc(d,(27,25,101,99),a0+4,a0+22,EMBER+(200,),2.2)
    speckle(img,(22,20,106,104),[EMBER,EMBER_L],46,15,alpha=(90,230))
    glow(img,64,62,30,EMBER,60)
    finish(img,"btv_jinn_ember_ring.png")
def seal_coins():
    img=canvas(128,128); shadow(img,64,106,46,10,130)
    coins=Image.open(os.path.join(W2,"source-gameicons/items/dinar--delapouite-two-coins.png"))
    paste_c(img,tint_alpha(coins,(44,30,18),1.0),64,66,104)      # dark underlay = outline/shade
    paste_c(img,tint_alpha(coins,BRONZE,1.0),64,62,100)
    paste_c(img,tint_alpha(coins,BRONZE_L,0.45),62,58,96)
    d=ImageDraw.Draw(img)
    speckle(img,(18,20,110,104),[BRONZE_L,ASH],36,16,alpha=(25,70))
    arc(d,(26,30,96,100),140,250,(240,205,150,200),3); arc(d,(52,14,122,84),140,250,(240,205,150,170),3)
    finish(img,"btv_jinn_seal_coins.png")

# ---------- props / architecture ----------
def burner_bowl(img,cx,cy,s=1.0,lit=True):
    d=ImageDraw.Draw(img)
    for dx in (-16,0,16): line(d,[(cx+dx*s*0.5,cy+8*s),(cx+dx*s,cy+30*s)],BRONZE_D+(255,),4*s)
    ell(d,(cx-20*s,cy+28*s,cx+20*s,cy+36*s),BRONZE_D+(255,))
    poly(d,[(cx-30*s,cy-6*s),(cx+30*s,cy-6*s),(cx+18*s,cy+14*s),(cx-18*s,cy+14*s)],BRONZE+(255,))
    dabs(img,(cx-28*s,cy-4*s,cx+28*s,cy+12*s),[BRONZE_L,BRONZE_D,COPPER],26,21)
    ell(d,(cx-31*s,cy-12*s,cx+31*s,cy+1*s),(52,38,24,255))
    ell(d,(cx-27*s,cy-10*s,cx+27*s,cy-1*s),(26,20,18,255))
    if lit:
        glow(img,cx,cy-8*s,30*s,EMBER,110)
        R=rng(22)
        for _ in range(16):
            x=cx+R.uniform(-22,22)*s; y=cy-6*s+R.uniform(-3,2)*s; r=R.uniform(2,4.4)*s
            ell(d,(x-r,y-r*0.6,x+r,y+r*0.6),R.choice([EMBER,EMBER_L,(200,70,26)])+(255,))
        flame(img,cx,cy-8*s,15*s,26*s,EMBER,EMBER_L,150,0.12,23)
    arc(d,(cx-30*s,cy-12*s,cx+30*s,cy+12*s),15,165,BRONZE_L+(200,),2.4*s)
def incense_burner():
    img=canvas(128,160); shadow(img,64,146,40,9,120)
    d=ImageDraw.Draw(img)
    # perforated dome lid leaning beside bowl
    arc(d,(84,108,116,144),180,360,(116,62,36,255),11)
    for i in range(7):
        a=math.pi+i/6*math.pi; x,y=100+11*math.cos(a),126+11*math.sin(a)
        ell(d,(x-2,y-2,x+2,y+2),(30,18,12,255))
    ell(d,(96,103,104,111),COPPER_L+(255,))
    burner_bowl(img,58,104,1.05)
    finish(img,"btv_jinn_incense_burner.png")
def smoke_frames():
    puffs=[kenney("kenney_smoke-particles.zip",f"PNG/White puff/whitePuff{n:02d}.png") for n in (4,10,16,22)]
    for i,p in enumerate(puffs):
        img=canvas(128,192); t=i/3
        for k in range(4):
            yy=168-k*38-t*16; xx=64+math.sin(k*1.4+i)*10*(k*0.5+0.4); w=44+k*20+t*14
            col=(196,178,168) if k<2 else (168,172,186)
            paste_c(img,tint_alpha(p,col,0.34-k*0.05),xx,yy,w,rot=i*37+k*53)
        speckle(img,(30,10,98,180),[EMBER_L],8,30+i,alpha=(60,170))
        finish(img,f"btv_jinn_incense_smoke_{i+1}.png",grain=3)
def incense_stall():
    img=canvas(320,272); shadow(img,160,256,142,16,130)
    d=ImageDraw.Draw(img)
    stone_rect(img,(42,178,278,248),BASALT,31,courses=2)          # counter
    d.rectangle([S(34),S(168),S(286),S(184)],fill=MARBLE+(255,))  # black marble top
    marble_veins(img,(34,168,286,184),32,5)
    line(d,[(34,168),(286,168)],MARBLE_L+(220,),2)
    for x in (52,268):  # copper posts
        d.rectangle([S(x-5),S(58),S(x+5),S(248)],fill=COPPER_D+(255,))
        line(d,[(x-3,60),(x-3,246)],COPPER_L+(200,),2.4)
        for y in (84,150,214): ell(d,(x-8,y-5,x+8,y+5),BRONZE+(255,))
    # draped canopy, scalloped
    poly(d,[(28,66),(160,26),(292,66),(292,84)]+[(292-i*26.4,84+ (10 if i%2 else 0)) for i in range(11)]+[(28,84)],CLOTH+(255,))
    dabs(img,(36,34,284,88),[CLOTH_L,(40,24,36),(128,84,66)],110,33,w=(8,30))
    for i in range(9):
        x=52+i*27; line(d,[(160,32),(x,80)],(30,18,28,130),2)
    line(d,[(28,66),(160,26),(292,66)],COPPER_L+(210,),3)
    ell(d,(152,16,168,32),BRONZE+(255,)); flame(img,160,20,10,18,EMBER,EMBER_L,170,0.1,34)
    # hanging burners + lamp
    for x in (92,228):
        line(d,[(x,78),(x,108)],(20,16,14,255),1.8)
        burner_bowl(img,x,120,0.52)
    glow(img,160,116,44,EMBER,90)
    line(d,[(160,72),(160,96)],(20,16,14,255),1.8)
    poly(d,[(148,96),(172,96),(166,124),(154,124)],BRONZE_D+(255,))
    ell(d,(153,100,167,120),EMBER_L+(235,)); glow(img,160,110,30,EMBER_L,120)
    # resin bowls on counter
    for x,col in [(78,(214,150,70)),(122,TEAL),(198,(150,140,150)),(242,(170,84,52))]:
        poly(d,[(x-24,168),(x+24,168),(x+14,150),(x-14,150)],BRONZE_D+(255,))
        ell(d,(x-20,140,x+20,156),col+(255,))
        dabs(img,(x-18,141,x+18,154),[tuple(min(255,c+50) for c in col),tuple(max(0,c-40) for c in col)],22,35+x)
        ell(d,(x-24,164,x+24,172),BRONZE_L+(160,))
    burner_bowl(img,160,140,0.8)  # hero burner centre counter
    for x in (30,290):  # jars
        poly(d,[(x-13,248),(x+13,248),(x+9,214),(x-9,214)],(88,58,44,255))
        ell(d,(x-10,206,x+10,218),COPPER+(255,)); dabs(img,(x-12,216,x+12,246),[COPPER_L,COPPER_D],18,36+x)
    speckle(img,(40,190,280,246),[ASH,EMBER],60,37,alpha=(25,90))
    finish(img,"btv_jinn_incense_stall.png")
def covenant_tablet():
    img=canvas(160,224); shadow(img,80,210,58,10,125)
    d=ImageDraw.Draw(img)
    stone_rect(img,(34,196,126,212),BASALT,41,courses=1)
    poly(d,[(42,200),(42,64)]+[(80+38*math.cos(math.pi-i/10*math.pi),64-38*math.sin(i/10*math.pi)) for i in range(11)]+[(118,200)],MARBLE+(255,))
    dabs(img,(46,34,114,196),[MARBLE_L,(14,13,18)],90,42)
    marble_veins(img,(46,40,114,196),43,6)
    arc(d,(48,32,112,96),180,360,COPPER+(230,),3)
    line(d,[(48,64),(48,192)],COPPER+(200,),3); line(d,[(112,64),(112,192)],COPPER+(200,),3)
    ell(d,(62,44,98,80),None,BRONZE_L+(255,),3)                   # seal ring glyph
    ell(d,(71,53,89,71),None,EMBER+(230,),2.2)
    rrect(d,(76,57,84,65),1,EMBER_L+(255,))
    R=rng(44)
    for row in range(6):  # engraved abstract inscription rows (no text)
        y=96+row*16; x=56
        while x<100:
            w=R.choice([5,8,11]); kind=R.random()
            if kind<0.4: line(d,[(x,y),(x+w,y)],(150,146,160,190),2)
            elif kind<0.7: ell(d,(x,y-3,x+6,y+3),None,(150,146,160,190),1.6)
            else: line(d,[(x,y+3),(x+w/2,y-4),(x+w,y+3)],(150,146,160,190),1.6)
            x+=w+5
    speckle(img,(44,30,116,200),[ASH],50,45,alpha=(25,80))
    finish(img,"btv_jinn_covenant_tablet.png")
def seal_disc_sprite():
    img=canvas(128,128); shadow(img,64,110,40,8,110); glow(img,64,62,50,EMBER,60)
    img.alpha_composite(grad_disc(img.size,64,62,46,BRONZE_L,BRONZE_D))
    d=ImageDraw.Draw(img)
    ell(d,(18,16,110,108),None,(46,32,18,255),3.4); ell(d,(27,25,101,99),None,COPPER+(255,),3)
    ell(d,(38,36,90,88),None,(60,42,24,240),2.4)
    for i in range(8):
        a=i/8*2*math.pi
        line(d,[(64+33*math.cos(a),62+33*math.sin(a)),(64+41*math.cos(a),62+41*math.sin(a))],(52,36,20,255),4)
        x,y=64+29*math.cos(a+0.39),62+29*math.sin(a+0.39)
        ell(d,(x-2.6,y-2.6,x+2.6,y+2.6),EMBER+(255,))
    rrect(d,(54,52,74,72),3,(40,28,16,255)); rrect(d,(57,55,71,69),2,None,EMBER_L+(255,),2.4)
    dabs(img,(22,20,106,104),[BRONZE_D,COPPER_L],30,46,alpha=(16,42))
    finish(img,"btv_jinn_seal_disc.png")
def sealed_door():
    img=canvas(224,288); shadow(img,112,274,96,13,135)
    d=ImageDraw.Draw(img)
    stone_rect(img,(18,22,206,262),BASALT,51,courses=6)           # basalt frame
    d.rectangle([S(40),S(40),S(184),S(262)],fill=MARBLE+(255,))   # black marble doors
    marble_veins(img,(42,44,182,258),52,9)
    dabs(img,(42,44,182,258),[MARBLE_L,(12,11,16)],110,53)
    arc(d,(40,6,184,74),180,360,BASALT_L+(255,),10)               # arch
    arc(d,(46,14,178,74),180,360,COPPER+(230,),3.4)
    line(d,[(112,44),(112,262)],(6,5,8,255),4)
    glow(img,112,150,66,EMBER,55)
    line(d,[(112,48),(112,258)],EMBER+(120,),1.6)                 # ember seam
    for y in (76,150,224):  # copper bands + studs
        d.rectangle([S(42),S(y-7),S(182),S(y+7)],fill=COPPER_D+(255,))
        line(d,[(42,y-5),(182,y-5)],COPPER_L+(210,),2.2)
        for x in range(54,176,24): ell(d,(x-3,y-3,x+3,y+3),BRONZE_L+(255,))
    for x in (88,136):  # ring handles
        ell(d,(x-7,166,x+7,180),BRONZE+(255,))
        arc(d,(x-13,176,x+13,208),0,360,COPPER+(255,),4.4)
        arc(d,(x-13,176,x+13,208),110,240,COPPER_L+(220,),2)
    disc=canvas(128,128); disc.alpha_composite(grad_disc(disc.size,64,62,46,BRONZE_L,BRONZE_D))
    dd=ImageDraw.Draw(disc)
    ell(dd,(18,16,110,108),None,(46,32,18,255),3.4); ell(dd,(27,25,101,99),None,COPPER+(255,),3)
    for i in range(8):
        a=i/8*2*math.pi; line(dd,[(64+33*math.cos(a),62+33*math.sin(a)),(64+41*math.cos(a),62+41*math.sin(a))],(52,36,20,255),4)
        x,y=64+29*math.cos(a+0.39),62+29*math.sin(a+0.39); ell(dd,(x-2.6,y-2.6,x+2.6,y+2.6),EMBER+(255,))
    rrect(dd,(54,52,74,72),3,(40,28,16,255)); rrect(dd,(57,55,71,69),2,None,EMBER_L+(255,),2.4)
    paste_c(img,disc.resize((S(64),S(64))),112,118,64)
    stone_rect(img,(26,258,198,276),BASALT,54,courses=1)          # threshold
    speckle(img,(30,250,194,274),[ASH,EMBER],70,55,alpha=(30,110))
    finish(img,"btv_jinn_sealed_door.png")
def column():
    img=canvas(128,288); shadow(img,64,274,48,10,125)
    d=ImageDraw.Draw(img)
    stone_rect(img,(26,246,102,272),MARBLE,61,courses=1)          # black marble base
    marble_veins(img,(28,248,100,270),62,4)
    d.rectangle([S(30),S(232),S(98),S(248)],fill=COPPER_D+(255,))
    stone_rect(img,(40,64,88,234),BASALT,63)                       # fluted shaft
    for x in (48,57,64,71,80):
        line(d,[(x,68),(x,230)],(26,24,32,200),3)
        line(d,[(x+2.4,68),(x+2.4,230)],BASALT_L+(170,),1.4)
    for y in (104,168):  # copper collars
        d.rectangle([S(37),S(y-6),S(91),S(y+6)],fill=COPPER+(255,))
        line(d,[(37,y-4),(91,y-4)],COPPER_L+(230,),2.2)
        for x in range(44,88,11): ell(d,(x-2,y-2,x+2,y+2),BRONZE_L+(255,))
    poly(d,[(34,64),(94,64),(86,40),(42,40)],BRONZE+(255,))       # capital
    dabs(img,(38,42,90,62),[BRONZE_L,BRONZE_D],30,64)
    stone_rect(img,(28,22,100,42),MARBLE,65)
    speckle(img,(30,20,98,44),[ASH],36,66,alpha=(40,120))
    finish(img,"btv_jinn_basalt_column.png")
def basalt_wall():
    img=canvas(256,160); shadow(img,128,148,124,11,120)
    d=ImageDraw.Draw(img)
    stone_rect(img,(4,34,252,142),BASALT,71,courses=4)
    for i in range(6):  # coping stones
        x=6+i*41; stone_rect(img,(x,16,x+38,38),BASALT_L,72+i)
    for x in (52,128,204):  # copper cramps
        d.rectangle([S(x-3),S(60),S(x+3),S(96)],fill=COPPER+(255,))
        ell(d,(x-5,56,x+5,66),BRONZE_L+(255,)); ell(d,(x-5,92,x+5,102),BRONZE_L+(255,))
    dabs(img,(6,120,250,144),[ASH_D,ASH,SAND],80,73,w=(10,34))    # ash drift
    speckle(img,(6,20,250,142),[ASH,EMBER],80,74,alpha=(20,90))
    finish(img,"btv_jinn_basalt_wall.png")
def dome_facade():
    img=canvas(384,288); shadow(img,192,272,178,15,135)
    d=ImageDraw.Draw(img)
    stone_rect(img,(36,128,348,262),BASALT,81,courses=4)
    for x in (36,316): stone_rect(img,(x,112,x+32,262),BASALT,82+x,courses=5)  # buttresses
    # black marble dome
    pts=[(192+118*math.cos(math.pi-i/24*math.pi),132-104*math.sin(i/24*math.pi)) for i in range(25)]
    poly(d,pts+[(310,132),(74,132)],MARBLE+(255,))
    dabs(img,(90,40,294,128),[MARBLE_L,(12,11,16),COLD],120,83,w=(10,36))
    for i in range(1,8):  # dome ribs
        a=math.pi-i/8*math.pi; x=192+118*math.cos(a); y=132-104*math.sin(a)
        line(d,[(192,30),(x,y)],COPPER+(150,),2.2)
    arc(d,(74,28,310,236),180,360,COPPER_L+(200,),3)
    d.rectangle([S(64),S(126),S(320),S(140)],fill=COPPER_D+(255,))
    line(d,[(64,128),(320,128)],COPPER_L+(230,),2.4)
    ell(d,(184,12,200,28),BRONZE+(255,)); glow(img,192,20,26,EMBER,130)
    flame(img,192,18,13,24,EMBER,EMBER_L,190,0.08,84)             # ember finial orb-flame
    # arched sealed door centre
    poly(d,[(164,262),(164,196)]+[(192+28*math.cos(math.pi-i/10*math.pi),196-28*math.sin(i/10*math.pi)) for i in range(11)]+[(220,262)],MARBLE+(255,))
    marble_veins(img,(166,176,218,258),85,4)
    arc(d,(164,168,220,224),180,360,COPPER+(255,),4)
    line(d,[(192,172),(192,262)],EMBER+(110,),1.6)
    ell(d,(178,196,206,224),None,BRONZE_L+(255,),3.4); rrect(d,(188,206,196,214),1,EMBER_L+(255,))
    for x in (104,280):  # glowing arched windows
        poly(d,[(x-17,224),(x-17,182)]+[(x+17*math.cos(math.pi-i/8*math.pi),182-17*math.sin(i/8*math.pi)) for i in range(9)]+[(x+17,224)],(58,34,22,255))
        ell(d,(x-12,176,x+12,218),EMBER+(215,)); glow(img,x,198,40,EMBER,95)
        line(d,[(x,166),(x,224)],COPPER_D+(255,),3); line(d,[(x-16,196),(x+16,196)],COPPER_D+(255,),3)
        arc(d,(x-17,165,x+17,199),180,360,COPPER+(255,),3.4)
    stone_rect(img,(150,258,234,274),BASALT_L,86,courses=1)
    speckle(img,(40,240,344,266),[ASH,EMBER],90,87,alpha=(25,100))
    finish(img,"btv_jinn_dome_house.png")
def marble_shrine():
    img=canvas(256,288); shadow(img,128,272,112,14,135)
    d=ImageDraw.Draw(img)
    stone_rect(img,(28,248,228,270),BASALT,91,courses=1)
    stone_rect(img,(44,228,212,250),MARBLE,92,courses=1); marble_veins(img,(46,230,210,248),93,5)
    d.rectangle([S(58),S(96),S(198),S(230)],fill=(18,16,24,255))  # inner dark
    glow(img,128,196,74,EMBER,120)
    for x in (66,182):  # mini columns
        stone_rect(img,(x-11,108,x+11,230),BASALT,94+x)
        for dx in (-5,0,5): line(d,[(x+dx,112),(x+dx,226)],(26,24,32,190),2.2)
        d.rectangle([S(x-14),S(96),S(x+14),S(110)],fill=COPPER+(255,))
        d.rectangle([S(x-14),S(222),S(x+14),S(234)],fill=COPPER_D+(255,))
    poly(d,[(40,98),(128,52),(216,98)],MARBLE+(255,))             # pediment
    dabs(img,(60,62,196,94),[MARBLE_L,(12,11,16)],60,95)
    line(d,[(40,98),(128,52),(216,98)],COPPER_L+(230,),3.4)
    ell(d,(114,66,142,94),None,BRONZE_L+(255,),3); rrect(d,(124,76,132,84),1,EMBER_L+(255,))
    d.rectangle([S(44),S(96),S(212),S(108)],fill=COPPER_D+(255,))
    burner_bowl(img,128,196,1.25)                                  # eternal incense flame
    for x in (86,170):
        poly(d,[(x-17,232),(x+17,232),(x+10,218),(x-10,218)],BRONZE_D+(255,))
        ell(d,(x-13,211,x+13,222),(196,140,72,255))
    speckle(img,(40,240,216,268),[ASH,EMBER],70,96,alpha=(30,110))
    finish(img,"btv_jinn_black_marble_shrine.png")

# ---------- ground / overlays / canopy (wave-2 processed) ----------
def grade(img,desat=0.55,dark=0.72,tint=(0.92,0.9,1.04)):
    img=ImageEnhance.Color(img.convert("RGB")).enhance(1-desat)
    img=ImageEnhance.Brightness(img).enhance(dark)
    a=np.array(img).astype(np.float32)*np.array(tint); a=a*0.72+34
    return Image.fromarray(np.clip(a,0,255).astype(np.uint8)).convert("RGBA")
def seamless(img):
    a=np.array(img).astype(np.float32); h,w=a.shape[:2]
    for axis in (0,1):
        n=a.shape[axis]; idx=np.arange(n)
        wgt=np.clip(1-np.minimum(idx,n-idx)/28,0,1)
        rolled=np.roll(a,n//2,axis=axis)
        shape=[1,1,1]; shape[axis]=n
        a=a*(1-wgt.reshape(shape)*0.5)+rolled*(wgt.reshape(shape)*0.5)
    return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
def ground_tiles():
    sheet=Image.open(os.path.join(W2,"hub-ash/vinish-lava-tiles-topdown.png")).convert("RGBA")
    def tile(idx): return sheet.crop(((idx%16)*128,(idx//16)*128,(idx%16)*128+128,(idx//16)*128+128)).resize((256,256),Image.LANCZOS)
    specs=[("btv_jinn_ground_ash_a.png",4,0.55,0.95),("btv_jinn_ground_ash_b.png",5,0.58,0.9),
           ("btv_jinn_ground_basalt_d.png",8,0.65,0.85)]
    for name,idx,ds,dk in specs:
        img=grade(tile(idx),ds,dk)
        a=np.array(img).astype(np.float32); a[...,:3]=a[...,:3]*0.34+30
        img=seamless(Image.fromarray(np.clip(a,0,255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6)))
        big=img.resize((512,512),Image.LANCZOS)
        speckle(big,(0,0,256,256),[ASH,EMBER],150,101,alpha=(20,80))
        dabs(big,(0,0,256,256),[(86,82,88),(52,50,58)],36,102,w=(14,44),alpha=(14,36))
        a=np.array(big); a[...,3]=255; finish(Image.fromarray(a),name,grain=6)
    # c: black sand — procedural wind streaks over darkened basalt base
    base=grade(tile(0),0.85,0.62)
    img=canvas(256,256); img.alpha_composite(base.resize((512,512),Image.LANCZOS))
    d=ImageDraw.Draw(img); R=rng(103)
    for i in range(46):
        y=R.uniform(-10,266); amp=R.uniform(4,14); pts=[(x,y+amp*math.sin(x/46+i)) for x in range(-8,266,16)]
        line(d,pts,R.choice([(74,68,72,24),(24,22,28,30),(104,96,94,18)]),R.uniform(4,9))
    speckle(img,(0,0,256,256),[ASH,(120,112,108),EMBER],700,104,rmin=0.4,rmax=1.4,alpha=(30,130))
    for i in range(7):  # footprints
        x,y=40+i*30,196+((i%2)*14-7); ell(d,(x-4,y-6,x+4,y+6),(20,18,22,80))
    out=seamless(img.filter(ImageFilter.GaussianBlur(S(2.4))).resize((256,256),Image.LANCZOS))
    a=np.array(out); a[...,3]=255; save_raw(Image.fromarray(a),"btv_jinn_ground_blacksand_c.png")
def overlays():
    ash=Image.open(os.path.join(W2,"sky-weather/vinish-ash_fall_loop_sheet_1024.png")).convert("RGBA")
    frame=ash.crop((2*128,1*128,3*128,2*128)).resize((256,256),Image.LANCZOS)
    a=np.array(frame).astype(np.float32); a[...,3]*=0.9
    save_raw(Image.fromarray(np.clip(a,0,255).astype(np.uint8)),"btv_jinn_ashfall_overlay.png")
    fog=Image.open(os.path.join(W2,"sky-weather/vinish-fog_overlay_loop_sheet_1024.png")).convert("RGBA")
    frame=fog.crop((3*128,2*128,4*128,3*128)).resize((256,256),Image.LANCZOS)
    save_raw(tint_alpha(frame,(150,164,184),0.5),"btv_jinn_fog_overlay.png")
def canopies():
    for name,src,seed in [("btv_jinn_ash_canopy_a.png","tree_38.png",111),
                          ("btv_jinn_ash_canopy_b.png","tree_44.png",112)]:
        t=Image.open(os.path.join(W2,"forest/chabull-trees-and-bushes/extracted",src)).convert("RGBA")
        rgb=ImageEnhance.Color(t.convert("RGB")).enhance(0.32)
        rgb=ImageEnhance.Brightness(rgb).enhance(0.52)
        a=np.array(rgb).astype(np.float32)*np.array([0.86,0.94,1.08])
        t=Image.fromarray(np.dstack([np.clip(a,0,255),np.array(t)[...,3]]).astype(np.uint8))
        img=canvas(192,192); shadow(img,96,168,72,13,115)
        paste_c(img,t,96,92,168,168)
        speckle(img,(30,26,162,158),[ASH,EMBER_L],90,seed,alpha=(35,130))
        finish(img,name,grain=4)

# ---------- fauna ----------
def erode(img,seed,amt=0.35):
    a=np.array(img).astype(np.float32); R=np.random.default_rng(seed)
    n=R.random(a.shape[:2]); n=np.array(Image.fromarray((n*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3)))/255
    a[...,3]*=np.clip(1-amt*np.clip(n-0.45,0,1)*2,0,1)
    return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
def ash_bird():
    wing=[(-52,-38),(-58,-6),(-30,16),(8,10)]  # up, mid, down, glide offsets per frame
    for f in range(4):
        img=canvas(160,128); d=ImageDraw.Draw(img); R=rng(120+f)
        wy=[-34,-8,22,-2][f]; tipx=[62,70,58,74][f]
        # far wing
        poly(d,[(78,66),(78-tipx*0.7,66+wy*0.8),(52,78)],(70,66,74,210))
        # tail feathers
        for i in range(5):
            a=2.75+i*0.16; line(d,[(52,76),(52+34*math.cos(a),76+26*math.sin(a)+f*2)],(88,84,90,235),4.5)
        # near wing (big, feathered)
        pts=[(84,62),(84-tipx,58+wy),(58,86),(96,84)]
        poly(d,pts,(82,78,88,255))
        for i in range(7):
            t=i/6; x0=88-8*t; y0=64+16*t
            line(d,[(x0,y0),(84-tipx+tipx*t*0.9,58+wy+(30-wy)*t)],(66,62,70,220),2.4)
            line(d,[(x0,y0-2),(84-tipx+tipx*t*0.9,56+wy+(30-wy)*t)],(158,152,150,170),1.2)
        dabs(img,(30,30,120,95),[(140,134,132)],12,121+f,alpha=(12,32))
        # body + head
        ell(d,(48,54,112,92),(122,116,116,255))
        dabs(img,(52,56,108,90),[(158,150,146)],14,125+f,alpha=(14,36))
        for i in range(6): arc(d,(56+i*7,60,86+i*7,92),20,140,(80,76,84,180),1.6)
        poly(d,pts,(88,84,92,235))
        for i in range(6):
            t=i/5; line(d,[(88-8*t,66+14*t),(84-tipx+tipx*t*0.9,60+wy+(28-wy)*t)],(58,54,62,210),2.2)
        ell(d,(98,44,128,74),(134,128,126,255))
        poly(d,[(124,56),(146,62),(124,68)],(52,44,40,255))  # beak
        ell(d,(112,52,120,60),(20,16,14,255)); ell(d,(114,54,118,58),EMBER_L+(255,))
        for i in range(3): line(d,[(106+i*4,46),(102+i*5,36-i*2)],(150,144,142,220),2.2)  # crest
        img=erode(img,130+f,0.18)
        speckle(img,(30,26,140,100),[ASH,EMBER],26,135+f,alpha=(50,170))
        finish(img,f"btv_jinn_ash_bird_{f+1}.png",grain=4)
def copper_beetle():
    for f in range(4):
        img=canvas(128,128); shadow(img,64,104,40,9,115); d=ImageDraw.Draw(img)
        ph=[-7,7,-7,7][f]
        for side in (-1,1):
            for i in range(3):
                y=52+i*18; sway=ph if (i+ (side>0))%2==0 else -ph
                knee=(64+side*40,y-4+sway*0.4); foot=(64+side*54,y+12+sway)
                line(d,[(64+side*22,y),knee,foot],(46,28,20,255),4.4)
                line(d,[(64+side*22,y-1),knee],COPPER_L+(180,),1.6)
        img.alpha_composite(grad_disc(img.size,64,66,34,COPPER_L,COPPER_D))
        a=np.array(img)  # squash shell to oval
        shell=Image.fromarray(a).resize((256,232),Image.LANCZOS)
        img2=canvas(128,128); img2.alpha_composite(shell,(0,S(6))); img=img2; d=ImageDraw.Draw(img)
        ell(d,(32,34,96,102),None,(52,28,18,255),3)
        line(d,[(64,36),(64,100)],(58,30,18,255),3.4)  # wing split
        for i in range(4):
            y=48+i*14; arc(d,(38,y-8,90,y+16),15,165,(96,50,30,190),2)
            arc(d,(38,y-10,90,y+14),15,165,COPPER_L+(150,),1.2)
        ell(d,(50,22,78,46),(74,42,28,255))  # head
        for side in (-1,1):
            line(d,[(64+side*8,26),(64+side*22,10),(64+side*30,14)],(46,28,20,255),2.6)
            ell(d,(64+side*30-3,11,64+side*30+3,17),EMBER+(255,))
            ell(d,(64+side*10-3.4,30,64+side*10+3.4,37),(16,12,10,255))
            ell(d,(64+side*10-1.4,31.4,64+side*10+1.4,34.4),EMBER_L+(255,))
        ell(d,(57,58,71,74),EMBER+(235,)); glow(img,64,66,22,EMBER,90)  # ember gem
        speckle(img,(36,38,92,98),[TEAL,ASH],34,140+f,alpha=(30,100))
        finish(img,f"btv_jinn_copper_beetle_{f+1}.png",grain=4)
def mist_wolf():
    legs=[[(58,104,40,140),(74,106,92,138),(150,104,132,140),(166,106,184,136)],
          [(58,104,74,140),(74,106,56,136),(150,104,168,140),(166,106,148,136)],
          [(58,104,44,136),(74,106,88,142),(150,104,136,136),(166,106,180,142)],
          [(58,104,70,142),(74,106,50,140),(150,104,164,136),(166,106,144,142)]]
    for f in range(4):
        img=canvas(224,160); d=ImageDraw.Draw(img); bob=[0,-4,0,-3][f]
        glow(img,112,140,86,MIST,42)
        for (x0,y0,x1,y1) in legs[f][::2]:  # far legs darker
            line(d,[(x0,y0+bob),((x0+x1)/2+6,(y0+y1)/2+bob),(x1,y1)],(110,126,146,205),13)
        # tail plume
        for i in range(6):
            line(d,[(178,66+bob),(206-i*3,52+i*7+bob+ (4 if f%2 else -3))],(150,166,186,190),7-i*0.7)
        # body: layered mist masses
        for (cx,cy,rx,ry,col,al) in [(112,74,66,30,(156,172,192),235),(96,66,44,24,(180,194,210),220),
                                      (140,70,40,24,(146,162,184),225),(66,72,30,22,(170,184,200),230)]:
            ell(d,(cx-rx,cy-ry+bob,cx+rx,cy+ry+bob),col+(al,))
        dabs(img,(44,44,184,104),[(196,208,222),(150,166,186),(226,234,244)],64,150+f,w=(14,44),alpha=(22,60))
        dabs(img,(52,42,180,72),[(104,122,146),(84,102,128)],34,155+f,w=(16,42),alpha=(30,72))
        for i in range(6):  # swept back fur strokes
            x=74+i*17; line(d,[(x,54+bob),(x-16,46+bob)],(190,204,220,170),4)
        for (x0,y0,x1,y1) in legs[f][1::2]:
            line(d,[(x0,y0+bob),((x0+x1)/2+7,(y0+y1)/2+bob),(x1,y1)],(158,174,194,240),14)
            ell(d,(x1-7,y1-4,x1+8,y1+4),(178,192,208,235))
        # head
        poly(d,[(38,58+bob),(14,76+bob),(20,90+bob),(52,92+bob),(62,70+bob)],(160,176,194,245))
        poly(d,[(42,60+bob),(32,28+bob),(58,46+bob)],(128,146,168,250))   # ears
        poly(d,[(58,56+bob),(56,26+bob),(74,48+bob)],(112,130,152,250))
        poly(d,[(16,76+bob),(4,84+bob),(18,90+bob)],(90,104,124,255))     # nose
        ell(d,(34,64+bob,42,72+bob),(18,24,34,255)); ell(d,(36,66+bob,40,70+bob),(150,220,255,255))
        glow(img,38,68+bob,12,(140,210,255),110)
        for i in range(5): line(d,[(52,84+bob),(66+i*4,104+bob)],(170,184,200,200),4)  # chest ruff
        img=img.filter(ImageFilter.GaussianBlur(S(0.7)))
        img=erode(img,160+f,0.3)
        speckle(img,(20,30,210,140),[MIST,(230,240,250)],40,165+f,alpha=(40,150))
        finish(img,f"btv_jinn_mist_wolf_{f+1}.png",grain=3)

# ---------- auras / light pools / scene smoke ----------
def auras():
    mask=kenney("kenney_light-masks.zip","Transparent/circle_a_noise.png")
    classes={"ember":((255,110,34),(255,204,110)),"blue":((62,140,255),(170,224,255)),
             "green":((52,216,150),(186,255,220)),"violet":((150,92,255),(224,196,255))}
    for name,(col,core) in classes.items():
        for dens,n,hgt,al in [("sparse",12,66,135),("dense",24,92,195)]:
            img=canvas(256,256); R=rng(sum((name+dens).encode())*104729%9999)
            paste_c(img,tint_alpha(mask,col,0.28 if dens=="sparse" else 0.45),128,150,240,190)
            glow(img,128,152,92,col,42 if dens=="sparse" else 68)
            for i in range(n):
                a=i/n*2*math.pi+R.uniform(-0.14,0.14)
                cx=128+86*math.cos(a); cy=152+50*math.sin(a)
                back=math.sin(a)<-0.15; front=math.sin(a)>0.45
                hh=hgt*R.uniform(0.45,1.45)*(1.2 if back else 0.55 if front else 0.9)
                flame(img,cx,cy,R.uniform(17,34),hh,col,core,
                      (al if back else al-45),math.cos(a)*0.55+R.uniform(-0.2,0.2),200+i*7+len(name))
            for _ in range(26 if dens=="dense" else 12):
                a=R.uniform(0,2*math.pi); rr=R.uniform(58,106)
                x,y=128+rr*math.cos(a),152+rr*0.58*math.sin(a)-R.uniform(0,52)
                speckle(img,(x-2,y-2,x+2,y+2),[core,col],3,210,alpha=(120,240))
            finish(img,f"btv_jinn_aura_{name}_{dens}.png",grain=3)
def light_pools():
    specs=[("market","Transparent/circle_b_noise.png",(255,176,84),320,220,0.85),
           ("forge","Transparent/circle_a_streaks_noise.png",(255,116,36),300,210,1.0),
           ("home","Transparent/circle_c_noise.png",(255,150,110),250,180,0.7)]
    for name,inner,col,w,h,al in specs:
        mask=kenney("kenney_light-masks.zip",inner)
        img=canvas(320,224)
        paste_c(img,tint_alpha(mask,col,al),160,112,w,h)
        glow(img,160,112,86,col,int(90*al))
        if name=="forge": glow(img,160,112,42,EMBER_L,130)
        speckle(img,(50,40,270,190),[EMBER_L,col],36,220,alpha=(50,170))
        a=np.array(img).astype(np.float32); yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
        dist=np.sqrt(((xx-160*SS)/(158*SS))**2+((yy-112*SS)/(110*SS))**2)
        a[...,3]*=np.clip((1-dist)/0.48,0,1)**1.4
        finish(Image.fromarray(np.clip(a,0,255).astype(np.uint8)),f"btv_jinn_lightpool_{name}.png",grain=3)
def scene_smoke():
    specs=[("market",(198,178,164),0.36),("forge",(96,92,100),0.44),("home",(214,198,192),0.3)]
    puffs=[kenney("kenney_smoke-particles.zip",f"PNG/White puff/whitePuff{n:02d}.png") for n in (6,14,20)]
    for si,(name,col,al) in enumerate(specs):
        img=canvas(160,224)
        for k in range(6):
            yy=206-k*34; xx=80+math.sin(k*1.25+si*2)*17*(0.4+k*0.22); w=52+k*17
            paste_c(img,tint_alpha(puffs[k%3],col,al-k*0.035),xx,yy,w,rot=si*61+k*47)
        if name=="forge": speckle(img,(44,60,116,214),[EMBER,EMBER_L],30,230,alpha=(90,230))
        finish(img,f"btv_jinn_smoke_{name}.png",grain=3)

def contact_sheet():
    files=sorted(made); cell=176; cols=6; rows=math.ceil(len(files)/cols)
    sheet=Image.new("RGB",(cols*cell,rows*(cell+18)),(26,23,30))
    d=ImageDraw.Draw(sheet)
    for i,f in enumerate(files):
        im=Image.open(os.path.join(OUT,f)).convert("RGBA")
        im.thumbnail((cell-14,cell-14),Image.LANCZOS)
        x,y=(i%cols)*cell,(i//cols)*(cell+18)
        # checker hint for transparency
        for cx in range(x,x+cell,22):
            for cy in range(y,y+cell,22):
                if ((cx-x)//22+(cy-y)//22)%2: d.rectangle([cx,cy,cx+21,cy+21],fill=(38,34,44))
        sheet.paste(im,(x+(cell-im.width)//2,y+(cell-im.height)//2),im)
        d.text((x+5,y+cell+3),f.replace("btv_jinn_","").replace(".png",""),fill=(216,204,188))
    os.makedirs(os.path.join(ROOT,"shots-jinn-v25"),exist_ok=True)
    sheet.save(os.path.join(ROOT,"shots-jinn-v25/contact.png"),optimize=True)
    print("contact",sheet.size)

if __name__=="__main__":
    fals(); seal_dirham(); ember_ring(); seal_coins()
    incense_stall(); incense_burner(); smoke_frames(); covenant_tablet()
    seal_disc_sprite(); sealed_door(); column(); dome_facade(); basalt_wall(); marble_shrine()
    ground_tiles(); overlays(); canopies()
    ash_bird(); copper_beetle(); mist_wolf()
    auras(); light_pools(); scene_smoke()
    contact_sheet()
    total=0
    for f in sorted(made):
        sz=os.path.getsize(os.path.join(OUT,f)); total+=sz
        print(f"{f} {Image.open(os.path.join(OUT,f)).size} {sz}")
    print(f"TOTAL {len(made)} files {total} bytes ({total/1048576:.2f} MiB)")

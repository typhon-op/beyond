#!/usr/bin/env python3
"""Original Beyond the Veil boot splash: torn Jinn veil, cold flame shard, embers.
Deterministic PIL artwork; no external assets."""
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import math, random, os

ROOT = os.path.expanduser('~/workspace/graphic-design-office')
OUT = os.path.join(ROOT, 'game/assets/ui/btv_boot_splash_1600x900.png')
FONT = os.path.join(ROOT, 'game/assets/fonts/NotoSansArabic-Regular.ttf')
S = 2
W, H = 1600*S, 900*S
random.seed(71229)

# Dark charcoal-plum vertical/radial ground matching boot bg (9,8,11-ish).
base = Image.new('RGB', (W,H), (9,8,12))
px = base.load()
cx, cy = W*0.5, H*0.43
for y in range(H):
    for x in range(0,W,2):
        dx=(x-cx)/(W*0.62); dy=(y-cy)/(H*0.72)
        d=min(1.0, math.sqrt(dx*dx+dy*dy))
        glow=max(0.0,1-d)**2
        r=int(9+25*glow+5*(y/H)); g=int(8+17*glow+3*(y/H)); b=int(12+34*glow+7*(1-y/H))
        px[x,y]=(r,g,b)
        if x+1<W: px[x+1,y]=(r,g,b)
img=base.convert('RGBA')

# Soft central cold light.
light=Image.new('RGBA',(W,H),(0,0,0,0)); ld=ImageDraw.Draw(light)
ld.ellipse([cx-430*S,cy-360*S,cx+430*S,cy+360*S],fill=(55,130,190,72))
img.alpha_composite(light.filter(ImageFilter.GaussianBlur(90*S)))

# Ash/ember field.
d=ImageDraw.Draw(img,'RGBA')
for _ in range(650):
    x=random.uniform(0,W); y=random.uniform(0,H); r=random.uniform(.7,2.4)*S
    warm=random.random()<.38
    col=(255,151,62,random.randint(35,150)) if warm else (185,205,225,random.randint(18,85))
    d.ellipse([x-r,y-r,x+r,y+r],fill=col)

# Bronze broken seal ring behind veil.
ring=Image.new('RGBA',(W,H),(0,0,0,0)); rd=ImageDraw.Draw(ring)
box=[cx-292*S,cy-292*S,cx+292*S,cy+292*S]
for width,alpha,col in [(10,42,(105,63,35)),(5,150,(176,112,58)),(2,190,(232,174,99))]:
    rd.arc(box,start=118,end=422,fill=col+(alpha,),width=width*S)
    rd.arc(box,start=438,end=472,fill=col+(alpha,),width=width*S)
# small seal ticks
for a in range(0,360,30):
    if 82<a<112: continue
    t=math.radians(a); r1=306*S; r2=322*S
    rd.line([cx+math.cos(t)*r1,cy+math.sin(t)*r1,cx+math.cos(t)*r2,cy+math.sin(t)*r2],fill=(205,145,79,125),width=3*S)
img.alpha_composite(ring.filter(ImageFilter.GaussianBlur(1*S)))
d=ImageDraw.Draw(img,'RGBA')

# Torn veil curtains: layered translucent flowing ribbons left/right.
def curtain(side):
    layer=Image.new('RGBA',(W,H),(0,0,0,0)); ld=ImageDraw.Draw(layer,'RGBA')
    for i in range(17):
        t=i/16
        outer_x=cx+side*(300-78*t)*S
        inner_top=cx+side*(42+88*t)*S
        inner_mid=cx+side*(128+62*math.sin(t*2.2))*S
        inner_bot=cx+side*(68+132*t)*S
        top=cy-(285-48*t)*S; bot=cy+(292-35*t)*S
        pts=[]
        for j in range(25):
            u=j/24; y=top+(bot-top)*u
            # inner torn edge, waving inward/outward
            inner=(inner_top*(1-u)**2 + 2*inner_mid*u*(1-u) + inner_bot*u*u)
            inner += side*math.sin(u*9+t*5)*15*S*(0.35+u)
            pts.append((inner,y))
        for j in range(24,-1,-1):
            u=j/24; y=top+(bot-top)*u
            x=outer_x+side*math.sin(u*5+t*3)*22*S
            pts.append((x,y))
        alpha=int(15+42*(1-t))
        col=(74,112,151) if i%3 else (43,70,105)
        ld.polygon(pts,fill=col+(alpha,))
    # bright torn edge
    pts=[]
    for j in range(49):
        u=j/48; y=cy-285*S+577*S*u
        x=cx+side*(58+72*math.sin(u*math.pi)+18*math.sin(u*11))*S
        pts.append((x,y))
    ld.line(pts,fill=(158,211,242,165),width=3*S,joint='curve')
    layer=layer.filter(ImageFilter.GaussianBlur(2*S))
    alpha=layer.getchannel('A'); fade=Image.new('L',(1,H),0)
    for yy in range(H):
        u=yy/H; fade.putpixel((0,yy),int(255*min(1,max(0,(u-.055)/.12))*min(1,max(0,(.79-u)/.10))))
    from PIL import ImageChops
    layer.putalpha(ImageChops.multiply(alpha,fade.resize((W,H))))
    return layer
img.alpha_composite(curtain(-1)); img.alpha_composite(curtain(1))
d=ImageDraw.Draw(img,'RGBA')

# Central smokeless cold-flame shard (layered teardrop polygons).
def flame(scale, col, alpha, yoff=0):
    pts=[]
    for j in range(61):
        u=j/60; ang=u*2*math.pi
        # teardrop: narrow top, fuller base
        rx=math.sin(ang)*(82-28*math.cos(ang))*scale*S
        ry=(-math.cos(ang)*205 + 35*math.sin(ang)**2)*scale*S
        # slight rightward flame curl at top
        curl=max(0,-math.cos(ang))**3*34*scale*S
        pts.append((cx+rx+curl,cy+ry+yoff*S))
    layer=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(layer).polygon(pts,fill=col+(alpha,))
    return layer
for scale,col,alpha,blur in [(1.28,(35,112,184),70,28),(1.0,(62,164,226),205,7),(.72,(119,207,246),235,3),(.43,(224,246,255),245,1)]:
    img.alpha_composite(flame(scale,col,alpha).filter(ImageFilter.GaussianBlur(blur*S)))
d=ImageDraw.Draw(img,'RGBA')
# Ember core / seal shard diamond.
core=[(cx,cy-58*S),(cx+34*S,cy+22*S),(cx,cy+112*S),(cx-34*S,cy+22*S)]
d.polygon(core,fill=(255,176,82,235),outline=(255,224,166,255),width=3*S)
d.line([cx,cy-58*S,cx,cy+112*S],fill=(255,240,205,210),width=2*S)
# Forge bowl / broken seal base.
d.polygon([(cx-132*S,cy+205*S),(cx+132*S,cy+205*S),(cx+82*S,cy+270*S),(cx-82*S,cy+270*S)],fill=(28,29,38,245),outline=(176,112,58,255),width=4*S)
d.line([cx-132*S,cy+205*S,cx+132*S,cy+205*S],fill=(238,184,105,255),width=5*S)
for xoff in (-72,0,72):
    d.ellipse([cx+(xoff-7)*S,cy+224*S,cx+(xoff+7)*S,cy+238*S],fill=(255,151,62,220))

# TYPHON studio wordmark: individually spaced display-serif letters with a
# bronze-to-ember gradient, dark carved outline, cold rim light and horn/flame cuts.
word='TYPHON'
font_ty=ImageFont.truetype('/usr/share/fonts/truetype/noto/NotoSerifDisplay-ExtraBold.ttf',92*S)
tracking=34*S
widths=[d.textlength(ch,font=font_ty) for ch in word]
total=sum(widths)+tracking*(len(word)-1)
x=cx-total/2; ty_y=718*S
mask=Image.new('L',(W,H),0); md=ImageDraw.Draw(mask)
centers=[]
for ch,w in zip(word,widths):
    md.text((x+w/2,ty_y),ch,font=font_ty,anchor='mm',fill=255)
    centers.append(x+w/2); x+=w+tracking
# Gradient fill clipped to letters.
grad=Image.new('RGBA',(W,H),(0,0,0,0)); gp=grad.load()
for yy in range(int(ty_y-62*S),int(ty_y+62*S)):
    u=(yy-(ty_y-62*S))/(124*S)
    col=(int(255-72*u),int(218-96*u),int(150-92*u),255)
    for xx in range(int(cx-total/2-10*S),int(cx+total/2+10*S)):
        gp[xx,yy]=col
shadow=Image.new('RGBA',(W,H),(0,0,0,0)); shadow.paste((0,0,0,220),(0,0,W,H),mask)
img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(5*S)),(0,7*S))
outline=mask.filter(ImageFilter.MaxFilter(9))
img.paste((24,15,10,255),(0,0),outline)
img.paste(grad,(0,0),mask)
d=ImageDraw.Draw(img,'RGBA')
# Cold top rim + ember cracks through the carved letters.
rim=Image.new('RGBA',(W,H),(0,0,0,0)); rim.paste((155,216,248,120),(0,0,W,H),mask)
img.alpha_composite(rim.filter(ImageFilter.GaussianBlur(2*S)),(0,-3*S))
d=ImageDraw.Draw(img,'RGBA')
random.seed(4409)
for _ in range(34):
    xx=random.uniform(cx-total/2,cx+total/2); yy=ty_y+random.uniform(-38,38)*S
    if mask.getpixel((int(xx),int(yy)))>0:
        d.line([xx,yy,xx+random.uniform(-24,24)*S,yy+random.uniform(4,18)*S],fill=(35,18,10,150),width=2*S)
# Horn arcs over O and a cold diamond in its counter; forked flame above Y.
o_x=centers[4]
d.arc([o_x-43*S,ty_y-58*S,o_x+43*S,ty_y+20*S],start=205,end=335,fill=(232,174,99,235),width=5*S)
d.polygon([(o_x,ty_y-17*S),(o_x+12*S,ty_y),(o_x,ty_y+17*S),(o_x-12*S,ty_y)],fill=(126,211,248,255),outline=(255,224,166,255),width=2*S)
y_x=centers[1]
d.polygon([(y_x,ty_y-64*S),(y_x+13*S,ty_y-42*S),(y_x+3*S,ty_y-46*S),(y_x,ty_y-34*S),(y_x-4*S,ty_y-46*S),(y_x-13*S,ty_y-42*S)],fill=(255,151,62,245))

# Game title. Arabic shaped RTL via libraqm.
arabic='ما وراء الحِجاب'
font_ar=ImageFont.truetype(FONT,68*S)
for dx,dy,col in [(0,4,(0,0,0,190)),(0,0,(255,190,105,60))]:
    d.text((cx+dx*S,800*S+dy*S),arabic,font=font_ar,anchor='mm',fill=col,direction='rtl',language='ar')
d.text((cx,800*S),arabic,font=font_ar,anchor='mm',fill=(246,226,190,255),direction='rtl',language='ar')
# divider + English
d.line([cx-285*S,842*S,cx-28*S,842*S],fill=(176,112,58,210),width=2*S)
d.line([cx+28*S,842*S,cx+285*S,842*S],fill=(176,112,58,210),width=2*S)
d.polygon([(cx,830*S),(cx+13*S,842*S),(cx,854*S),(cx-13*S,842*S)],fill=(255,176,82,255))
try:
    font_en=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',24*S)
except Exception:
    font_en=ImageFont.truetype(FONT,24*S)
label='B E Y O N D   T H E   V E I L'
d.text((cx,872*S),label,font=font_en,anchor='mm',fill=(190,199,214,235))

# Vignette edges.
vig=Image.new('RGBA',(W,H),(0,0,0,0)); vd=ImageDraw.Draw(vig)
vd.rectangle([0,0,W,H],fill=(0,0,0,118))
vd.ellipse([-W*.18,-H*.25,W*1.18,H*1.25],fill=(0,0,0,0))
img.alpha_composite(vig.filter(ImageFilter.GaussianBlur(80*S)))

os.makedirs(os.path.dirname(OUT),exist_ok=True)
img=img.convert('RGB').resize((1600,900),Image.Resampling.LANCZOS)
img.save(OUT,optimize=True)
print(OUT,img.size,os.path.getsize(OUT))

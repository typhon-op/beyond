#!/usr/bin/env python3
"""TYPHON / Beyond the Veil app icon set from the boot-splash emblem."""
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops
import math, os, random
ROOT=os.path.expanduser('~/workspace/graphic-design-office')
SP=os.path.join(ROOT,'game/assets/sprites')
random.seed(71229)

def emblem(size, mono=False, transparent=False):
    S=4; W=H=size*S; cx=W/2; cy=H*0.43
    img=Image.new('RGBA',(W,H),(0,0,0,0) if transparent else (9,8,12,255))
    if not transparent:
        px=img.load()
        for y in range(H):
            for x in range(W):
                dx=(x-cx)/(W*.68); dy=(y-cy)/(H*.68); d=min(1,math.sqrt(dx*dx+dy*dy)); g=max(0,1-d)**2
                px[x,y]=(int(9+28*g),int(8+18*g),int(12+38*g),255)
        d=ImageDraw.Draw(img,'RGBA')
        for _ in range(180):
            x,y=random.uniform(0,W),random.uniform(0,H); r=random.uniform(.7,2.2)*S
            col=(255,151,62,random.randint(35,140)) if random.random()<.4 else (185,205,225,random.randint(20,80))
            d.ellipse([x-r,y-r,x+r,y+r],fill=col)
    # cold glow
    if not mono:
        glow=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(glow).ellipse([cx-W*.34,cy-H*.34,cx+W*.34,cy+H*.34],fill=(55,130,190,72))
        img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(28*S)))
    d=ImageDraw.Draw(img,'RGBA')
    ring_col=(255,255,255,255) if mono else (205,145,79,235)
    box=[cx-W*.335,cy-W*.335,cx+W*.335,cy+W*.335]
    d.arc(box,start=118,end=422,fill=ring_col,width=max(2,int(7*S*size/432)))
    d.arc(box,start=438,end=472,fill=ring_col,width=max(2,int(7*S*size/432)))
    # veil curtains
    if not mono:
        for side in (-1,1):
            layer=Image.new('RGBA',(W,H),(0,0,0,0)); ld=ImageDraw.Draw(layer,'RGBA')
            for i in range(13):
                t=i/12; outer=cx+side*W*(.345-.09*t); top=cy-H*(.325-.055*t); bot=cy+H*(.335-.04*t)
                pts=[]
                for j in range(21):
                    u=j/20; y=top+(bot-top)*u
                    inner=cx+side*W*(.055+.10*math.sin(u*math.pi)+.035*t)+side*math.sin(u*9+t*5)*W*.018
                    pts.append((inner,y))
                for j in range(20,-1,-1):
                    u=j/20; pts.append((outer+side*math.sin(u*5+t*3)*W*.025,top+(bot-top)*u))
                ld.polygon(pts,fill=(62,98,138,int(18+44*(1-t))))
            img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(2*S)))
        d=ImageDraw.Draw(img,'RGBA')
    # flame layers
    def flame(scale,col,alpha,blur):
        pts=[]
        for j in range(61):
            u=j/60; a=u*2*math.pi
            rx=math.sin(a)*W*(.095-.032*math.cos(a))*scale
            ry=(-math.cos(a)*H*.235+math.sin(a)**2*H*.04)*scale
            curl=max(0,-math.cos(a))**3*W*.04*scale
            pts.append((cx+rx+curl,cy+ry))
        layer=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(layer).polygon(pts,fill=col+(alpha,))
        img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(blur*S)))
    if mono:
        flame(1.0,(255,255,255),255,0)
    else:
        flame(1.25,(35,112,184),75,12); flame(1.0,(62,164,226),215,3); flame(.72,(119,207,246),240,1); flame(.43,(224,246,255),250,0)
    d=ImageDraw.Draw(img,'RGBA')
    # ember shard (cut out in mono by transparent/dark diamond)
    core=[(cx,cy-H*.066),(cx+W*.039,cy+H*.025),(cx,cy+H*.128),(cx-W*.039,cy+H*.025)]
    if mono:
        # punch visual counter using destination-out via mask
        mask=Image.new('L',(W,H),0); ImageDraw.Draw(mask).polygon(core,fill=255)
        alpha=img.getchannel('A'); img.putalpha(ImageChops.subtract(alpha,mask)); d=ImageDraw.Draw(img,'RGBA')
    else:
        d.polygon(core,fill=(255,176,82,240),outline=(255,224,166,255),width=max(1,2*S))
    # bowl
    bowl=[(cx-W*.155,cy+H*.235),(cx+W*.155,cy+H*.235),(cx+W*.096,cy+H*.31),(cx-W*.096,cy+H*.31)]
    if mono:
        d.polygon(bowl,fill=(255,255,255,255))
    else:
        d.polygon(bowl,fill=(28,29,38,248),outline=(205,145,79,255),width=max(2,3*S))
        d.line([bowl[0],bowl[1]],fill=(238,184,105,255),width=max(2,4*S))
    # TYPHON wordmark
    font=ImageFont.truetype('/usr/share/fonts/truetype/noto/NotoSerifDisplay-ExtraBold.ttf',int(size*.105)*S)
    word='TYPHON'; tracking=size*.018*S
    widths=[d.textlength(c,font=font) for c in word]; total=sum(widths)+tracking*5; x=cx-total/2; y=H*.865
    for c,w in zip(word,widths):
        if not mono: d.text((x+w/2,y+3*S),c,font=font,anchor='mm',fill=(0,0,0,210))
        d.text((x+w/2,y),c,font=font,anchor='mm',fill=(255,255,255,255) if mono else (246,214,160,255))
        x+=w+tracking
    return img.resize((size,size),Image.Resampling.LANCZOS)

def background(size):
    S=2; W=H=size*S; img=Image.new('RGBA',(W,H),(9,8,12,255)); px=img.load(); cx=cy=W/2
    for y in range(H):
        for x in range(W):
            dx=(x-cx)/(W*.72); dy=(y-cy)/(H*.72); d=min(1,math.sqrt(dx*dx+dy*dy)); g=max(0,1-d)**2
            px[x,y]=(int(9+30*g),int(8+19*g),int(12+42*g),255)
    d=ImageDraw.Draw(img,'RGBA')
    for _ in range(140):
        x,y=random.uniform(0,W),random.uniform(0,H); r=random.uniform(.7,2)*S
        d.ellipse([x-r,y-r,x+r,y+r],fill=(255,151,62,random.randint(25,110)) if random.random()<.4 else (185,205,225,random.randint(15,65)))
    return img.resize((size,size),Image.Resampling.LANCZOS)

os.makedirs(SP,exist_ok=True)
emblem(192).save(os.path.join(SP,'btv_launcher_icon_192_v01.png'),optimize=True)
# Adaptive foreground: emblem already inside central safe area; transparent.
fg=Image.new('RGBA',(432,432),(0,0,0,0)); fg.alpha_composite(emblem(324,transparent=True),(54,54)); fg.save(os.path.join(SP,'btv_launcher_fg_432_v01.png'),optimize=True)
background(432).save(os.path.join(SP,'btv_launcher_bg_432_v01.png'),optimize=True)
mono=Image.new('RGBA',(432,432),(0,0,0,0)); mono.alpha_composite(emblem(324,mono=True,transparent=True),(54,54)); mono.save(os.path.join(SP,'btv_launcher_mono_432_v01.png'),optimize=True)
# Store icon + preview sheet
emblem(512).save(os.path.join(ROOT,'release/store_icon_512.png'),optimize=True)
for f in ['btv_launcher_icon_192_v01.png','btv_launcher_fg_432_v01.png','btv_launcher_bg_432_v01.png','btv_launcher_mono_432_v01.png']:
    p=os.path.join(SP,f); print(f,Image.open(p).size,os.path.getsize(p))

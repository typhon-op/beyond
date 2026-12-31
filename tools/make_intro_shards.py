#!/usr/bin/env python3
"""Intro v2: Seal Shards story, Arabic voiceover, no hero/player mention."""
import subprocess, sys, math, random
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter
ROOT="/home/hatch/workspace/graphic-design-office"
W,H,FPS=640,360,24
TOTAL=40.0; SCENE=7.2; FADE=1.0
random.seed(11)
key=Image.open(f"{ROOT}/release/feature_graphic_v04.webp").convert("RGB")
bosses=Image.open(f"{ROOT}/art-v04/bosses-v04.webp").convert("RGB")
def box(cx,cy,w,img):
    h=w*9/16; x=min(max(cx-w/2,0),img.width-w); y=min(max(cy-h/2,0),img.height-h)
    return (x,y,x+w,y+h)
SCENES=[
 (key,box(1024,496,2048,key),box(1024,470,1700,key)),      # veil/seal world
 (key,box(760,470,1100,key),box(760,450,820,key)),        # breaking
 (bosses,box(896,672,1792,bosses),box(896,640,1450,bosses)), # six kings
 (key,box(1720,480,1050,key),box(1750,450,800,key)),      # seventh throne
 (bosses,box(450,1000,1100,bosses),box(500,950,850,bosses)), # whisper promise
 (key,box(1024,430,1700,key),box(1024,450,2048,key)),     # shards wait
]
def shard(d,cx,cy,s,ang,alpha):
    pts=[]
    for dx,dy in [(0,-1),(0.45,-0.2),(0.25,1),(-0.3,0.75),(-0.5,-0.25)]:
        x=dx*math.cos(ang)-dy*math.sin(ang); y=dx*math.sin(ang)+dy*math.cos(ang)
        pts.append((cx+x*s,cy+y*s))
    d.polygon(pts,fill=(255,170,70,alpha),outline=(255,230,170,alpha))
    d.line([pts[0],pts[2]],fill=(255,240,200,alpha),width=2)
def frame_at(t):
    idx=min(int(t//(SCENE-FADE)),len(SCENES)-1); local=t-idx*(SCENE-FADE)
    def render(i,lt):
        img,b0,b1=SCENES[i]; p=min(max(lt/SCENE,0),1); p=p*p*(3-2*p)
        b=tuple(b0[k]+(b1[k]-b0[k])*p for k in range(4))
        return img.crop([int(v) for v in b]).resize((W,H),Image.LANCZOS)
    f=render(idx,local)
    if local>SCENE-FADE and idx+1<len(SCENES):
        f=Image.blend(f,render(idx+1,local-(SCENE-FADE)),(local-(SCENE-FADE))/FADE)
    f=ImageEnhance.Brightness(f).enhance(0.88)
    glow=Image.new("RGBA",(W,H),(0,0,0,0)); d=ImageDraw.Draw(glow,"RGBA")
    # central seal ring + seven shards: scatter scene2, orbit kings, converge final
    cx,cy=W//2,150
    d.ellipse([cx-78,cy-78,cx+78,cy+78],outline=(255,180,80,90),width=3)
    for i in range(7):
        a=i/7*math.tau+t*0.25
        if idx==0: r=18+8*math.sin(t*2+i)
        elif idx==1: r=18+local*22
        elif idx==5: r=max(34,120-local*13)
        else: r=105+10*math.sin(t*1.5+i)
        shard(d,cx+math.cos(a)*r,cy+math.sin(a)*r*0.72,17+3*math.sin(t*3+i),a,215)
    f=Image.alpha_composite(f.convert("RGBA"),glow.filter(ImageFilter.GaussianBlur(1.2))).convert("RGB")
    d=ImageDraw.Draw(f,"RGBA")
    for i in range(46):
        a=int(160*(1-i/46)); d.line([(0,i),(W,i)],fill=(0,0,0,a)); d.line([(0,H-1-i),(W,H-1-i)],fill=(0,0,0,a))
    for i in range(30):
        x=(i*137+t*(9+i%5*3))%W; y=H-((i*89+t*(14+i%7*4))%H); r=1+(i%3)
        d.ellipse([x-r,y-r,x+r,y+r],fill=(255,150,60,115))
    if t<0.8: f=Image.blend(Image.new("RGB",(W,H)),f,t/0.8)
    if t>TOTAL-1.2: f=Image.blend(f,Image.new("RGB",(W,H)),(t-(TOTAL-1.2))/1.2)
    return f
def encode(out):
    cmd=["ffmpeg","-y","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-",
     "-i",f"{ROOT}/tools/intro_shards_voice.mp3","-i",f"{ROOT}/game/assets/audio/mus_throne_loop.ogg",
     "-filter_complex","[1:a]adelay=700|700,volume=1.15[v];[2:a]atrim=0:40,volume=0.16,afade=t=in:d=2,afade=t=out:st=37:d=3[m];[v][m]amix=inputs=2:duration=first:normalize=0[a]",
     "-map","0:v","-map","[a]","-c:v","libtheora","-q:v","3","-pix_fmt","yuv420p",
     "-c:a","libvorbis","-b:a","48k","-ac","1","-t",str(TOTAL),out]
    p=subprocess.Popen(cmd,stdin=subprocess.PIPE,stderr=subprocess.DEVNULL)
    for i in range(int(TOTAL*FPS)): p.stdin.write(frame_at(i/FPS).tobytes())
    p.stdin.close(); p.wait(); print(out,"rc",p.returncode)
if __name__=="__main__": encode(sys.argv[1])

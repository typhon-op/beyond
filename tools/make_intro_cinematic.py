#!/usr/bin/env python3
"""Intro cinematic short film: kings move/speak (2.5D animated painted scenes,
dramatic camera, speaking bob/pulse, shard glow, embers, grain, letterbox),
Arabic king dialogue + narrator, Seal Shards story, no player mention.
Video-gen unavailable in region, so animated in-house. 1280x720 Theora q4 master (P3-3); ship transcode: hqdn3d + q1 -> ~4.4MB intro.ogv."""
import subprocess, sys, math, random, glob
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter
ROOT="/home/hatch/workspace/graphic-design-office"
W,H,FPS=1280,720,24
S=W/640.0
random.seed(23)
imgs=sorted(glob.glob(f"{ROOT}/intro-cinematic/*.webp"))
# order by creation: seal, kingsA, kingsB, throne (filenames from generation)
seal=Image.open(f"{ROOT}/intro-cinematic/media-generation-cinematic-dark-fantasy-film-st-0-442104c4-1b7d-4bdc-a762-903a6ed6b460.webp").convert("RGB")
kA=Image.open(f"{ROOT}/intro-cinematic/media-generation-cinematic-dark-fantasy-film-st-0-4b1fcf9a-2b4e-499f-a9c3-e53eaa53b8e7.webp").convert("RGB")
kB=Image.open(f"{ROOT}/intro-cinematic/media-generation-cinematic-dark-fantasy-film-st-0-137ae005-6a36-4cea-b80f-6f9c60c3f2b2.webp").convert("RGB")
thr=Image.open(f"{ROOT}/intro-cinematic/media-generation-cinematic-dark-fantasy-film-st-0-d1b2f096-487a-47f2-9cdf-064faca7d823.webp").convert("RGB")
# (start,end,img,focus_x_frac,zoom_start,zoom_end,speaking)
SCENES=[
 (0.0,9.5,seal,0.5,1.0,1.35,False),
 (9.5,12.9,kA,0.22,1.55,1.85,True),
 (12.9,15.1,kA,0.5,1.55,1.85,True),
 (15.1,18.2,kA,0.78,1.55,1.85,True),
 (18.2,20.6,kB,0.22,1.55,1.85,True),
 (20.6,23.3,kB,0.5,1.55,1.85,True),
 (23.3,26.1,kB,0.78,1.55,1.85,True),
 (26.1,29.5,thr,0.5,1.3,1.6,True),
 (29.5,41.0,thr,0.5,1.6,1.0,False),
]
TOTAL=41.0
def frame_at(t):
    sc=SCENES[-1]
    for s in SCENES:
        if s[0]<=t<s[1]: sc=s;break
    st,en,img,fx,z0,z1,speak=sc
    p=min(max((t-st)/(en-st),0),1); pe=p*p*(3-2*p)
    zoom=z0+(z1-z0)*pe
    cw=img.width/zoom; ch=cw*9/16
    cx=img.width*fx; cy=img.height*0.46
    # speaking: head/body bob + push pulse (lip-sync feel), idle sway otherwise
    bob=(math.sin(t*9.0)*6+math.sin(t*23.0)*2.5 if speak else math.sin(t*1.4)*4)*S
    sway=math.sin(t*0.9)*10*S
    shake=0
    if 4.2<t<5.4: shake=(5.4-t)*14*S  # seal shatter impact
    x=min(max(cx-cw/2+sway+random.uniform(-shake,shake),0),img.width-cw)
    y=min(max(cy-ch/2+bob+random.uniform(-shake,shake),0),img.height-ch)
    f=img.crop([int(x),int(y),int(x+cw),int(y+ch)]).resize((W,H),Image.LANCZOS)
    # crossfade 0.35s at scene starts
    if t-st<0.35 and st>0:
        prev=[s for s in SCENES if s[1]<=st][-1]
        pf=prev[2].resize((W,H),Image.LANCZOS)
        f=Image.blend(pf,f,(t-st)/0.35)
    flick=0.92+0.05*math.sin(t*7.3)+0.03*math.sin(t*17.0)
    f=ImageEnhance.Brightness(f).enhance(flick)
    glow=Image.new("RGBA",(W,H),(0,0,0,0)); d=ImageDraw.Draw(glow,"RGBA")
    # glowing shards: scatter at shatter, orbit speaking king, converge finale
    for i in range(7):
        a=i/7*math.tau+t*0.6
        if t<4.2: r=(26+6*math.sin(t*3+i))*S; cx2,cy2=W//2,int(150*S)
        elif t<9.5: r=(26+(t-4.2)*55)*S; cx2,cy2=W//2,int(150*S)
        elif t<29.5: r=(95+12*math.sin(t*2+i))*S; cx2,cy2=W//2,int(165*S)
        else: r=max(30,150-(t-29.5)*11)*S; cx2,cy2=W//2,int(150*S)
        sx,sy=cx2+math.cos(a)*r,cy2+math.sin(a)*r*0.68
        s=(13+3*math.sin(t*4+i))*S
        pts=[(sx,sy-s),(sx+s*0.45,sy),(sx,sy+s),(sx-s*0.45,sy)]
        d.polygon(pts,fill=(255,175,75,220),outline=(255,235,180,255))
    f=Image.alpha_composite(f.convert("RGBA"),glow.filter(ImageFilter.GaussianBlur(1.4*S))).convert("RGB")
    d=ImageDraw.Draw(f,"RGBA")
    for i in range(38):  # embers
        x=(i*137*S+t*(11+i%5*4)*S)%W; y=H-((i*89*S+t*(16+i%7*5)*S)%H); r=(1+(i%3))*S
        d.ellipse([x-r,y-r,x+r,y+r],fill=(255,150,60,120))
    for i in range(int(30*S)):  # letterbox
        d.line([(0,i),(W,i)],fill=(0,0,0,235)); d.line([(0,H-1-i),(W,H-1-i)],fill=(0,0,0,235))
    # film grain
    px=f.load()
    for _ in range(int(900*S*S)):
        gx,gy=random.randrange(W),random.randrange(H)
        r,g,b=px[gx,gy]; n=random.randint(-14,14)
        px[gx,gy]=(max(0,min(255,r+n)),max(0,min(255,g+n)),max(0,min(255,b+n)))
    if t<0.8: f=Image.blend(Image.new("RGB",(W,H)),f,t/0.8)
    if t>TOTAL-1.2: f=Image.blend(f,Image.new("RGB",(W,H)),(t-(TOTAL-1.2))/1.2)
    return f
def encode(out):
    V=f"{ROOT}/intro-cinematic/voice"
    # SAME narrator voice Lucas approved in intro-shards-under1mb.mp4:
    # raw TTS files unprocessed (F0 ~100Hz deep adult), shards mix
    # at matched level. NO pitch/formant/tempo shifting —
    # shifted variants sounded childlike and Lucas rejected them.
    # See tools/restore_intro_voice.py (audio-swap without re-render).
    lines=[("narr1",300,9.45),("k1",9500,12.85),("k2",12900,15.05),("k3",15100,18.15),
           ("k4",18200,20.55),("k5",20600,23.25),("k6",23300,26.05),("k7",26100,29.45),("narr2",29800,40.9)]
    inputs=[]; filt=[]; labels=[]
    for i,(name,delay,end) in enumerate(lines):
        dur=end-delay/1000.0
        inputs+=["-i",f"{V}/{name}.mp3"]
        filt.append(f"[{i+1}:a]aresample=44100,aformat=channel_layouts=stereo,atrim=0:{dur:.2f},afade=t=out:st={max(dur-0.25,0):.2f}:d=0.25,adelay={delay}|{delay},volume=0.95[v{i}]")
        labels.append(f"[v{i}]")
    mi=len(lines); inputs+=["-i",f"{ROOT}/game/assets/audio/mus_throne_loop.ogg"]
    filt.append(f"[{mi+1}:a]aresample=44100,aformat=channel_layouts=stereo,atrim=0:{TOTAL},volume=0.13,afade=t=in:d=2,afade=t=out:st={TOTAL-3}:d=3[m]")
    labels.append("[m]")
    filt.append("".join(labels)+f"amix=inputs={len(labels)}:duration=longest:normalize=0,alimiter=level_in=1:level_out=0.89:limit=0.89:attack=2:release=60:asc=1[a]")
    cmd=["ffmpeg","-y","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-"]+inputs+[
     "-filter_complex",";".join(filt),"-map","0:v","-map","[a]",
     "-c:v","libtheora","-q:v","4","-pix_fmt","yuv420p","-c:a","libvorbis","-b:a","96k","-ac","2","-t",str(TOTAL),out]
    p=subprocess.Popen(cmd,stdin=subprocess.PIPE,stderr=subprocess.DEVNULL)
    for i in range(int(TOTAL*FPS)): p.stdin.write(frame_at(i/FPS).tobytes())
    p.stdin.close(); p.wait(); print(out,"rc",p.returncode)
if __name__=="__main__": encode(sys.argv[1])

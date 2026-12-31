#!/usr/bin/env python3
"""Beyond the Veil - region audio. Original synthesis, no samples.
Music loops 32s stereo OGG, ambience 24s stereo OGG, boss stings WAV mono."""
import numpy as np, os, subprocess
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

SR=44100
OUT=os.path.expanduser("~/workspace/graphic-design-office/game/assets/audio")
rng=np.random.default_rng(20261230)
def t(d): return np.arange(int(SR*d))/SR
def env(n,a=0.005,d=None):
 e=np.ones(n); na=max(1,int(SR*a)); e[:na]=np.linspace(0,1,na)
 if d:
  nd=max(1,int(SR*d)); e[-nd:]*=np.linspace(1,0,nd)
 return e
def decay(n,tau): return np.exp(-np.arange(n)/(SR*tau))
def lp(x,fc,o=2): return sosfilt(butter(o,fc,btype='low',fs=SR,output='sos'),x)
def hp(x,fc,o=2): return sosfilt(butter(o,fc,btype='high',fs=SR,output='sos'),x)
def bp(x,lo,hi,o=2): return sosfilt(butter(o,[lo,hi],btype='band',fs=SR,output='sos'),x)
def noise(d): return rng.standard_normal(int(SR*d))
def pluck(f,dur=0.6,bright=1.0):
 x=t(dur); y=np.zeros_like(x)
 for k in range(1,9): y+=bright/(k**1.6)*np.sin(2*np.pi*f*k*x)
 return lp(y*decay(len(x),0.16)*env(len(x),0.002,0.05),5200)
def ney(f,dur=1.0,vib=5.0):
 x=t(dur); fr=f*(1+0.006*np.sin(2*np.pi*vib*x)*np.minimum(1,x*3))
 ph=2*np.pi*np.cumsum(fr)/SR
 y=np.sin(ph)+0.35*np.sin(2*ph)+0.12*np.sin(3*ph)
 return (y*0.8+bp(noise(dur),f*1.6,f*3.2)*0.10)*env(len(x),0.09,0.18)
def bell(f,dur=1.4,tau=0.4):
 x=t(dur); y=np.zeros_like(x)
 for r,a in [(1,1),(2.02,.55),(2.74,.35),(3.76,.22),(5.4,.10)]:
  y+=a*np.sin(2*np.pi*f*r*x)*decay(len(x),tau/(1+r*0.35))
 return y*env(len(x),0.002,0.08)
def drum(dur=0.4,f0=95,f1=48,snap=0.25):
 x=t(dur); f=f1+(f0-f1)*np.exp(-x*22)
 y=np.sin(2*np.pi*np.cumsum(f)/SR)*decay(len(x),0.11)
 y+=hp(noise(dur),1800)*snap*decay(len(x),0.018)
 return y*env(len(x),0.001,0.04)
def tek(dur=0.16):
 x=t(dur); y=bp(noise(dur),900,3400)*decay(len(x),0.03)
 y+=np.sin(2*np.pi*320*x)*0.35*decay(len(x),0.025)
 return y*env(len(x),0.001,0.03)
def boom(dur=1.4,f0=70):
 x=t(dur); f=34+(f0-34)*np.exp(-x*5)
 y=np.sin(2*np.pi*np.cumsum(f)/SR)*decay(len(x),0.42)
 y+=lp(noise(dur),260)*0.55*decay(len(x),0.30)
 return y*env(len(x),0.004,0.12)
def wrap_add(L,R,sig,at,gl=1.0,gr=1.0):
 n=len(L); idx=(int(SR*at)+np.arange(len(sig)))%n
 L[idx]+=sig*gl; R[idx]+=sig*gr
def norm(x,peak):
 m=np.max(np.abs(x)) or 1; return x*(peak/m)
def save_ogg(name,st,peak=0.78):
 st=norm(st,peak); wav=f"/tmp/{name}.wav"
 wavfile.write(wav,SR,(st*32767).astype(np.int16))
 subprocess.run(["ffmpeg","-y","-v","error","-i",wav,"-c:a","libvorbis","-q:a","5",os.path.join(OUT,name+".ogg")],check=True)
 print(name+".ogg",f"{len(st)/SR:.1f}s peak={np.max(np.abs(st)):.2f} rms={np.sqrt(np.mean(st**2)):.3f} seam={np.max(np.abs(st[0]-st[-1])):.4f}")
def save_wav(name,x,peak=0.9):
 x=norm(np.asarray(x,float),peak)
 wavfile.write(os.path.join(OUT,name),SR,(x*32767).astype(np.int16))
 print(name,f"{len(x)/SR:.2f}s peak={np.max(np.abs(x)):.2f} rms={np.sqrt(np.mean(x**2)):.3f}")
def circ_smooth(x,sec=1.5):
 # blend tail into head for seamless noise loops (stereo or mono)
 n=int(SR*sec); w=np.linspace(0,1,n)
 if x.ndim==2: w=w[:,None]
 x=x.copy(); x[:n]=x[:n]*w+x[-n:]*(1-w); x[-n:]=x[:n].copy() if False else x[-n:]
 # make last sample approach first: fade last sec toward head segment
 x[-n:]=x[-n:]*(1-w)+x[:n]*w
 return x

# region: root Hz, scale ratios, drum intensity, density, instrument, drone dissonance
REGIONS={
 "forest": dict(root=146.83,scale=[1,1.189,1.335,1.498,1.782,2],drum=0.15,dens=0.35,inst="pluck",diss=1.059),
 "marsh":  dict(root=130.81,scale=[1,1.122,1.26,1.498,1.682,2],drum=0.25,dens=0.45,inst="pluck",diss=1.0),
 "desert": dict(root=146.83,scale=[1,1.059,1.26,1.335,1.498,1.587,1.782,2],drum=0.8,dens=0.7,inst="pluck",diss=1.059),
 "heights":dict(root=164.81,scale=[1,1.122,1.26,1.498,1.682,2],drum=0.1,dens=0.3,inst="bell",diss=1.0),
 "ruins":  dict(root=138.59,scale=[1,1.189,1.335,1.414,1.782,2],drum=0.35,dens=0.5,inst="bell",diss=1.414),
 "throne": dict(root=110.0, scale=[1,1.059,1.26,1.414,1.587,2],drum=0.55,dens=0.4,inst="ney",diss=1.059),
 "waste":  dict(root=98.0,  scale=[1,1.189,1.498,1.782,2],drum=0.2,dens=0.22,inst="pluck",diss=1.414),
}
def music(name,cfg):
 dur=32.0;n=int(SR*dur);x=t(dur);L=np.zeros(n);R=np.zeros(n);root=cfg["root"]
 # quantize drone to integer cycles
 def q(f): return round(f*dur)/dur
 drone=(np.sin(2*np.pi*q(root/2)*x)*0.30+np.sin(2*np.pi*q(root*0.75)*x)*0.16
        +np.sin(2*np.pi*q(root)*x)*0.10)*(0.85+0.15*np.sin(2*np.pi*x/8))
 if cfg["diss"]!=1.0:
  drone+=np.sin(2*np.pi*q(root*cfg["diss"])*x)*0.07*(0.5+0.5*np.sin(2*np.pi*x/16))
 L+=drone;R+=drone*0.96
 scale=[root*2*r for r in cfg["scale"]]
 seq=[0,2,1,3,2,4,3,1,0,3,2,1,4,3,2,0]
 step=0.5
 for i in range(int(dur/step)):
  if rng.random()>cfg["dens"]: continue
  f=scale[seq[i%len(seq)]%len(scale)]
  s=(pluck(f,0.7)*0.36 if cfg["inst"]=="pluck" else
     bell(f,1.6,tau=0.55)*0.30 if cfg["inst"]=="bell" else ney(f,0.9)*0.22)
  pan=0.7+0.3*np.sin(i*1.1)
  wrap_add(L,R,s,i*step,pan,1.4-pan)
 # ney phrase every 16s
 for start in (4.0,20.0):
  at=start
  for idx in (3,2,1):
   f=scale[min(idx,len(scale)-1)]*2
   wrap_add(L,R,ney(f,1.3)*0.16,at,0.9,1.0);at+=1.4
 # drums
 if cfg["drum"]>0:
  pat=[1,0,2,0,1,0,2,2]
  for bar in range(16):
   for i,p in enumerate(pat):
    at=bar*2+i*0.25
    if p==1: wrap_add(L,R,drum(0.4,100,50,0.3)*0.8*cfg["drum"],at,1,0.92)
    elif p==2: wrap_add(L,R,tek()*0.5*cfg["drum"],at,0.85,1)
 save_ogg(f"mus_{name}_loop",np.stack([L,R],axis=1),0.76)

def ambience(name,cfg):
 dur=24.0;xf=int(SR*1.5);n=int(SR*dur)+xf;L=np.zeros(n);R=np.zeros(n)
 conf={
  "forest":(300,1400,0.5,"drip"),"marsh":(200,900,0.45,"bubble"),
  "desert":(400,2400,0.55,"gust"),"heights":(600,3200,0.5,"clink"),
  "ruins":(250,1100,0.45,"crackle"),"throne":(120,600,0.6,"void"),
  "waste":(300,1800,0.5,"ash")}[name]
 lo,hi,gain,kind=conf
 gdur=dur+1.5
 for buf,seedgain in [(L,1.0),(R,0.92)]:
  w=bp(noise(gdur),lo,hi)*gain*seedgain
  w*=0.7+0.3*np.sin(2*np.pi*t(gdur)/12+rng.random()*3)
  buf[:]+=w
 root=cfg["root"]
 x=t(gdur); drone=np.sin(2*np.pi*(round(root/2*dur)/dur)*x)*0.12
 L+=drone;R+=drone
 # events
 for _ in range(46):
  at=rng.random()*dur; pan=rng.random()
  if kind=="drip":
   xx=t(0.25); f=900*np.exp(-xx*18)+500
   s=np.sin(2*np.pi*np.cumsum(f)/SR)*decay(len(xx),0.05)*0.5
  elif kind=="bubble":
   xx=t(0.3); f=180+260*xx/0.3
   s=np.sin(2*np.pi*np.cumsum(f)/SR)*decay(len(xx),0.09)*0.45
  elif kind=="gust":
   s=bp(noise(1.4),700,3000)*env(int(SR*1.4),0.4,0.6)*0.5
  elif kind=="clink":
   s=bell(rng.choice([1568,2093,2637]),0.7,tau=0.18)*0.22
  elif kind=="crackle":
   s=hp(noise(0.12),3000)*decay(int(SR*0.12),0.02)*0.7
   if rng.random()<0.25: s=np.concatenate([s,bp(noise(0.5),100,500)*decay(int(SR*0.5),0.15)*0.5])
  elif kind=="void":
   s=ney(root*rng.choice([1,1.059,1.414]),1.8,vib=3)*0.18
  else: # ash
   s=bp(noise(0.9),900,4200)*env(int(SR*0.9),0.25,0.4)*0.35
  wrap_add(L,R,s,at,1-pan*0.6,0.4+pan*0.6)
 st=np.stack([L,R],axis=1)
 # circular crossfade: fold extra 1.5s tail into head, equal-power
 w=np.linspace(0,1,xf)[:,None]
 out=st[:int(SR*dur)].copy()
 out[:xf]=out[:xf]*np.sqrt(w)+st[int(SR*dur):]*np.sqrt(1-w)
 save_ogg(f"amb_{name}_loop",out,0.72)

def stings(name,cfg):
 root=cfg["root"]
 buf=np.zeros(int(SR*2.8))
 add=lambda s,at,g=1.0: buf.__setitem__(slice(int(SR*at),min(len(buf),int(SR*at)+len(s))),buf[int(SR*at):min(len(buf),int(SR*at)+len(s))]+s[:min(len(buf),int(SR*at)+len(s))-int(SR*at)]*g)
 add(boom(1.7,78),0,1.0);add(drum(0.5,110,50,0.4),0,0.9)
 add(drum(0.5,110,50,0.4),0.55,0.9);add(drum(0.6,120,48,0.45),1.1,1.0)
 add(ney(root*2,1.8,vib=6),0.35,0.30)
 add(ney(root*2*cfg["diss"],1.8,vib=6.4),0.35,0.26)
 add(bell(root,2.2,tau=0.65),1.1,0.55)
 r=bp(noise(1.1),400,3800)*np.linspace(0,1,int(SR*1.1))**2*0.35
 add(r,0,1.0)
 save_wav(f"sfx_boss_intro_{name}.wav",buf,0.92)
 # defeat: descending resolve + shard shimmer
 buf=np.zeros(int(SR*2.6))
 notes=[root*4,root*3,root*2,root*1.5,root*2]
 for i,f in enumerate(notes):
  add(pluck(f,1.0,bright=1.05),i*0.22,0.5)
  add(bell(f*2,1.4,tau=0.45),i*0.22,0.16)
 add(ney(root*2,1.6,vib=4),0.9,0.18)
 add(bell(root,2.0,tau=0.8),1.0,0.4)
 sh=hp(noise(1.0),6000)*decay(int(SR*1.0),0.3)*0.10
 add(sh,0.8,1.0)
 save_wav(f"sfx_boss_defeat_{name}.wav",buf,0.88)

if __name__=="__main__":
 os.makedirs(OUT,exist_ok=True)
 for name,cfg in REGIONS.items():
  music(name,cfg);ambience(name,cfg);stings(name,cfg)
 print("done",len(REGIONS),"regions")

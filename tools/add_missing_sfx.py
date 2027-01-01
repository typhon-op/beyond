#!/usr/bin/env python3
"""Nour: missing-event SFX + water proximity loops. Original synthesis, deterministic.
Every action/UI/world event gets a sound (Lucas 2027-01-01): hero hurt/death,
level-up, potion, equip/swap, UI open/close/denied/confirm, save, quest,
map open/close/pin/unpin/zoom/discovery, door/chest/teleport, crit/miss/
shield-break, boss phase, pet/mount, buy/sell/upgrade/enchant/cook/eat,
well drink, splash step. Plus amb_water_loop / amb_rain_loop (proximity)."""
import numpy as np, wave, subprocess, os
SR=44100; OUT=os.path.join(os.path.dirname(__file__),'..','game','assets','audio')
rng=np.random.default_rng(20270101)
def env(n,a=0.005,d=None):
    t=np.arange(n)/SR; e=np.exp(-t/(d or max(n/SR/3,0.05))); e[:int(a*SR)]*=np.linspace(0,1,int(a*SR)); return e
def tone(f,dur,slide=1.0,partials=(1,0.5,0.25),decay=None):
    n=int(dur*SR); t=np.arange(n)/SR; fr=f*(1+(slide-1)*t/dur); ph=2*np.pi*np.cumsum(fr)/SR
    y=sum(p*np.sin(ph*(i+1)) for i,p in enumerate(partials)); return y*env(n,d=decay)
def noise(dur,lp=0.2,decay=None):
    n=int(dur*SR); x=rng.standard_normal(n); y=np.zeros(n); s=0
    for i in range(n): s+=lp*(x[i]-s); y[i]=s
    return y*env(n,d=decay)*3
def mix(*parts):
    n=max(len(p) for p in parts); y=np.zeros(n)
    for p in parts: y[:len(p)]+=p
    return y
def seq(notes,step=0.09,dur=0.5,partials=(1,0.4,0.15)):
    y=np.zeros(int((step*len(notes)+dur)*SR))
    for i,f in enumerate(notes):
        s=tone(f,dur,partials=partials); o=int(i*step*SR); y[o:o+len(s)]+=s
    return y
def save(name,y,peak=0.8):
    y=y/(np.max(np.abs(y))+1e-9)*peak; y[:200]*=np.linspace(0,1,200); y[-2000:]*=np.linspace(1,0,2000)
    p=os.path.join(OUT,f'sfx_{name}.wav')
    with wave.open(p,'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((np.clip(y,-1,1)*32767).astype('<i2').tobytes())
    print(name, round(len(y)/SR,2))
S={
 'hero_hurt':mix(tone(160,0.25,0.6,(1,0.7,0.4)),noise(0.15,0.4)),
 'hero_death':mix(seq([220,174,146,110],0.22,1.2),noise(1.4,0.05,0.5)),
 'level_up':seq([293,370,440,587,740],0.1,0.8),
 'potion_drink':mix(noise(0.5,0.08,0.2),tone(500,0.5,1.6,(1,0.2))),
 'equip':mix(tone(880,0.2,1.0,(1,0.6,0.3,0.15)),noise(0.08,0.6)),
 'weapon_swap':mix(noise(0.18,0.7),tone(660,0.18,1.3,(1,0.5))),
 'ui_open':tone(520,0.18,1.4,(1,0.3)),
 'ui_close':tone(520,0.18,0.7,(1,0.3)),
 'ui_back':tone(440,0.15,0.75,(1,0.3)),
 'ui_denied':mix(tone(140,0.25,0.9,(1,0.8,0.5)),tone(147,0.25,0.9,(1,0.8))),
 'ui_confirm':seq([523,784],0.08,0.4),
 'save_done':seq([392,523,659],0.09,0.6),
 'quest_accept':seq([330,440,554],0.1,0.7),
 'dialogue_open':tone(392,0.2,1.2,(1,0.35)),
 'pause_open':tone(330,0.2,0.8,(1,0.3)),
 'pause_close':tone(330,0.2,1.25,(1,0.3)),
 'map_open':mix(noise(0.35,0.15,0.15),tone(440,0.35,1.2,(1,0.25))),
 'map_close':mix(noise(0.3,0.15,0.12),tone(440,0.3,0.8,(1,0.25))),
 'map_pin':mix(tone(1175,0.25,1.0,(1,0.5,0.2)),noise(0.05,0.8)),
 'map_unpin':tone(880,0.2,0.6,(1,0.4)),
 'map_zoom':noise(0.3,0.3,0.12),
 'discovery':seq([440,554,659,880],0.11,0.9),
 'door_open':mix(noise(0.7,0.06,0.3),tone(90,0.7,1.2,(1,0.6))),
 'door_locked':mix(tone(220,0.2,0.9,(1,0.7,0.4)),noise(0.1,0.5)),
 'chest_open':mix(noise(0.4,0.1,0.2),seq([659,880,1175],0.08,0.6)),
 'teleport':mix(tone(220,0.8,4.0,(1,0.4,0.2)),noise(0.8,0.2,0.3)),
 'shrine_light':seq([262,392,523,784],0.14,1.2),
 'crit':mix(tone(1568,0.3,0.7,(1,0.6,0.3)),noise(0.12,0.8)),
 'miss':noise(0.2,0.6,0.07),
 'shield_break':mix(noise(0.4,0.9,0.12),tone(1047,0.4,0.5,(1,0.7,0.4,0.2))),
 'boss_phase':mix(tone(73,1.0,1.5,(1,0.8,0.5)),noise(1.0,0.08,0.4),seq([146,220,293],0.15,0.8)),
 'pet_summon':seq([587,740,880],0.08,0.5),
 'mount':mix(noise(0.5,0.2,0.2),tone(196,0.5,1.3,(1,0.5))),
 'buy':seq([988,1319],0.07,0.35,(1,0.6,0.3)),
 'sell':seq([1319,988],0.07,0.35,(1,0.6,0.3)),
 'upgrade':mix(seq([440,554,659,880],0.09,0.7),noise(0.2,0.5)),
 'enchant':mix(tone(880,0.7,1.8,(1,0.4,0.2)),noise(0.7,0.1,0.25)),
 'cook':noise(0.6,0.5,0.25),
 'eat':mix(noise(0.35,0.3,0.12),tone(300,0.3,0.7,(1,0.3))),
 'well_drink':mix(noise(0.7,0.07,0.25),tone(600,0.6,0.6,(1,0.2))),
 'splash_step':noise(0.25,0.25,0.08),
 'gather_done':seq([523,659],0.08,0.4),
 'error':tone(185,0.3,0.85,(1,0.7,0.4)),
}
for k,v in S.items(): save(k,v)
# water + rain proximity loops (stereo, seamless periodic noise)
def loop(name,lp,mod_hz,peak_rms=0.12):
    n=20*SR; x=rng.standard_normal(n); X=np.fft.rfft(x); f=np.fft.rfftfreq(n,1/SR)
    X*=1/(1+(f/(lp*800))**2); y=np.fft.irfft(X,n)
    t=np.arange(n)/SR; y*=0.75+0.25*np.sin(2*np.pi*mod_hz*t)
    y2=np.roll(y,n//3); st=np.stack([y,y2],1); st*=peak_rms/(np.sqrt(np.mean(st**2))+1e-9)
    raw='/tmp/'+name+'.raw'; st.astype('<f4').tofile(raw)
    subprocess.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(SR),'-ac','2','-i',raw,'-c:a','libvorbis','-q:a','4',os.path.join(OUT,name+'.ogg')],check=True)
    print(name,'loop 20s')
loop('amb_water_loop',0.6,0.13); loop('amb_rain_loop',2.5,0.07,0.10)

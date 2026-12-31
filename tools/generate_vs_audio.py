#!/usr/bin/env python3
"""Beyond the Veil - Vertical Slice audio. Original synthesis, no samples.
Nour + Yassine. 44.1kHz 16-bit WAV SFX mono; stereo OGG music loop."""
import numpy as np, os, subprocess
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

SR = 44100
OUT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/audio")
rng = np.random.default_rng(20261229)

def t(dur): return np.arange(int(SR*dur))/SR
def env(n, a=0.005, d=None):
    e = np.ones(n); na = max(1,int(SR*a)); e[:na] = np.linspace(0,1,na)
    if d: nd = max(1,int(SR*d)); e[-nd:] *= np.linspace(1,0,nd)
    return e
def decay(n, tau): return np.exp(-np.arange(n)/(SR*tau))
def lp(x, fc, order=2):
    return sosfilt(butter(order, fc, btype='low', fs=SR, output='sos'), x)
def hp(x, fc, order=2):
    return sosfilt(butter(order, fc, btype='high', fs=SR, output='sos'), x)
def bp(x, lo, hi, order=2):
    return sosfilt(butter(order, [lo,hi], btype='band', fs=SR, output='sos'), x)
def noise(dur): return rng.standard_normal(int(SR*dur))

def pluck(freq, dur=0.6, bright=1.0):
    """Oud-ish pluck: decaying harmonics, slight pitch settle."""
    x = t(dur); y = np.zeros_like(x)
    for k in range(1, 9):
        amp = bright/(k**1.6)
        y += amp*np.sin(2*np.pi*freq*k*x + 0.3*np.sin(2*np.pi*3*x)*np.exp(-x*8)/k)
    y *= decay(len(x), 0.16) * env(len(x), 0.002, 0.05)
    return lp(y, 5200)

def ney(freq, dur=1.0, vib=5.0):
    x = t(dur)
    f = freq*(1 + 0.006*np.sin(2*np.pi*vib*x)*np.minimum(1, x*3))
    ph = 2*np.pi*np.cumsum(f)/SR
    y = np.sin(ph) + 0.35*np.sin(2*ph) + 0.12*np.sin(3*ph)
    breath = bp(noise(dur), freq*1.6, freq*3.2) * 0.10
    e = env(len(x), 0.09, 0.18)
    return (y*0.8 + breath) * e

def bell(freq, dur=1.2, tau=0.35):
    x = t(dur); y = np.zeros_like(x)
    for ratio, amp in [(1,1),(2.02,0.55),(2.74,0.35),(3.76,0.22),(5.4,0.10)]:
        y += amp*np.sin(2*np.pi*freq*ratio*x)*decay(len(x), tau/(1+ratio*0.35))
    return y*env(len(x), 0.002, 0.08)

def drum(dur=0.35, f0=95, f1=48, snap=0.25):
    x = t(dur)
    f = f1 + (f0-f1)*np.exp(-x*22)
    y = np.sin(2*np.pi*np.cumsum(f)/SR)*decay(len(x), 0.11)
    y += hp(noise(dur), 1800)*snap*decay(len(x), 0.018)
    return y*env(len(x), 0.001, 0.04)

def tek(dur=0.16):
    x = t(dur)
    y = bp(noise(dur), 900, 3400)*decay(len(x), 0.03)
    y += np.sin(2*np.pi*320*x)*0.35*decay(len(x), 0.025)
    return y*env(len(x), 0.001, 0.03)

def boom(dur=1.2, f0=70):
    x = t(dur)
    f = 34 + (f0-34)*np.exp(-x*5)
    y = np.sin(2*np.pi*np.cumsum(f)/SR)*decay(len(x), 0.42)
    y += lp(noise(dur), 260)*0.55*decay(len(x), 0.30)
    return y*env(len(x), 0.004, 0.12)

def coin(freq=2637, dur=0.35):
    x = t(dur)
    y = (np.sin(2*np.pi*freq*x) + 0.6*np.sin(2*np.pi*freq*1.5*x)
         + 0.3*np.sin(2*np.pi*freq*2.76*x)) * decay(len(x), 0.07)
    return y*env(len(x), 0.001, 0.04)

def add(buf, sig, at, gain=1.0, wrap=False):
    i = int(SR*at); n = len(sig)
    if wrap:
        idx = (i + np.arange(n)) % len(buf)
        if buf.ndim == 2:
            buf[idx, 0] += sig*gain; buf[idx, 1] += sig*gain
        else:
            buf[idx] += sig*gain
    else:
        j = min(len(buf), i+n)
        if j > i: buf[i:j] += sig[:j-i]*gain
    return buf

def norm(x, peak=0.89):
    m = np.max(np.abs(x)) or 1.0
    return x*(peak/m)

def save_wav(name, x, peak=0.89):
    x = norm(np.asarray(x, dtype=np.float64), peak)
    wavfile.write(os.path.join(OUT, name), SR, (x*32767).astype(np.int16))
    print(name, f"{len(x)/SR:.2f}s peak={np.max(np.abs(x)):.2f} rms={np.sqrt(np.mean(x**2)):.3f}")

# ---------- Boss tension music loop (32s stereo, seamless wrap) ----------
def boss_music():
    dur = 32.0; n = int(SR*dur)
    L = np.zeros(n); R = np.zeros(n); x = t(dur)
    # D hijaz-ish: D Eb F# G A Bb C
    D2, A1, D3 = 2350/32, 55.0, 4700/32  # quantized: integer cycles per 32s loop
    drone = (np.sin(2*np.pi*D2*x)*0.30 + np.sin(2*np.pi*A1*x)*0.22
             + np.sin(2*np.pi*D3*x)*0.10) * (0.85+0.15*np.sin(2*np.pi*x/8))
    L += drone; R += drone*0.96
    # slow dissonant pad swell (Eb against D) every 8s
    for s in range(4):
        seg = ney(155.56, 3.6, vib=3.5)*0.16  # Eb3
        for buf, g in [(L,1.0),(R,0.8)]:
            idx = (int(SR*(s*8+4.5)) + np.arange(len(seg))) % n
            buf[idx] += seg*g
    # frame drum: 120bpm eighth = 0.25s; pattern dum . tek dum . tek tek . (wahda-ish, driving)
    pat = [1,0,2,1, 0,2,2,0]  # 1=dum 2=tek per eighth, 2s bar
    for bar in range(16):
        inten = 0.75 + 0.25*((bar//4)%2)  # breathe every 4 bars
        for i, p in enumerate(pat):
            at = bar*2 + i*0.25
            if p == 1:
                s = drum(0.4, 100, 50, 0.30)*0.85*inten
                for buf, g in [(L,1.0),(R,0.92)]:
                    idx=(int(SR*at)+np.arange(len(s)))%n; buf[idx]+=s*g
            elif p == 2:
                s = tek()*0.55*inten
                for buf, g in [(L,0.85),(R,1.0)]:
                    idx=(int(SR*at)+np.arange(len(s)))%n; buf[idx]+=s*g
        # extra dum pickup in last bar of each 4
        if bar % 4 == 3:
            s = drum(0.4, 110, 52, 0.35)*0.9
            for buf in (L,R):
                idx=(int(SR*(bar*2+1.75))+np.arange(len(s)))%n; buf[idx]+=s
    # oud ostinato (eighths, D hijaz), sparse bars alternating
    scale = [293.66, 311.13, 369.99, 392.0, 440.0, 466.16, 523.25, 587.33]  # D4..D5
    seq = [0,0,2,0, 3,2,1,0, 0,0,2,4, 3,2,1,0]
    for bar in range(16):
        if bar % 4 == 3: continue  # drum break
        for i in range(8):
            note = scale[seq[(bar*8+i) % 16] % len(scale)]
            s = pluck(note, 0.42, bright=0.9)*0.34
            at = bar*2 + i*0.25
            pan = 0.75 + 0.25*np.sin(i*1.3)
            idx=(int(SR*at)+np.arange(len(s)))%n
            L[idx] += s*pan; R[idx] += s*(1.55-pan)*0.8
    # ney phrases, bars 2-3 and 10-11 (sparse, tense)
    for start, notes in [(4.0,[587.33,523.25,466.16]), (20.0,[440.0,466.16,587.33])]:
        at = start
        for f in notes:
            s = ney(f, 1.25)*0.20
            idx=(int(SR*at)+np.arange(len(s)))%n
            L[idx]+=s*0.9; R[idx]+=s
            at += 1.33
    # heartbeat sub pulse under drum breaks
    for bar in [3,7,11,15]:
        for k in range(4):
            s = drum(0.5, 62, 36, 0.05)*0.8
            idx=(int(SR*(bar*2+k*0.5))+np.arange(len(s)))%n
            L[idx]+=s; R[idx]+=s
    st = np.stack([L,R], axis=1)
    st = norm(st, 0.78)
    wav = "/tmp/mus_boss_loop.wav"
    wavfile.write(wav, SR, (st*32767).astype(np.int16))
    ogg = os.path.join(OUT, "mus_boss_loop.ogg")
    subprocess.run(["ffmpeg","-y","-v","error","-i",wav,"-c:a","libvorbis","-q:a","5",ogg], check=True)
    seam = float(np.max(np.abs(st[0]-st[-1])))
    print(f"mus_boss_loop.ogg {dur:.1f}s peak={np.max(np.abs(st)):.2f} "
          f"rms={np.sqrt(np.mean(st**2)):.3f} seam_jump={seam:.4f}")

# ---------- SFX ----------
def boss_intro():
    buf = np.zeros(int(SR*2.6))
    add(buf, boom(1.6, 78), 0.0, 1.0)
    add(buf, drum(0.5,110,50,0.4), 0.0, 0.9)
    add(buf, drum(0.5,110,50,0.4), 0.55, 0.9)
    add(buf, drum(0.6,120,48,0.45), 1.10, 1.0)
    # dissonant ney cluster D + Eb
    add(buf, ney(293.66, 1.7, vib=6), 0.35, 0.30)
    add(buf, ney(311.13, 1.7, vib=6.4), 0.35, 0.26)
    add(buf, bell(146.83, 2.0, tau=0.6), 1.10, 0.55)
    # riser noise
    r = bp(noise(1.1), 400, 3800) * np.linspace(0,1,int(SR*1.1))**2 * 0.35
    add(buf, r, 0.0, 1.0)
    save_wav("sfx_boss_intro.wav", buf, 0.92)

def shard_pickup():
    buf = np.zeros(int(SR*2.0))
    notes = [293.66, 440.0, 587.33, 880.0, 1174.66]  # D A D A D rising
    for i, f in enumerate(notes):
        add(buf, pluck(f, 0.9, bright=1.1), i*0.13, 0.55)
        add(buf, bell(f*2, 1.2, tau=0.4), i*0.13, 0.18)
    add(buf, ney(587.33, 1.2), 0.55, 0.16)
    add(buf, bell(293.66, 1.6, tau=0.7), 0.65, 0.35)
    sh = hp(noise(0.8), 6000)*decay(int(SR*0.8), 0.25)*0.10
    add(buf, sh, 0.5, 1.0)
    save_wav("sfx_shard_pickup.wav", buf, 0.90)

def shrine_rest():
    buf = np.zeros(int(SR*2.2))
    add(buf, bell(587.33, 1.8, tau=0.65), 0.0, 0.5)
    add(buf, bell(880.0, 1.8, tau=0.55), 0.28, 0.38)
    add(buf, ney(293.66, 1.6, vib=4), 0.15, 0.18)
    add(buf, pluck(146.83, 1.0), 0.0, 0.35)
    w = lp(noise(2.2), 500)*0.05*env(len(buf), 0.4, 0.6)
    buf += w
    save_wav("sfx_shrine_rest.wav", buf, 0.82)

def bank_board():
    # bank deposit: coins into chest + lid thud
    buf = np.zeros(int(SR*0.9))
    for i, f in enumerate([2637, 3136, 2349, 3520, 2794]):
        add(buf, coin(f, 0.3), 0.05+i*0.07, 0.5)
    add(buf, drum(0.35, 80, 44, 0.15), 0.42, 0.7)
    save_wav("sfx_bank_deposit.wav", buf, 0.85)
    # bank withdraw: lid open creak-ish + fewer coins
    buf = np.zeros(int(SR*0.9))
    cr = bp(noise(0.35), 300, 900)*np.linspace(0.2,1,int(SR*0.35))*0.4
    add(buf, cr, 0.0, 1.0)
    for i, f in enumerate([2349, 2637, 3136]):
        add(buf, coin(f, 0.3), 0.38+i*0.09, 0.5)
    save_wav("sfx_bank_withdraw.wav", buf, 0.82)
    # board open: paper/parchment swish + pin tap
    buf = np.zeros(int(SR*0.6))
    p = bp(noise(0.45), 1200, 6000)*env(int(SR*0.45), 0.05, 0.25)*0.7
    add(buf, p, 0.0, 1.0)
    add(buf, tek(0.12), 0.42, 0.6)
    save_wav("sfx_board_open.wav", buf, 0.75)
    # board accept: stamp thud + confirm pluck
    buf = np.zeros(int(SR*0.8))
    add(buf, drum(0.3, 90, 46, 0.35), 0.0, 0.95)
    add(buf, pluck(440.0, 0.6), 0.12, 0.55)
    add(buf, pluck(587.33, 0.6), 0.24, 0.55)
    save_wav("sfx_board_accept.wav", buf, 0.85)
    # board complete: small fanfare
    buf = np.zeros(int(SR*1.2))
    for i, f in enumerate([440.0, 587.33, 880.0]):
        add(buf, pluck(f, 0.8), i*0.12, 0.55)
    for i, f in enumerate([2637, 3136]):
        add(buf, coin(f, 0.35), 0.4+i*0.1, 0.35)
    save_wav("sfx_board_complete.wav", buf, 0.87)

def fishing():
    # cast: whoosh + plop
    buf = np.zeros(int(SR*0.9))
    w = bp(noise(0.45), 500, 3000)*env(int(SR*0.45), 0.08, 0.2)*0.6
    add(buf, w, 0.0, 1.0)
    x = t(0.35); f = 420*np.exp(-x*14)+140
    plop = np.sin(2*np.pi*np.cumsum(f)/SR)*decay(len(x),0.06)
    add(buf, plop, 0.48, 0.8)
    add(buf, lp(noise(0.3), 1400)*decay(int(SR*0.3),0.08)*0.5, 0.48, 1.0)
    save_wav("sfx_fishing_cast.wav", buf, 0.82)
    # splash (bite / struggle)
    buf = np.zeros(int(SR*0.7))
    s = bp(noise(0.55), 700, 5200)*env(int(SR*0.55),0.02,0.3)
    s *= (0.7+0.3*np.sin(2*np.pi*13*t(0.55)))
    add(buf, s, 0.0, 1.0)
    add(buf, lp(noise(0.5), 900)*decay(int(SR*0.5),0.15)*0.6, 0.0, 1.0)
    save_wav("sfx_fishing_splash.wav", buf, 0.85)
    # catch: splash + happy pluck arpeggio
    buf = np.zeros(int(SR*1.1))
    s = bp(noise(0.4), 700, 5200)*env(int(SR*0.4),0.02,0.25)
    add(buf, s, 0.0, 0.9)
    for i, f in enumerate([392.0, 523.25, 659.25]):
        add(buf, pluck(f, 0.6), 0.18+i*0.11, 0.55)
    save_wav("sfx_fishing_catch.wav", buf, 0.87)

def merchant_npc():
    buf = np.zeros(int(SR*0.7))
    for i, f in enumerate([3136, 2637, 3520, 2794]):
        add(buf, coin(f, 0.32), i*0.08, 0.55)
    save_wav("sfx_merchant_coin.wav", buf, 0.85)
    # NPC dialogue blips: 3 voices (low elder / bright trader / soft fisher)
    for name, f0, dur, gain in [("sfx_npc_blip_low.wav",196,0.14,0.6),
                                ("sfx_npc_blip_bright.wav",392,0.11,0.55),
                                ("sfx_npc_blip_soft.wav",294,0.16,0.5)]:
        x = t(dur)
        f = f0*(1+0.18*np.sin(np.pi*x/dur))  # pitch arc, speech-like
        y = np.sin(2*np.pi*np.cumsum(f)/SR)+0.4*np.sin(4*np.pi*np.cumsum(f)/SR)
        y = lp(y, 2400)*env(len(x), 0.01, dur*0.55)
        save_wav(name, y, gain)

def region_title():
    buf = np.zeros(int(SR*1.8))
    add(buf, drum(0.5, 85, 46, 0.2), 0.0, 0.75)
    add(buf, ney(440.0, 1.4, vib=4.5), 0.08, 0.26)
    add(buf, ney(587.33, 1.3, vib=4.5), 0.38, 0.22)
    add(buf, bell(293.66, 1.6, tau=0.6), 0.08, 0.30)
    add(buf, pluck(146.83, 1.0), 0.0, 0.4)
    save_wav("sfx_region_title.wav", buf, 0.84)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    boss_music(); boss_intro(); shard_pickup(); shrine_rest()
    bank_board(); fishing(); merchant_npc(); region_title()
    print("done")

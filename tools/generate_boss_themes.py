#!/usr/bin/env python3
"""Beyond the Veil - unique procedural boss music themes (Nour, audio sub 2).

Original synthesis, no samples. Deterministic: fixed per-boss seed, re-running
reproduces byte-identical OGGs (verified by sha256 in BOSS-THEMES.md).

One loop per story boss (+ Bridge Keeper), replacing the single shared
mus_boss_loop.ogg that world_regions.gd currently pitch-shifts per region.
Files: game/assets/audio/mus_boss_<region>_loop.ogg
  stereo 44.1kHz Vorbis q5, peak 0.78 (matches generate_region_audio.py),
  ~32s (bar count scaled to tempo/metre), seamless loop (wrap-around events, cycle-quantized drones,
  circular echo taps, crossfaded noise texture).

Each theme transforms a shared 4-note "seal motif" (degrees 0-2-1-3 of its
own scale) so the set coheres, while tempo / metre / scale / lead voice /
percussion / texture are distinct per boss. No game code is touched;
integration notes live in BOSS-THEMES.md.

Usage: python3 tools/generate_boss_themes.py [region ...]   (default: all)
"""
import hashlib, os, struct, subprocess, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

SR = 44100
OUT = os.path.expanduser("~/workspace/graphic-design-office/game/assets/audio")
TARGET_SEC = 32.0  # bars per boss derived from tempo/metre

# ---------------------------------------------------------------- primitives
def t(d): return np.arange(int(SR * d)) / SR
def env(n, a=0.005, d=None):
    e = np.ones(n); na = max(1, int(SR * a)); e[:na] = np.linspace(0, 1, na)
    if d:
        nd = max(1, int(SR * d)); e[-nd:] *= np.linspace(1, 0, nd)
    return e
def decay(n, tau): return np.exp(-np.arange(n) / (SR * tau))
def lp(x, fc, o=2): return sosfilt(butter(o, fc, btype='low', fs=SR, output='sos'), x)
def hp(x, fc, o=2): return sosfilt(butter(o, fc, btype='high', fs=SR, output='sos'), x)
def bp(x, lo, hi, o=2): return sosfilt(butter(o, [lo, hi], btype='band', fs=SR, output='sos'), x)

class Voice:
    """Per-boss deterministic noise source."""
    def __init__(self, seed): self.rng = np.random.default_rng(seed)
    def noise(self, d): return self.rng.standard_normal(int(SR * d))

    def pluck(self, f, dur=0.7, bright=1.0, bend=0.0):
        x = t(dur); y = np.zeros_like(x)
        fr = f * (1 + bend * (1 - np.exp(-x * 6)))          # pitch settle / dive
        ph = 2 * np.pi * np.cumsum(fr) / SR
        for k in range(1, 9):
            y += bright / k**1.6 * np.sin(k * ph)
        return lp(y * decay(len(x), 0.17) * env(len(x), 0.002, 0.05), 5200)

    def ney(self, f, dur=1.2, vib=5.0):
        x = t(dur)
        fr = f * (1 + 0.006 * np.sin(2 * np.pi * vib * x) * np.minimum(1, x * 3))
        ph = 2 * np.pi * np.cumsum(fr) / SR
        y = np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.12 * np.sin(3 * ph)
        return (y * 0.8 + bp(self.noise(dur), f * 1.6, f * 3.2) * 0.10) * env(len(x), 0.09, 0.18)

    def bell(self, f, dur=1.6, tau=0.5):
        x = t(dur); y = np.zeros_like(x)
        for r, a in [(1, 1), (2.02, .55), (2.74, .35), (3.76, .22), (5.4, .10)]:
            y += a * np.sin(2 * np.pi * f * r * x) * decay(len(x), tau / (1 + r * 0.35))
        return y * env(len(x), 0.002, 0.08)

    def anvil(self, f=1240.0, dur=0.5):
        x = t(dur); y = np.zeros_like(x)
        for r, a in [(1, 1), (1.51, .7), (2.09, .5), (2.94, .32), (4.2, .18)]:
            y += a * np.sin(2 * np.pi * f * r * x) * decay(len(x), 0.09 / (1 + r * 0.2))
        y += hp(self.noise(dur), 3000) * 0.25 * decay(len(x), 0.012)
        return y * env(len(x), 0.001, 0.03)

    def chain(self, dur=0.22):
        x = t(dur); y = np.zeros_like(x)
        for f in (2100, 3170, 4390, 5870):
            y += 0.4 * np.sin(2 * np.pi * f * x + self.rng.uniform(0, 6.28)) * decay(len(x), 0.03)
        y += hp(self.noise(dur), 4200) * 0.5 * decay(len(x), 0.035)
        return y * env(len(x), 0.001, 0.02)

    def drum(self, dur=0.4, f0=100, f1=48, snap=0.25):
        x = t(dur); f = f1 + (f0 - f1) * np.exp(-x * 22)
        y = np.sin(2 * np.pi * np.cumsum(f) / SR) * decay(len(x), 0.11)
        y += hp(self.noise(dur), 1800) * snap * decay(len(x), 0.018)
        return y * env(len(x), 0.001, 0.04)

    def tek(self, dur=0.16, f=320):
        x = t(dur)
        y = bp(self.noise(dur), 900, 3400) * decay(len(x), 0.03)
        y += np.sin(2 * np.pi * f * x) * 0.35 * decay(len(x), 0.025)
        return y * env(len(x), 0.001, 0.03)

    def boom(self, dur=1.4, f0=70):
        x = t(dur); f = 34 + (f0 - 34) * np.exp(-x * 5)
        y = np.sin(2 * np.pi * np.cumsum(f) / SR) * decay(len(x), 0.42)
        y += lp(self.noise(dur), 260) * 0.55 * decay(len(x), 0.30)
        return y * env(len(x), 0.004, 0.12)

    def sonar(self, f, dur=1.8):
        x = t(dur)
        y = np.sin(2 * np.pi * f * x) * decay(len(x), 0.55)
        y += 0.3 * np.sin(2 * np.pi * f * 2.76 * x) * decay(len(x), 0.2)
        return y * env(len(x), 0.004, 0.1)

    def bubble(self, dur=0.18):
        x = t(dur); f = 300 + 700 * (x / dur) ** 1.5
        return np.sin(2 * np.pi * np.cumsum(f) / SR) * decay(len(x), 0.05) * env(len(x), 0.003, 0.03)

    def scratch(self, dur=0.09):   # quill / contract pen
        return bp(self.noise(dur), 2400, 6200) * decay(int(SR * dur), 0.02) * env(int(SR * dur), 0.002, 0.02)

    def creak(self, dur=1.1, f0=70, f1=46):
        x = t(dur); f = f0 + (f1 - f0) * x / dur
        ph = 2 * np.pi * np.cumsum(f) / SR
        y = np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.28 * np.sin(3.01 * ph)
        return lp(y, 420) * np.sin(np.pi * x / dur) ** 1.5

    def crackle(self, dur=0.05):
        return hp(self.noise(dur), 2600) * decay(int(SR * dur), 0.008) * env(int(SR * dur), 0.001, 0.01)

def wrap_add(L, R, sig, at, gl=1.0, gr=1.0):
    n = len(L); idx = (int(SR * at) + np.arange(len(sig))) % n
    L[idx] += sig * gl; R[idx] += sig * gr

def circ_echo(st, delay, fb=0.32, taps=4):
    """Circular echo: tails wrap into the head, so the loop stays seamless."""
    out = st.copy(); n = len(st); g = fb
    for k in range(1, taps + 1):
        out += np.roll(st, int(SR * delay * k) % n, axis=0) * g
        g *= fb
    return out

# ---------------------------------------------------------------- boss specs
# scale = semitone offsets; motif = seal motif degrees transformed per boss.
BOSSES = {
 "valley": dict(  # حارس الجسر Bridge Keeper — chains, anchors, crossing
   seed=20270111, root=146.83, bpm=112, beats=4, scale=[0, 3, 5, 7, 10, 12],
   lead="anvil_lead", ost="pluck", diss=1, drum_pat="D..tD..tD..tD.tt",
   motif=[0, 2, 1, 3], tex=("chain", 0.16), echo=0.27),
 "forest": dict(  # نسّاج الظلّ Weaver of Shadow — 7/8 loom, alternating pan
   seed=20270112, root=146.83, bpm=96, beats=3.5, scale=[0, 2, 3, 7, 8, 12],
   lead="pluck", ost="loom", diss=1, drum_pat="D..t..tD..t..t",
   motif=[3, 2, 1, 0], tex=("leaf", 0.10), echo=0.31),
 "marsh": dict(   # الغوّاص the Diver — 6/8, sonar bell, pitch dives, bubbles
   seed=20270113, root=130.81, bpm=72, beats=3, scale=[0, 3, 5, 7, 10, 12],
   lead="sonar", ost="dive_pluck", diss=0, drum_pat="D.....t.....",
   motif=[0, 2, 1, 3], tex=("bubble", 0.22), echo=0.42),
 "desert": dict(  # المارِد the Marid — hijaz, driving frame drum
   seed=20270114, root=146.83, bpm=132, beats=4, scale=[0, 1, 4, 5, 7, 8, 11, 12],
   lead="ney", ost="pluck", diss=1, drum_pat="D.t.D.ttD.t.D.tt",
   motif=[0, 2, 1, 3], tex=("wind", 0.07), echo=0.23),
 "heights": dict( # البنّاء the Builder — anvil hammer 3+3+2, cold bells
   seed=20270115, root=164.81, bpm=84, beats=4, scale=[0, 2, 3, 7, 9, 12],
   lead="bell", ost="anvil", diss=0, drum_pat="D.......D.......",
   motif=[0, 3, 2, 1], tex=("clink", 0.12), echo=0.36),
 "ruins": dict(   # كاتب العهد Scribe of the Covenant — tritone, quill ticks
   seed=20270116, root=138.59, bpm=100, beats=4, scale=[0, 3, 6, 7, 10, 12],
   lead="bell", ost="scratch_pluck", diss=6, drum_pat="D...t...D...t.t.",
   motif=[0, 2, 1, 3], tex=("scratch", 0.30), echo=0.30),
 "throne": dict(  # الملك السابع Seventh King — 7/4, seven seats, ney over void
   seed=20270117, root=110.0, bpm=66, beats=7, scale=[0, 1, 4, 6, 8, 12],
   lead="ney", ost="sparse_pluck", diss=1, drum_pat="D.....t......",
   motif=[0, 1, 2, 3, 2, 1, 0], tex=("void", 0.08), echo=0.45),
 "waste": dict(   # قلب الجذر Rootheart — heartbeat, root creaks, embers
   seed=20270118, root=98.0, bpm=58, beats=4, scale=[0, 3, 7, 10, 12],
   lead="pluck", ost="sparse_pluck", diss=6, drum_pat="D.D.....D.D.....",
   motif=[0, 2, 1, 0], tex=("crackle", 0.26), echo=0.52),
}

def render(region, cfg):
    v = Voice(cfg["seed"])
    beat = 60.0 / cfg["bpm"]; bar = beat * cfg["beats"]
    bars = max(4, round(TARGET_SEC / bar / 2) * 2); dur = bar * bars
    n = int(SR * dur); x = t(dur); L = np.zeros(n); R = np.zeros(n)
    root = cfg["root"]
    def q(f): return round(f * dur) / dur            # integer cycles = seamless
    def note(deg, octv=1):
        semis = cfg["scale"][deg % len(cfg["scale"])] + 12 * (deg // len(cfg["scale"]))
        return root * octv * 2 ** (semis / 12)

    # drone: root + fifth, slow swell whose period divides the loop
    drone = (np.sin(2 * np.pi * q(root / 2) * x) * 0.30
             + np.sin(2 * np.pi * q(root * 0.75) * x) * 0.15
             + np.sin(2 * np.pi * q(root) * x) * 0.09) \
            * (0.85 + 0.15 * np.sin(2 * np.pi * x / (dur / 4)))
    if cfg["diss"]:
        fd = root * 2 ** (cfg["diss"] / 12)
        drone += np.sin(2 * np.pi * q(fd) * x) * 0.06 * (0.5 + 0.5 * np.sin(2 * np.pi * x / (dur / 2)))
    L += drone; R += drone * 0.96

    # bass pulse on bar starts (heartbeat double-thump for waste via drum_pat)
    for b in range(bars):
        s = v.drum(0.5, 88, 40, 0.12) * 0.55
        wrap_add(L, R, s, b * bar, 1, 1)

    # ostinato: 8th-note grid (7 per bar in 7/8 forest), pattern per boss
    steps_per_bar = int(round(cfg["beats"] * 2))
    step = bar / steps_per_bar
    ost_seq = [0, 0, 2, 0, 1, 0, 3, 2, 0, 0, 2, 0, 4, 3, 2, 1]
    for i in range(bars * steps_per_bar):
        at = i * step; deg = ost_seq[i % len(ost_seq)]
        kind = cfg["ost"]
        if kind == "loom":            # weaver: thread thrown left/right
            s = v.pluck(note(deg, 2), 0.55, bright=0.8) * 0.30
            wrap_add(L, R, s, at, 1.25 if i % 2 == 0 else 0.35,
                     0.35 if i % 2 == 0 else 1.25)
        elif kind == "anvil":         # builder: hammer only on 3+3+2 accents
            if i % 8 in (0, 3, 6):
                s = v.anvil(880 * 2 ** (deg / 12), 0.45) * 0.20
                wrap_add(L, R, s, at, 0.9, 1.0)
            if i % 8 == 6:
                wrap_add(L, R, v.pluck(note(deg, 1), 0.6) * 0.22, at, 1, 0.9)
        elif kind == "dive_pluck":    # diver: notes sink as they sound
            if i % 2 == 0:
                s = v.pluck(note(deg, 2), 0.9, bright=0.6, bend=-0.06) * 0.28
                wrap_add(L, R, lp(s, 2400), at, 0.95, 1.0)
        elif kind == "scratch_pluck": # scribe: quill tick before each note
            if i % 2 == 0:
                wrap_add(L, R, v.scratch() * 0.16, at - 0.03, 0.8, 1.1)
                s = v.pluck(note(deg, 2), 0.5, bright=0.7) * 0.26
                wrap_add(L, R, s, at, 1.0, 0.9)
        elif kind == "sparse_pluck":  # throne / waste: rare, exposed
            if i % 8 in (0, 5):
                s = v.pluck(note(deg, 2), 1.1, bright=0.75) * 0.30
                pan = 0.7 + 0.3 * np.sin(i * 1.3)
                wrap_add(L, R, s, at, pan, 1.4 - pan)
        else:                         # valley / desert: driving pluck
            s = v.pluck(note(deg, 2), 0.5, bright=1.0) * 0.30
            pan = 0.8 + 0.25 * np.sin(i * 0.9)
            wrap_add(L, R, s, at, pan, 1.6 - pan)

    # lead: seal motif at 1/4 and 1/2 of loop, two statements (2nd octave-up / varied)
    motif = cfg["motif"]
    for stmt, start_bar in enumerate((bars // 4, bars // 2)):
        for j, deg in enumerate(motif):
            at = start_bar * bar + j * beat * 2
            f = note(deg, 2 if stmt == 0 else 4) if cfg["lead"] != "sonar" else note(deg, 2)
            if cfg["lead"] == "ney":
                s = v.ney(f, min(2.2, bar * 1.1)) * 0.30
            elif cfg["lead"] == "bell":
                s = v.bell(f, 2.0, tau=0.6) * 0.34
            elif cfg["lead"] == "sonar":
                s = v.sonar(f, 2.4) * 0.42
            elif cfg["lead"] == "anvil_lead":
                wrap_add(L, R, v.anvil(f * 2, 0.7) * 0.16, at, 0.95, 1.0)
                s = v.pluck(f, 0.9) * 0.34
            else:
                s = v.pluck(f, 1.0, bright=1.1) * 0.38
            wrap_add(L, R, s, at, 0.95, 1.0)

    # percussion pattern over 2 bars, 16th grid scaled to metre
    pat = cfg["drum_pat"]; pat_steps = len(pat)
    pstep = (bar * 2) / pat_steps
    for rep in range(bars // 2):
        for i, c in enumerate(pat):
            at = rep * bar * 2 + i * pstep
            if c == 'D':
                wrap_add(L, R, v.drum(0.42, 102, 47, 0.3) * 0.85, at, 1, 0.92)
            elif c == 't':
                wrap_add(L, R, v.tek() * 0.5, at, 0.85, 1)

    # texture layer (deterministic scatter, wraps around the loop)
    tex, dens = cfg["tex"]
    count = int(dur * dens * 2)
    for _ in range(count):
        at = v.rng.uniform(0, dur); pan = v.rng.uniform(0.4, 1.3)
        if tex == "chain":   s = v.chain() * 0.20
        elif tex == "bubble": s = v.bubble() * 0.22
        elif tex == "clink": s = v.anvil(v.rng.uniform(1800, 3200), 0.3) * 0.07
        elif tex == "scratch": s = v.scratch() * 0.13
        elif tex == "crackle": s = v.crackle() * 0.16
        elif tex == "leaf":  s = bp(v.noise(0.5), 600, 2400) * decay(int(SR*0.5), 0.14) * 0.10
        elif tex == "wind":  s = bp(v.noise(1.2), 400, 1100) * np.sin(np.pi * t(1.2) / 1.2) * 0.10
        elif tex == "void":  s = v.ney(root * 4, 1.6, vib=3.5) * 0.05
        else:                s = v.crackle() * 0.1
        wrap_add(L, R, s, at, pan, 1.7 - pan)
    if region == "waste":  # root creaks under the heartbeat
        for b in (1, 3, 5, 7):
            wrap_add(L, R, v.creak(1.3, 76, 44) * 0.5, b * bar, 0.9, 1.0)
    if region == "throne":  # seven seats: one toll per beat, first bar only
        for i in range(7):
            wrap_add(L, R, v.bell(note(i % len(cfg["scale"]), 2), 1.8, tau=0.5) * 0.16,
                     i * beat, 0.6 + i * 0.1, 1.3 - i * 0.1)

    st = np.stack([L, R], axis=1)
    st = circ_echo(st, cfg["echo"])
    st = np.tanh(st * 1.15) / np.tanh(1.15)          # gentle glue, no clipping
    peak = np.max(np.abs(st)) or 1
    rms = float(np.sqrt(np.mean(st ** 2))) or 1
    st *= min(0.78 / peak, 0.16 / rms)  # RMS-match region music, peak-capped
    return st, dur


_OGG_CRC = []
for _i in range(256):
    _r = _i << 24
    for _ in range(8):
        _r = ((_r << 1) ^ 0x04c11db7) & 0xffffffff if _r & 0x80000000 else (_r << 1) & 0xffffffff
    _OGG_CRC.append(_r)
def fix_ogg_serial(path, serial=0x42545601):
    """ffmpeg/libvorbis writes a random stream serial; pin it (+ page CRCs)
    so re-runs are byte-identical."""
    data = bytearray(open(path, "rb").read()); pos = 0
    while True:
        i = data.find(b"OggS", pos)
        if i < 0: break
        nseg = data[i + 26]; hlen = 27 + nseg
        plen = sum(data[i + 27:i + hlen]); page = data[i:i + hlen + plen]
        struct.pack_into("<I", page, 14, serial)
        struct.pack_into("<I", page, 22, 0)
        crc = 0
        for b in page: crc = ((crc << 8) & 0xffffffff) ^ _OGG_CRC[((crc >> 24) ^ b) & 0xff]
        struct.pack_into("<I", page, 22, crc)
        data[i:i + hlen + plen] = page; pos = i + hlen + plen
    open(path, "wb").write(data)

def save(region, st, dur):
    name = f"mus_boss_{region}_loop"
    wav = f"/tmp/{name}.wav"
    wavfile.write(wav, SR, (st * 32767).astype(np.int16))
    out = os.path.join(OUT, name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", wav,
                    "-c:a", "libvorbis", "-q:a", "5", out], check=True)
    fix_ogg_serial(out)
    seam = np.max(np.abs(st[0] - st[-1]))
    rms = float(np.sqrt(np.mean(st ** 2)))
    sha = hashlib.sha256(open(out, "rb").read()).hexdigest()[:16]
    print(f"{name}.ogg {dur:.1f}s {os.path.getsize(out)//1024}KB "
          f"peak={np.max(np.abs(st)):.2f} rms={rms:.3f} seam={seam:.4f} sha256={sha}")
    return out

if __name__ == "__main__":
    wanted = sys.argv[1:] or list(BOSSES)
    for region in wanted:
        st, dur = render(region, BOSSES[region])
        save(region, st, dur)

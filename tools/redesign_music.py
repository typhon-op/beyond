#!/usr/bin/env python3
"""Beyond the Veil - full music redesign (Nour sub 2, Lucas order 2027-01-01).

Original compositions, no samples. Every piece is editable note data below
(PIECES): root, mode, tempo, metre, chord progression (scale degrees, one
chord per 2 bars), motif + answer phrases [(beat, degree, beats)], an
eighth-note ostinato pattern (chord-relative degrees, None = rest) and a
16th-note frame-drum pattern per bar (D=dum t=tek k=jingle S=slap .=rest).
Change one note, re-run one piece:  python3 tools/redesign_music.py [name ...]

Synthesis (all original, deterministic fixed seeds): oud-like double-course
pluck, bronze bells (inharmonic partials), bowed low strings, flame pads
(detuned partials + breath noise), frame drum (membrane modes + jingles).
Layered stems (pad / low strings / ostinato / lead / bells / drums / texture)
are rendered separately, given circular echo + circular-convolution hall
reverb (tails wrap, so loops are seamless), then mastered to an RMS target
with a peak cap. A3 (2027-01-02): 8 sections, ~90s+: intro -> motif -> answer -> peak ->
QUIET GAP (pad/strings/texture only) -> second section (inverted motif) ->
answer -> peak return. Exploration tracks also rest between plays in-game
(world_regions a3 gap); boss tracks loop seamlessly.

Scope: ONLY game/assets/audio/mus_*.ogg (9 region/hub loops, 8 boss themes,
1 shared boss fallback). No game code, no sfx_/amb_ files.
Honesty: the agent cannot hear; numbers are measured, Lucas/phone is verdict.
"""
import hashlib, os, struct, subprocess, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "audio")
VORBIS_Q = "3"

MINOR  = [0, 2, 3, 5, 7, 8, 10]
DORIAN = [0, 2, 3, 5, 7, 9, 10]
PHRYG  = [0, 1, 3, 5, 7, 8, 10]
HIJAZ  = [0, 1, 4, 5, 7, 8, 11]
RUIN   = [0, 2, 3, 6, 7, 9, 10]   # minor with raised 4th: tritone colour
PENTA  = [0, 3, 5, 7, 10]

# motif/answer: (beat in phrase, scale degree, length in beats)
# prog: chord-root scale degrees, one chord per 2 bars, cycled.
# ost: chord-relative degrees per eighth note. drums: 16ths per bar.
PIECES = {
 # ------------------------------------------------------------- regions
 "hub": dict(kind="region", root=50, scale=DORIAN, bpm=80, beats=4, bars=16,
   prog=[0, 5, 3, 4, 0, 5, 2, 4], lead="oud", inten=0.45, tex=("ember", 500, 2400, 0.05),
   motif=[(0,4,1.5),(1.5,3,.5),(2,2,1),(3,4,1),(4,7,2),(6,5,1),(7,4,1),
          (8,3,1.5),(9.5,2,.5),(10,1,1),(11,2,1),(12,0,3)],
   answer=[(0,2,1),(1,4,1),(2,5,1.5),(3.5,4,.5),(4,3,2),(6,2,1),(7,1,1),
           (8,2,1),(9,3,1),(10,4,2),(12,2,1),(13,0,3)],
   ost=[0,2,4,2,7,4,2,1], drums="D.....t...t....."),
 "valley": dict(kind="region", root=50, scale=MINOR, bpm=84, beats=4, bars=16,
   prog=[0, 6, 5, 4, 0, 6, 3, 4], lead="oud", inten=0.55, tex=("wind", 300, 1000, 0.07),
   motif=[(0,0,1),(1,2,.5),(1.5,3,.5),(2,2,1.5),(4,4,2),(6,3,1),(7,2,1),
          (8,1,1),(9,2,1),(10,0,2),(12,-1,1),(13,0,3)],
   answer=[(0,4,1),(1,3,.5),(1.5,2,.5),(2,3,2),(4,2,1),(5,1,1),(6,2,2),
           (8,0,1),(9,-1,1),(10,0,2),(12,2,1),(13,0,3)],
   ost=[0,0,2,0,4,2,1,2], drums="D..t..t.D..t..t."),
 "forest": dict(kind="region", root=53, scale=PHRYG, bpm=92, beats=3, bars=24,
   prog=[0, 1, 5, 4, 0, 1, 3, 4], lead="oud", inten=0.5, tex=("leaf", 700, 2800, 0.06),
   motif=[(0,7,1),(1,5,.5),(1.5,4,.5),(2,3,1),(3,4,1),(4,2,2),(6,3,1),
          (7,1,1),(8,0,1.5),(9.5,1,.5),(10,2,1),(11,0,2)],
   answer=[(0,3,1),(1,4,1),(2,5,1),(3,4,1.5),(4.5,3,.5),(5,2,1),(6,1,2),
           (8,2,1),(9,3,1),(10,1,1),(11,0,2)],
   ost=[0,2,4,2,1,2], drums="D..t..t..t.."),
 "marsh": dict(kind="region", root=48, scale=MINOR, bpm=70, beats=3, bars=20,
   prog=[0, 3, 5, 4, 0, 3, 6, 4], lead="bell", inten=0.4, tex=("water", 350, 1200, 0.07),
   motif=[(0,0,2),(2,2,1),(3,3,2),(5,2,1),(6,4,3),(9,3,1),(10,2,2),(12,1,1),(13,0,2)],
   answer=[(0,4,2),(2,3,1),(3,2,2),(5,3,1),(6,1,3),(9,2,1),(10,0,2),(12,-1,1),(13,0,2)],
   ost=[0,None,2,None,4,2], drums="D.....t....."),
 "desert": dict(kind="region", root=50, scale=HIJAZ, bpm=96, beats=4, bars=20,
   prog=[0, 6, 3, 4, 0, 5, 3, 4], lead="oud", inten=0.7, tex=("wind", 400, 1600, 0.08),
   motif=[(0,0,.5),(0.5,1,.5),(1,2,1),(2,3,1),(3,2,.5),(3.5,1,.5),(4,0,2),
          (6,4,1),(7,3,1),(8,2,1.5),(9.5,1,.5),(10,0,1),(11,-1,1),(12,0,3)],
   answer=[(0,4,1),(1,3,.5),(1.5,2,.5),(2,1,1),(3,2,1),(4,3,2),(6,2,1),
           (7,1,1),(8,0,1),(9,1,1),(10,2,2),(12,0,3)],
   ost=[0,2,1,2,4,2,1,0], drums="D.t.D.ttD.t.D.tt"),
 "heights": dict(kind="region", root=52, scale=DORIAN, bpm=76, beats=4, bars=16,
   prog=[0, 4, 5, 3, 0, 4, 2, 4], lead="bell", inten=0.42, tex=("wind", 600, 2400, 0.06),
   motif=[(0,7,2),(2,5,1),(3,4,1),(4,3,2),(6,4,1),(7,2,1),(8,3,2),
          (10,1,1),(11,2,1),(12,0,3)],
   answer=[(0,4,2),(2,3,1),(3,2,1),(4,4,2),(6,5,1),(7,4,1),(8,3,1),
           (9,2,1),(10,1,2),(12,0,3)],
   ost=[0,None,4,None,2,None,4,2], drums="D.......t......."),
 "ruins": dict(kind="region", root=49, scale=RUIN, bpm=80, beats=4, bars=16,
   prog=[0, 3, 6, 4, 0, 3, 5, 4], lead="bell", inten=0.5, tex=("ember", 900, 3600, 0.05),
   motif=[(0,0,1),(1,3,1),(2,2,2),(4,4,1),(5,3,1),(6,6,2),(8,4,1),
          (9,3,1),(10,2,2),(12,1,1),(13,0,3)],
   answer=[(0,4,1),(1,6,1),(2,4,2),(4,3,1),(5,2,1),(6,3,2),(8,1,1),
           (9,2,1),(10,0,2),(12,-1,1),(13,0,3)],
   ost=[0,2,None,3,2,None,1,2], drums="D...t...D...t.t."),
 "throne": dict(kind="region", root=45, scale=HIJAZ, bpm=66, beats=7, bars=8,
   prog=[0, 3, 6, 4], lead="oud", inten=0.55, tex=("void", 120, 600, 0.08),
   motif=[(0,0,2),(2,1,1),(3,2,2),(5,3,2),(7,4,2),(9,3,1),(10,2,1),(11,1,1),(12,0,2)],
   answer=[(0,4,2),(2,3,1),(3,2,2),(5,1,2),(7,2,2),(9,1,1),(10,0,1),(11,-1,1),(12,0,2)],
   ost=[0,None,2,None,4,None,2,None,1,None,2,None,0,None],
   drums="D.....t.....t..............."),
 "waste": dict(kind="region", root=43, scale=MINOR, bpm=58, beats=4, bars=12,
   prog=[0, 5, 3, 4, 0, 6], lead="oud", inten=0.38, tex=("ember", 600, 3000, 0.06),
   motif=[(0,0,2),(2,2,1),(3,1,1),(4,3,2),(6,2,2),(8,1,1),(9,0,3)],
   answer=[(0,3,2),(2,2,1),(3,4,1),(4,3,2),(6,1,2),(8,2,1),(9,0,3)],
   ost=[0,None,None,2,None,None,1,None], drums="D.D.....D......."),
 # --------------------------------------------------------------- bosses
 # Boss motif = its region motif transformed (inverted / driven / expanded),
 # so the boss quotes the land it rules. Lead/percussion identity per boss.
 "boss_valley": dict(kind="boss", root=50, scale=MINOR, bpm=100, beats=4, bars=20,
   prog=[0, 0, 6, 4, 0, 0, 3, 4], lead="oud", inten=0.9, tex=("chain", 1800, 6000, 0.05),
   motif=[(0,0,.5),(.5,0,.5),(1,2,.5),(1.5,3,.5),(2,2,1),(3,1,1),(4,4,1.5),
          (5.5,3,.5),(6,2,1),(7,1,1),(8,0,1),(9,-1,1),(10,0,2),(12,7,1),(13,4,1),(14,0,2)],
   answer=[(0,7,1),(1,4,.5),(1.5,3,.5),(2,2,1),(3,3,1),(4,1,1),(5,2,1),(6,0,2),
           (8,2,1),(9,3,1),(10,4,2),(12,2,1),(13,1,1),(14,0,2)],
   ost=[0,0,2,0,1,0,3,2], drums="D..tD..tD..tD.tt"),
 "boss_forest": dict(kind="boss", root=53, scale=PHRYG, bpm=96, beats=3.5, bars=24,  # A3: clears 90s
   prog=[0, 1, 0, 4, 5, 1, 3, 4], lead="oud", inten=0.85, tex=("leaf", 700, 3000, 0.06),
   motif=[(0,0,1),(1,1,.5),(1.5,2,.5),(2,3,1),(3,2,1),(4,4,1.5),(5.5,3,.5),
          (6,2,1),(7,1,1),(8,0,1),(9,1,1),(10,2,2),(12,0,2)],
   answer=[(0,4,1),(1,3,.5),(1.5,2,.5),(2,1,1),(3,2,1),(4,0,1.5),(5.5,1,.5),
           (6,2,1),(7,3,1),(8,4,2),(10,2,1),(11,0,2)],
   ost=[0,2,1,2,4,2,1], drums="D..t..tD..t..t"),
 "boss_marsh": dict(kind="boss", root=48, scale=MINOR, bpm=72, beats=3, bars=20,
   prog=[0, 3, 0, 4, 5, 3, 6, 4], lead="bell", inten=0.8, tex=("water", 300, 1100, 0.08),
   motif=[(0,7,2),(2,4,1),(3,3,2),(5,2,1),(6,1,2),(8,2,1),(9,0,3),(12,-1,1),(13,0,2)],
   answer=[(0,0,1),(1,2,1),(2,3,1),(3,4,2),(5,3,1),(6,2,2),(8,1,1),(9,0,3),(12,2,1),(13,0,2)],
   ost=[0,2,None,4,2,None], drums="D.....t..t.."),
 "boss_desert": dict(kind="boss", root=50, scale=HIJAZ, bpm=120, beats=4, bars=24,
   prog=[0, 0, 6, 4, 0, 5, 3, 4], lead="oud", inten=1.0, tex=("wind", 500, 2000, 0.07),
   motif=[(0,0,.5),(.5,1,.5),(1,2,.5),(1.5,3,.5),(2,2,1),(3,1,1),(4,4,1),
          (5,3,.5),(5.5,2,.5),(6,1,1),(7,0,1),(8,7,1),(9,4,1),(10,3,1),(11,2,1),(12,0,3)],
   answer=[(0,4,.5),(.5,3,.5),(1,2,1),(2,1,1),(3,2,1),(4,3,1.5),(5.5,2,.5),
           (6,1,1),(7,0,1),(8,1,1),(9,2,1),(10,3,2),(12,0,3)],
   ost=[0,2,1,2,4,3,2,1], drums="D.t.D.ttD.t.D.tt"),
 "boss_heights": dict(kind="boss", root=52, scale=DORIAN, bpm=84, beats=4, bars=16,
   prog=[0, 4, 0, 3, 5, 4, 2, 4], lead="bell", inten=0.85, tex=("chain", 2000, 6500, 0.05),
   motif=[(0,0,1),(1,4,1),(2,3,2),(4,7,1),(5,5,1),(6,4,2),(8,3,1),
          (9,2,1),(10,4,2),(12,2,1),(13,0,3)],
   answer=[(0,7,1),(1,5,1),(2,4,2),(4,3,1),(5,2,1),(6,3,2),(8,1,1),
           (9,2,1),(10,0,2),(12,-1,1),(13,0,3)],
   ost=[0,None,None,2,None,None,4,None], drums="D.....S...D....."),
 "boss_ruins": dict(kind="boss", root=49, scale=RUIN, bpm=100, beats=4, bars=20,
   prog=[0, 3, 0, 6, 4, 3, 5, 4], lead="bell", inten=0.88, tex=("ember", 2400, 6200, 0.05),
   motif=[(0,0,.5),(.5,3,.5),(1,2,1),(2,6,1),(3,4,1),(4,3,1.5),(5.5,2,.5),
          (6,1,1),(7,2,1),(8,0,1),(9,3,1),(10,2,2),(12,1,1),(13,0,3)],
   answer=[(0,6,1),(1,4,.5),(1.5,3,.5),(2,2,1),(3,3,1),(4,1,2),(6,2,1),
           (7,0,1),(8,3,1),(9,2,1),(10,1,2),(12,0,3)],
   ost=[0,3,2,None,1,2,None,3], drums="D...t.t.D...t.t."),
 "boss_throne": dict(kind="boss", root=45, scale=HIJAZ, bpm=66, beats=7, bars=8,
   prog=[0, 6, 3, 4], lead="oud", inten=0.92, tex=("void", 100, 550, 0.09),
   motif=[(0,0,1),(1,1,1),(2,2,1),(3,3,1),(4,4,1),(5,3,1),(6,2,1),
          (7,1,1),(8,0,2),(10,-1,1),(11,0,3)],
   answer=[(0,7,2),(2,4,1),(3,3,1),(4,2,2),(6,3,1),(7,1,1),(8,2,2),(10,1,1),(11,0,3)],
   ost=[0,None,2,None,4,None,3,None,2,None,1,None,0,None],
   drums="D.....t.....t..............."),
 "boss_waste": dict(kind="boss", root=43, scale=MINOR, bpm=58, beats=4, bars=12,
   prog=[0, 5, 0, 4, 3, 4], lead="oud", inten=0.82, tex=("ember", 500, 2800, 0.07),
   motif=[(0,0,2),(2,1,1),(3,2,1),(4,3,2),(6,6,2),(8,4,1),(9,3,1),(10,2,2)],
   answer=[(0,6,2),(2,4,1),(3,3,1),(4,2,2),(6,1,2),(8,2,1),(9,0,3)],
   ost=[0,None,2,None,1,None,None,2], drums="D.D.....D.D....."),
 "boss": dict(kind="boss", root=50, scale=MINOR, bpm=104, beats=4, bars=20,
   prog=[0, 5, 3, 4, 0, 6, 5, 4], lead="oud", inten=0.95, tex=("ember", 700, 3200, 0.06),
   motif=[(0,0,1),(1,2,.5),(1.5,1,.5),(2,3,1.5),(4,4,1),(5,3,1),(6,2,2),
          (8,1,1),(9,2,1),(10,0,2),(12,7,1),(13,4,1),(14,0,2)],
   answer=[(0,4,1),(1,3,.5),(1.5,2,.5),(2,1,1),(3,2,1),(4,0,2),(6,-1,1),
           (7,0,1),(8,2,1),(9,3,1),(10,4,2),(12,2,1),(13,0,3)],
   ost=[0,0,2,0,4,0,3,2], drums="D..tD.ttD..tD.tt"),
}

def midi_hz(m): return 440.0 * 2 ** ((m - 69) / 12)
def tt(d): return np.arange(int(SR * d)) / SR
def decay(n, tau): return np.exp(-np.arange(n) / (SR * tau))
def env(n, a=0.005, r=None):
    e = np.ones(n); na = max(1, int(SR * a)); e[:na] = np.linspace(0, 1, na) ** 1.5
    if r:
        nr = max(1, int(SR * r)); e[-nr:] *= np.linspace(1, 0, nr) ** 1.5
    return e
def lp(x, fc, o=2): return sosfilt(butter(o, fc, btype='low', fs=SR, output='sos'), x)
def hp(x, fc, o=2): return sosfilt(butter(o, fc, btype='high', fs=SR, output='sos'), x)

class Voice:
    """Deterministic synthesis voices with a per-piece render cache."""
    def __init__(self, seed):
        self.rng = np.random.default_rng(seed); self.cache = {}
    def noise(self, d): return self.rng.standard_normal(int(SR * d))
    def cached(self, key, make):
        if key not in self.cache: self.cache[key] = make()
        return self.cache[key]

    def pluck(self, midi, dur=1.2, variant=0, bright=1.0):
        """Oud-like: double course (detuned pair), pick transient, body ring."""
        def make():
            f = midi_hz(midi); x = tt(dur); y = np.zeros_like(x)
            for det in (-4, 4):  # cents, double strings
                fd = f * 2 ** (det / 1200)
                for k in range(1, 13):
                    amp = bright / k ** 1.65 * np.exp(-k * f / 9000)
                    y += amp * np.sin(2 * np.pi * fd * k * x + 0.3 * np.sin(k))
                    # faster decay for upper partials: baked via second term
                    y -= amp * 0.55 * np.sin(2 * np.pi * fd * k * x) * (1 - decay(len(x), 0.55 / (1 + k * 0.55)))
            y *= decay(len(x), 0.42)
            body = np.sin(2 * np.pi * 172 * x) * decay(len(x), 0.18) * 0.10 * np.exp(-abs(f - 300) / 500)
            pick = hp(self.noise(dur), 2600) * decay(len(x), 0.012) * 0.16
            return lp(y + body + pick, 6400) * env(len(x), 0.002, 0.06) * 0.34
        return self.cached(("pluck", midi, round(dur, 2), variant, bright), make)

    def bell(self, midi, dur=2.6):
        """Bronze bell: hum + inharmonic partials, long bronze decay."""
        def make():
            f = midi_hz(midi); x = tt(dur); y = np.zeros_like(x)
            for r, a, tau in [(0.5, .45, 1.5), (1, 1, 1.1), (2.02, .55, .7),
                              (2.74, .34, .5), (3.76, .2, .34), (5.4, .1, .2), (7.9, .05, .12)]:
                y += a * np.sin(2 * np.pi * f * r * x) * decay(len(x), tau)
            y += hp(self.noise(dur), 3400) * decay(len(x), 0.01) * 0.10
            return y * env(len(x), 0.002, 0.1) * 0.42
        return self.cached(("bell", midi, round(dur, 2)), make)

    def strings(self, midi, dur=3.0):
        """Bowed low strings: detuned saw pair, vibrato, bow breath."""
        def make():
            f = midi_hz(midi); x = tt(dur); y = np.zeros_like(x)
            vib = 1 + 0.004 * np.sin(2 * np.pi * 4.8 * x) * np.minimum(1, x / 1.2)
            for det in (-6, 6):
                ph = 2 * np.pi * np.cumsum(f * 2 ** (det / 1200) * vib) / SR
                for k in range(1, 17):
                    y += np.sin(k * ph) / k * np.exp(-k * f / 3200)
            bow = lp(self.noise(dur), 1800) * 0.05
            return (lp(y, 2600) + bow) * env(len(x), min(0.45, dur * 0.22), min(0.5, dur * 0.25)) * 0.30
        return self.cached(("strings", midi, round(dur, 2)), make)

    def pad(self, midi, dur=6.0):
        """Flame pad: triple-detuned soft partials, slow flame flicker."""
        def make():
            f = midi_hz(midi); x = tt(dur); y = np.zeros_like(x)
            for det in (-8, 0, 8):
                fd = f * 2 ** (det / 1200)
                y += np.sin(2 * np.pi * fd * x)
                y += 0.32 * np.sin(2 * np.pi * fd * 2 * x)
                y += 0.13 * np.sin(2 * np.pi * fd * 3.01 * x)
            flicker = 0.86 + 0.14 * np.sin(2 * np.pi * 0.23 * x + f) * np.sin(2 * np.pi * 0.071 * x)
            breath = lp(self.noise(dur), 900) * 0.035
            return (y / 3 + breath) * 0.62 * flicker * env(len(x), min(1.4, dur * 0.3), min(1.4, dur * 0.3))
        return self.cached(("pad", midi, round(dur, 2)), make)

    def drum(self, kind, variant=0):
        def make():
            if kind == "D":      # dum: membrane modes, pitch drop
                d = 0.55; x = tt(d); y = np.zeros_like(x)
                f = 47 + 58 * np.exp(-x * 20)
                ph = 2 * np.pi * np.cumsum(f) / SR
                for r, a in [(1, 1), (1.59, .4), (2.14, .22), (2.65, .1)]:
                    y += a * np.sin(r * ph) * decay(len(x), 0.16 / r)
                y += hp(self.noise(d), 1500) * 0.20 * decay(len(x), 0.016)
                return y * env(len(x), 0.001, 0.05)
            if kind == "S":      # slap
                d = 0.3; x = tt(d)
                y = np.sin(2 * np.pi * np.cumsum(90 + 160 * np.exp(-x * 30)) / SR) * decay(len(x), 0.07)
                y += hp(self.noise(d), 2200) * 0.5 * decay(len(x), 0.02)
                return y * env(len(x), 0.001, 0.04)
            if kind == "k":      # jingle
                d = 0.28; x = tt(d); y = np.zeros_like(x)
                for f in (5230, 6890, 8410):
                    y += 0.3 * np.sin(2 * np.pi * f * x) * decay(len(x), 0.07)
                y += hp(self.noise(d), 6000) * 0.3 * decay(len(x), 0.04)
                return y * env(len(x), 0.001, 0.04)
            d = 0.2; x = tt(d)   # tek: rim
            y = np.sin(2 * np.pi * 340 * x) * 0.4 * decay(len(x), 0.03)
            y += hp(self.noise(d), 1800) * 0.55 * decay(len(x), 0.022)
            return y * env(len(x), 0.001, 0.03)
        return self.cached(("drum", kind, variant), make)

    def tick(self, kind):
        """Texture events: ember crackle / chain / bubble / leaf puff."""
        d = {"ember": 0.06, "chain": 0.24, "water": 0.3, "leaf": 0.6}.get(kind, 0.4)
        x = tt(d)
        if kind == "chain":
            y = sum(0.35 * np.sin(2 * np.pi * f * x + self.rng.uniform(0, 6.28))
                    * decay(len(x), 0.04) for f in (2100, 3170, 4390, 5870))
            y += hp(self.noise(d), 4200) * 0.4 * decay(len(x), 0.04)
        elif kind == "water":
            f = 260 + 620 * (x / d) ** 1.5
            y = np.sin(2 * np.pi * np.cumsum(f) / SR) * decay(len(x), 0.07)
        elif kind == "leaf":
            y = lp(hp(self.noise(d), 700), 3000) * np.sin(np.pi * x / d) ** 2
        else:
            y = hp(self.noise(d), 2600) * decay(len(x), 0.01)
        return y * env(len(x), 0.002, 0.03)

def wrap_add(stem, sig, at, pan=0.0, gain=1.0):
    """Add signal at time `at` (seconds) wrapping around the loop end.
    pan -1..1 equal-power."""
    n = len(stem); idx = (int(round(SR * at)) + np.arange(len(sig))) % n
    gl = np.sqrt((1 - pan) / 2) * 1.414; gr = np.sqrt((1 + pan) / 2) * 1.414
    stem[idx, 0] += sig * gl * gain; stem[idx, 1] += sig * gr * gain

def circ_echo(st, delay, fb=0.3, taps=4):
    out = st.copy(); n = len(st); g = fb
    for k in range(1, taps + 1):
        out += np.roll(st, int(SR * delay * k) % n, axis=0) * g; g *= fb
    return out

def circ_reverb(st, rng, seconds=2.9, decay_tau=0.85):
    """Stereo hall via circular FFT convolution: tail wraps = seamless."""
    n = len(st); m = int(SR * seconds); wet = np.zeros_like(st)
    ir = rng.standard_normal(m) * np.exp(-np.arange(m) / (SR * decay_tau))
    ir = lp(ir, 4200); ir[:int(SR * 0.012)] *= np.linspace(0, 1, int(SR * 0.012))
    ir /= (np.sqrt(np.sum(ir ** 2)) or 1)
    for ch in range(2):  # shared IR: coherent hall, mono-friendly, smaller OGG
        full = np.zeros(n); full[:m] = np.roll(ir, ch * 317)
        wet[:, ch] = np.fft.irfft(np.fft.rfft(st[:, ch]) * np.fft.rfft(full), n)
    return wet

def band_noise(rng, n, lo, hi, dur):
    """Full-loop stereo texture noise, FFT band-shaped (circular = seamless),
    slow swell whose period divides the loop."""
    out = np.zeros((n, 2)); freqs = np.fft.rfftfreq(n, 1 / SR)
    shape = np.exp(-0.5 * ((np.log2(np.maximum(freqs, 20)) - np.log2(np.sqrt(lo * hi)))
                            / max(0.4, np.log2(hi / lo) / 2)) ** 2)
    x = np.arange(n) / SR
    swell = 0.72 + 0.28 * np.sin(2 * np.pi * x / (dur / 4) + 1.3)
    common = np.fft.irfft(np.fft.rfft(rng.standard_normal(n)) * shape, n)
    common /= (np.sqrt(np.mean(common ** 2)) or 1)
    for ch in range(2):  # mostly-shared bed + a little decorrelation
        spec = np.fft.rfft(rng.standard_normal(n)) * shape
        y = np.fft.irfft(spec, n); y /= (np.sqrt(np.mean(y ** 2)) or 1)
        out[:, ch] = (0.8 * common + 0.45 * y) * swell
    return out

def render(name, cfg):
    seed = 20270101 + sum((i + 1) * ord(c) for i, c in enumerate(name)) * 7919
    v = Voice(seed); rng = np.random.default_rng(seed + 1)
    beat = 60.0 / cfg["bpm"]; bar = beat * cfg["beats"]; bars = cfg["bars"] * 2  # A3: 90s+
    dur = bar * bars; n = int(round(SR * dur))
    scale, root = cfg["scale"], cfg["root"]
    def deg_midi(d, octv=0):
        return root + scale[d % len(scale)] + 12 * (d // len(scale)) + 12 * octv
    assert len(cfg["drums"]) == int(cfg["beats"] * 4), (name, "drums")
    assert len(cfg["ost"]) == int(cfg["beats"] * 2), (name, "ost")
    stems = {k: np.zeros((n, 2)) for k in
             ("pad", "strings", "ost", "lead", "bells", "drums", "tex")}
    section = bars // 8
    def sec_of(b): return min(7, b // section)
    def lvl_of(b): return (0, 1, 2, 3, 0, 1, 2, 3)[sec_of(b)]  # sec4 = quiet gap
    def chord_deg(b): return cfg["prog"][(b // 2) % len(cfg["prog"])]
    inten = cfg["inten"]

    # --- flame pad + low strings: one chord per 2 bars, crossfaded (wrap) ---
    for b in range(0, bars, 2):
        d = chord_deg(b); span = bar * 2; at = b * bar
        for j, off in enumerate((0, 2, 4)):
            wrap_add(stems["pad"], v.pad(deg_midi(d + off, 1), span + 2.4),
                     at - 1.2, pan=(-0.35, 0.0, 0.35)[j], gain=0.20)
        if lvl_of(b) >= 2:  # added colour tone in answer/peak
            wrap_add(stems["pad"], v.pad(deg_midi(d + 6, 1), span + 2.4),
                     at - 1.2, pan=0.15, gain=0.09)
        wrap_add(stems["strings"], v.strings(deg_midi(d, -1), span + 0.8),
                 at - 0.4, pan=-0.08, gain=0.34)
        wrap_add(stems["strings"], v.strings(deg_midi(d + 4, -1), span + 0.8),
                 at - 0.4, pan=0.1, gain=0.16)
    # cello counterline: chord third/fifth per bar from the answer on
    for b in range(bars):
        if lvl_of(b) < 2: continue
        d = chord_deg(b) + (2 if b % 2 == 0 else 4)
        wrap_add(stems["strings"], v.strings(deg_midi(d, 0), bar + 0.6),
                 b * bar - 0.3, pan=0.22, gain=0.20)

    # --- oud ostinato: eighth notes, density/gain by section ---
    steps = int(cfg["beats"] * 2)
    for b in range(bars):
        s = lvl_of(b); d = chord_deg(b)
        if sec_of(b) == 4: continue  # A3 quiet gap
        for i, off in enumerate(cfg["ost"]):
            if off is None: continue
            if s == 0 and i % 2 == 1 and inten < 0.8: continue
            at = b * bar + i * beat / 2 + rng.uniform(-0.004, 0.004)
            vel = (0.16 + 0.10 * s / 3) * (1.15 if i == 0 else 0.85 + 0.3 * rng.random())
            pan = 0.38 * np.sin(i * 1.7 + b)
            wrap_add(stems["ost"], v.pluck(deg_midi(d + off, 2), 0.85, i % 3),
                     at, pan=pan, gain=vel * (0.7 + 0.5 * inten))
            if s == 3 and i % 4 == 2:  # peak sparkle octave
                wrap_add(stems["ost"], v.pluck(deg_midi(d + off, 3), 0.6, i % 3, 0.8),
                         at, pan=-pan, gain=vel * 0.35)

    # --- lead phrases: motif / answer / peak (octave up + bell doubling) ---
    def phrase(notes, start_bar, octv, gain, bell_double=False):
        for pos, deg, length in notes:
            at = start_bar * bar + pos * beat
            midi = deg_midi(deg, 1 + octv)
            jit = rng.uniform(-0.006, 0.006)
            if cfg["lead"] == "bell":
                wrap_add(stems["lead"], v.bell(midi + 12, 2.8), at + jit,
                         pan=0.05, gain=gain * 0.85)
            else:
                if length >= 1:  # oud grace-note ornament
                    wrap_add(stems["lead"], v.pluck(deg_midi(deg + 1, 1 + octv), 0.4, 1, 0.8),
                             at - beat * 0.12 + jit, pan=-0.12, gain=gain * 0.35)
                wrap_add(stems["lead"], v.pluck(midi, 1.5, int(pos) % 3),
                         at + jit, pan=0.05, gain=gain)
                if length >= 2:  # oud tremolo on long notes
                    k = 1
                    while k * 0.5 < length:
                        wrap_add(stems["lead"], v.pluck(midi, 0.7, k % 3, 0.85),
                                 at + k * beat * 0.5, pan=0.1, gain=gain * 0.38 * 0.8 ** k)
                        k += 1
            if bell_double:
                wrap_add(stems["bells"], v.bell(midi + 12, 3.0), at, pan=-0.2,
                         gain=gain * 0.4)
    phrase(cfg["motif"], section, 0, 0.62)
    phrase(cfg["answer"], section * 2, 0, 0.66)
    phrase(cfg["motif"], section * 3, 1, 0.72, bell_double=True)
    # A3 second section: inverted motif (new theme, same scale), answer, peak
    inv = [(pos, 4 - deg, length) for pos, deg, length in cfg["motif"]]
    phrase(inv, section * 5, 0, 0.60)
    phrase(cfg["answer"], section * 6, 0, 0.66)
    phrase(cfg["motif"], section * 7, 1, 0.72, bell_double=True)
    # sparse bronze bells on chord tones (answer/peak bar starts)
    for b in range(bars):
        if lvl_of(b) >= 2 and b % 2 == 0:
            wrap_add(stems["bells"], v.bell(deg_midi(chord_deg(b), 2), 3.2),
                     b * bar, pan=-0.3 if b % 4 == 0 else 0.3, gain=0.20)
    if cfg["kind"] == "boss":  # entrance toll at loop head = boss identity
        wrap_add(stems["bells"], v.bell(deg_midi(cfg["motif"][0][1], 1), 3.4),
                 0, pan=0, gain=0.34)

    # --- frame drums: pattern per bar, filtered by section ---
    dsteps = int(cfg["beats"] * 4)
    for b in range(bars):
        s = lvl_of(b)
        if sec_of(b) == 4: continue  # A3 quiet gap: no drums
        for i, c in enumerate(cfg["drums"]):
            if c == ".": continue
            if s == 0 and not (c == "D" and i == 0): continue
            if s == 1 and c in "kt" and i % 2 == 1 and inten < 0.85: continue
            at = b * bar + i * beat / 4
            g = {"D": 0.62, "S": 0.4, "t": 0.34, "k": 0.2}[c]
            g *= (0.55 + 0.45 * s / 3) * (0.6 + 0.55 * inten)
            wrap_add(stems["drums"], v.drum(c, (b + i) % 3), at,
                     pan=0.12 if c == "t" else -0.05, gain=g)
        if s == 3:  # peak jingle offbeats
            for i in range(2, dsteps, 4):
                wrap_add(stems["drums"], v.drum("k", i % 3),
                         b * bar + i * beat / 4, pan=0.3, gain=0.13 * inten)

    # --- texture: band-noise bed + scattered material events ---
    tex_kind, lo, hi, tex_gain = cfg["tex"]
    stems["tex"] += band_noise(rng, n, lo, hi, dur) * tex_gain * 0.32
    if tex_kind in ("ember", "chain", "water", "leaf"):
        for _ in range(int(dur * (1.6 if tex_kind == "ember" else 0.8))):
            wrap_add(stems["tex"], v.tick(tex_kind), rng.uniform(0, dur),
                     pan=rng.uniform(-0.8, 0.8),
                     gain={"ember": 0.10, "chain": 0.16, "water": 0.14, "leaf": 0.12}[tex_kind])

    # --- stem processing: circular echo on lead/bells, hall reverb sends ---
    stems["lead"] = circ_echo(stems["lead"], beat * 0.75, 0.28)
    stems["bells"] = circ_echo(stems["bells"], beat * 1.5, 0.22)
    sends = {"pad": .4, "strings": .22, "ost": .18, "lead": .32,
             "bells": .45, "drums": .07, "tex": .3}
    dry = sum(stems.values())
    wet_in = sum(stems[k] * sends[k] for k in stems)
    mix = dry + circ_reverb(wet_in, rng) * 0.42
    # A3 quiet gap: section 4 drops to pad/strings/texture at low gain
    gap_gain = 0.42 if cfg["kind"] == "region" else 0.60
    env_g = np.ones(n); g0, g1 = int(4 * section * bar * SR), int(5 * section * bar * SR)
    env_g[g0:g1] = gap_gain; ramp = int(1.5 * SR)
    env_g[g0 - ramp:g0] = np.linspace(1, gap_gain, ramp)
    env_g[g1:g1 + ramp] = np.linspace(gap_gain, 1, ramp)
    mix = mix * env_g[:, None]

    # --- master: gentle glue, RMS target (boss hotter; game adds +1.5dB) ---
    mix = np.tanh(mix * 0.85) / np.tanh(0.85)
    target = 0.16 if cfg["kind"] == "boss" else (0.135 if name == "hub" else 0.145)
    rms = float(np.sqrt(np.mean(mix ** 2))) or 1
    peak = float(np.max(np.abs(mix))) or 1
    cap = 0.72 if cfg["kind"] == "boss" else 0.80  # boss: game adds +1.5dB
    mix *= min(target / rms, cap / peak)
    return mix, dur

_OGG_CRC = []
for _i in range(256):
    _r = _i << 24
    for _ in range(8):
        _r = ((_r << 1) ^ 0x04c11db7) & 0xffffffff if _r & 0x80000000 else (_r << 1) & 0xffffffff
    _OGG_CRC.append(_r)
def fix_ogg_serial(path, serial=0x42545602):
    """Pin ffmpeg's random Ogg stream serial (+ page CRCs): byte-identical reruns."""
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

def save(name, mix, dur):
    fname = f"mus_{name}_loop"
    wav = f"/tmp/{fname}.wav"
    wavfile.write(wav, SR, (np.clip(mix, -1, 1) * 32767).astype(np.int16))
    out = os.path.join(OUT, fname + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", wav,
                    "-c:a", "libvorbis", "-q:a", VORBIS_Q, out], check=True)
    fix_ogg_serial(out)
    seam = float(np.max(np.abs(mix[0] - mix[-1])))
    rms = float(np.sqrt(np.mean(mix ** 2)))
    sha = hashlib.sha256(open(out, "rb").read()).hexdigest()[:16]
    print(f"{fname}.ogg {dur:.1f}s {os.path.getsize(out)//1024}KB "
          f"peak={np.max(np.abs(mix)):.3f} rms={rms:.3f} seam={seam:.5f} sha256={sha}", flush=True)
    return out

if __name__ == "__main__":
    wanted = sys.argv[1:] or list(PIECES)
    unknown = [w for w in wanted if w not in PIECES]
    if unknown: sys.exit(f"unknown pieces {unknown}; known: {list(PIECES)}")
    total = 0
    for name in wanted:
        mix, dur = render(name, PIECES[name])
        total += os.path.getsize(save(name, mix, dur))
    print(f"TOTAL {len(wanted)} files {total/1e6:.2f}MB")

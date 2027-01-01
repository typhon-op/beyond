#!/usr/bin/env python3
"""Beyond the Veil — SFX redesign (Nour sub 1, 2027-01-01, Lucas order).

Regenerates every game/assets/audio/sfx_*.wav by ORIGINAL deterministic
synthesis (numpy/scipy only, no samples, no downloads). Scope: SFX one-shots
only — mus_* and amb_* are never touched. Same filenames, same durations
(frame counts) as the originals, so animation timing is unchanged.

Design (sfx-skill + agent-audio adaptations):
- Every sound is built in layers: attack (transient identity), body
  (world material), weight (low layer), tail (space/decay, generated reverb).
- World materials: ash, basalt, copper, bronze, black iron, incense,
  smokeless flame — modal inharmonic partial sets per metal/stone.
- Boss intro/defeat quote the 4-note seal motif (degrees 0-2-1-3, from
  BOSS-THEMES.md) in each boss's root/scale/voice; throne expands to 7 notes,
  forest inverts it. Variants live where filenames already allow them:
  8 elements x cast/nova, 7 regions x boss intro/defeat, 3 NPC blips.
- Long cinematic cues (boss, region title, shard, shrine) are stereo with a
  centred attack + decorrelated tail (phone-mono safe); short/repeated cues
  stay mono like the originals. 44.1 kHz 16-bit throughout (tome_saved was
  22.05 kHz, now normalised; duration unchanged).
- Deterministic: per-file seed from filename CRC32. Two runs byte-identical.

Honesty: nobody on the team can hear these. The tool measures peak/RMS/
clipping/clicks/DC; Lucas listening on his phone is the verdict.

Usage: python3 tools/redesign_sfx.py [--dry-run] [name-substring ...]
"""
import json
import os
import sys
import wave
import zlib

import numpy as np
from scipy import signal

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO = os.path.join(ROOT, "game", "assets", "audio")

# Exact original durations (seconds), audited 2027-01-01 before redesign.
DUR = {
    "bank_deposit": 0.729, "bank_withdraw": 0.856, "board_accept": 0.800,
    "board_complete": 1.024, "board_open": 0.532,
    "boss_defeat_desert": 2.600, "boss_defeat_forest": 2.600,
    "boss_defeat_heights": 2.600, "boss_defeat_marsh": 2.600,
    "boss_defeat_ruins": 2.600, "boss_defeat_throne": 2.600,
    "boss_defeat_waste": 2.600, "boss_intro": 2.600,
    "boss_intro_desert": 2.800, "boss_intro_forest": 2.800,
    "boss_intro_heights": 2.800, "boss_intro_marsh": 2.800,
    "boss_intro_ruins": 2.800, "boss_intro_throne": 2.800,
    "boss_intro_waste": 2.800,
    "cast_ash": 0.280, "cast_ember": 0.280, "cast_frost": 0.280,
    "cast_heat": 0.280, "cast_lightning": 0.280, "cast_poison": 0.280,
    "cast_shadow": 0.280, "cast_void": 0.280,
    "chop": 0.250, "craft": 0.700, "dodge": 0.310,
    "fishing_cast": 0.830, "fishing_catch": 0.994, "fishing_splash": 0.555,
    "heavy_strike": 1.000, "hit": 0.220, "merchant_coin": 0.553,
    "meter_full": 0.830, "mine": 0.400, "monster_death": 0.850,
    "nova_ash": 0.550, "nova_ember": 0.550, "nova_frost": 0.550,
    "nova_heat": 0.550, "nova_lightning": 0.550, "nova_poison": 0.550,
    "nova_shadow": 0.550, "nova_void": 0.550,
    "npc_blip_bright": 0.110, "npc_blip_low": 0.140, "npc_blip_soft": 0.160,
    "pickup": 0.350, "region_title": 1.684, "shard_pickup": 2.000,
    "shrine_rest": 2.079, "swing": 0.280, "tome_empty": 0.150,
    "tome_saved": 0.350, "ui_click": 0.080,
}
STEREO = {n for n in DUR if n.startswith("boss_")} | {
    "region_title", "shard_pickup", "shrine_rest"}

# ---------------------------------------------------------------- primitives
def rng_for(name):
    return np.random.default_rng(zlib.crc32(name.encode()) ^ 0xB17E)

def t_axis(dur):
    return np.arange(int(round(dur * SR))) / SR

def env_exp(n, attack=0.003, decay=None):
    """Fast attack, exponential decay (decay = time constant seconds)."""
    t = np.arange(n) / SR
    e = np.minimum(1.0, t / max(attack, 1e-4))
    if decay:
        e = e * np.exp(-t / decay)
    return e

def env_swell(n, peak_at=0.4, power=1.5):
    """Smooth rise-and-fall (whooshes, breath, flame)."""
    x = np.linspace(0, 1, n)
    return np.sin(np.pi * np.clip(x, 0, 1) ** (np.log(0.5) / np.log(max(peak_at, 0.05)))) ** power

def tone(dur, f0, f1=None, harmonics=((1, 1.0, None),), attack=0.003,
         decay=None, vibrato=0.0, vib_rate=5.0):
    """Harmonic tone with optional glide. harmonics: (ratio, amp, decay_s)."""
    t = t_axis(dur)
    f1 = f0 if f1 is None else f1
    freq = f0 * (f1 / f0) ** (t / max(dur, 1e-6))
    if vibrato:
        freq = freq * (1 + vibrato * np.sin(2 * np.pi * vib_rate * t)
                       * np.minimum(1, t / 0.15))
    phase = 2 * np.pi * np.cumsum(freq) / SR
    out = np.zeros_like(t)
    for ratio, amp, dec in harmonics:
        if ratio * max(f0, f1) > 16000:
            continue  # anti-alias: no partials near/above Nyquist
        e = env_exp(len(t), attack, dec if dec is not None else decay)
        out += amp * np.sin(ratio * phase) * e
    return out

# Modal partials per world material: (ratio, amp, decay_s at reference)
MATERIALS = {
    "copper":     [(1, 1.0, 0.30), (2.76, 0.55, 0.16), (5.40, 0.30, 0.08),
                   (8.93, 0.16, 0.04), (13.3, 0.07, 0.02)],
    "bronze":     [(1, 1.0, 1.60), (2.02, 0.62, 1.10), (2.94, 0.45, 0.80),
                   (4.20, 0.30, 0.50), (5.43, 0.20, 0.32), (7.90, 0.10, 0.18)],
    "black_iron": [(1, 1.0, 0.35), (1.48, 0.60, 0.22), (2.09, 0.42, 0.14),
                   (2.94, 0.25, 0.09), (4.16, 0.12, 0.05)],
    "basalt":     [(1, 1.0, 0.16), (1.72, 0.50, 0.09), (2.63, 0.28, 0.05),
                   (3.91, 0.14, 0.03)],
    "shard":      [(1, 1.0, 0.90), (2.99, 0.50, 0.55), (5.11, 0.28, 0.30),
                   (7.23, 0.15, 0.16), (11.0, 0.06, 0.08)],
    "coin":       [(1, 1.0, 0.22), (2.42, 0.65, 0.13), (4.81, 0.35, 0.07),
                   (7.16, 0.18, 0.04)],
    "wood":       [(1, 1.0, 0.07), (2.31, 0.45, 0.04), (3.87, 0.20, 0.02)],
}

def modal(dur, f0, material, gain=1.0, decay_scale=1.0, detune_cents=0.0):
    parts = [(r, a, d * decay_scale) for r, a, d in MATERIALS[material]]
    f = f0 * 2 ** (detune_cents / 1200)
    return gain * tone(dur, f, harmonics=parts, attack=0.0015)

def _filt(x, kind, freq, order=4):
    freq = np.clip(freq, 30, SR / 2 - 100)
    if kind == "band":
        lo, hi = freq / 1.6, min(freq * 1.6, SR / 2 - 100)
        sos = signal.butter(order, [lo, hi], btype="band", fs=SR, output="sos")
    else:
        sos = signal.butter(order, freq, btype=kind, fs=SR, output="sos")
    return signal.sosfilt(sos, x)

def noise(dur, rng, kind="low", freq=1000, order=4):
    x = rng.standard_normal(int(round(dur * SR)))
    y = _filt(x, kind, freq, order)
    m = np.max(np.abs(y)) or 1
    return y / m

def sweep_noise(dur, rng, f_start, f_end, bw_oct=1.2):
    """Noise whose band centre glides f_start->f_end (whoosh/flame/wind)."""
    n = int(round(dur * SR))
    x = rng.standard_normal(n)
    if n < 2048:
        return _filt(x, "band", np.sqrt(f_start * f_end)) / (
            np.max(np.abs(_filt(x, "band", np.sqrt(f_start * f_end)))) or 1)
    f, tt, z = signal.stft(x, SR, nperseg=1024, noverlap=768)
    centres = f_start * (f_end / f_start) ** (tt / max(tt[-1], 1e-6))
    with np.errstate(divide="ignore"):
        dist = np.abs(np.log2(np.maximum(f[:, None], 20) / centres[None, :]))
    mask = np.exp(-0.5 * (dist / (bw_oct / 2)) ** 2)
    _, y = signal.istft(z * mask, SR, nperseg=1024, noverlap=768)
    y = y[:n] if len(y) >= n else np.pad(y, (0, n - len(y)))
    return y / (np.max(np.abs(y)) or 1)

def crackle(dur, rng, density=60, freq=3000):
    """Sparse filtered impulses: ember, ash fall, splinters, debris."""
    n = int(round(dur * SR))
    x = np.zeros(n)
    k = max(1, int(density * dur))
    idx = rng.integers(0, n, k)
    x[idx] = rng.standard_normal(k) * rng.uniform(0.3, 1.0, k)
    y = _filt(x, "band", freq, 2)
    return y / (np.max(np.abs(y)) or 1)

def chirps(dur, rng, count, f_lo, f_hi, glide=1.8, note=0.09):
    """Droplets / bubbles: short upward sine chirps at random times."""
    out = np.zeros(int(round(dur * SR)))
    for _ in range(count):
        f0 = rng.uniform(f_lo, f_hi)
        seg = tone(note, f0, f0 * glide, attack=0.004, decay=note / 3)
        at = int(rng.uniform(0, max(dur - note, 0.01)) * SR)
        out[at:at + len(seg)] += seg * rng.uniform(0.4, 1.0)
    return out / (np.max(np.abs(out)) or 1)

def weight(dur, f0=110, f1=42, decay=0.18):
    """Low layer: pitched sub thump."""
    return tone(dur, f0, f1, harmonics=((1, 1.0, decay), (2, 0.25, decay / 2)),
                attack=0.004)

def add(buf, sig, at=0.0, gain=1.0):
    i = int(round(at * SR))
    if i >= len(buf):
        return buf
    seg = sig[:len(buf) - i] * gain
    buf[i:i + len(seg)] += seg
    return buf

def reverb(x, rng, mix=0.25, decay=0.55, damp=3200, predelay=0.012,
           stereo=False):
    """Generated decaying-noise IR, lowpassed (ash/basalt space)."""
    n = len(x)
    ir_len = int(round(min(n, decay * 3) * SR)) or 1
    def make_ir():
        ir = rng.standard_normal(ir_len) * np.exp(
            -np.arange(ir_len) / SR / decay)
        ir = _filt(ir, "low", damp, 2)
        return ir / (np.sqrt(np.sum(ir ** 2)) or 1)
    pre = int(round(predelay * SR))
    if stereo:
        chans = []
        for _ in range(2):
            wet = signal.fftconvolve(x, make_ir())[:n]
            wet = np.pad(wet, (pre, 0))[:n]
            chans.append(x + mix * wet)
        return np.stack(chans, axis=1)
    wet = signal.fftconvolve(x, make_ir())[:n]
    wet = np.pad(wet, (pre, 0))[:n]
    return x + mix * wet

def finalize(x, peak_target, rms_cap=0.17):
    """DC-block, tame top octave, peak-normalise, then static expansion
    (monotonic waveshaper, no pumping) so RMS stays in the set's loudness
    band instead of brickwalling — crest factor is preserved for transients.
    Click-proof fades last."""
    if x.ndim == 1:
        x = x[:, None]
    x = x - np.mean(x, axis=0)
    sos = signal.butter(2, 30, btype="high", fs=SR, output="sos")
    x = signal.sosfilt(sos, x, axis=0)
    sos = signal.butter(2, 17000, btype="low", fs=SR, output="sos")
    x = signal.sosfilt(sos, x, axis=0)
    x = x / (np.max(np.abs(x)) or 1)
    x = np.tanh(1.08 * x) / np.tanh(1.08)  # gentle glue only, post-normalise
    x = x / (np.max(np.abs(x)) or 1)
    if np.sqrt(np.mean(x ** 2)) * peak_target > rms_cap:
        lo, hi = 1.0, 2.4
        for _ in range(24):
            gamma = (lo + hi) / 2
            y = np.sign(x) * np.abs(x) ** gamma
            if np.sqrt(np.mean(y ** 2)) * peak_target > rms_cap:
                lo = gamma
            else:
                hi = gamma
        x = np.sign(x) * np.abs(x) ** hi
    x = x * peak_target
    n = len(x)
    fi = min(int(round(0.002 * SR)), n // 4)
    fo = min(int(round(0.025 * SR)), n // 3)
    x[:fi] *= np.linspace(0, 1, fi)[:, None]
    x[-fo:] *= np.linspace(1, 0, fo)[:, None] ** 1.5
    return x

# ------------------------------------------------------------------- voices
def ney(dur, f, rng, gain=1.0):
    """Breath flute: sine + breath band + late vibrato (desert/throne)."""
    body = tone(dur, f, harmonics=((1, 1.0, None), (2, 0.18, None),
                                   (3, 0.05, None)),
                attack=0.05, decay=dur / 1.6, vibrato=0.006)
    breath = noise(dur, rng, "band", f * 2) * env_swell(len(body), 0.3) * 0.10
    return gain * (body + breath)

def pluck(dur, f, gain=1.0):
    return gain * tone(dur, f, harmonics=((1, 1.0, 0.45), (2, 0.5, 0.25),
                                          (3, 0.28, 0.14), (4, 0.14, 0.08),
                                          (5, 0.07, 0.05)), attack=0.002)

def growl(dur, f0, f1, rng, gain=1.0):
    """Formant-ish monster voice: harmonic stack, AM, downward glide."""
    t = t_axis(dur)
    harm = tuple((k, 1.0 / k ** 0.8, None) for k in range(1, 14))
    x = tone(dur, f0, f1, harmonics=harm, attack=0.03, decay=dur / 1.8)
    x = _filt(x, "band", 520, 2) * 1.6 + 0.5 * x
    x *= 0.75 + 0.25 * np.sin(2 * np.pi * 24 * t) * np.linspace(1, 0.3, len(t))
    x += 0.25 * noise(dur, rng, "band", 900) * env_exp(len(t), 0.02, dur / 2)
    return gain * x / (np.max(np.abs(x)) or 1)

SEAL = [0, 2, 1, 3]  # seal motif scale degrees (BOSS-THEMES.md)
MINOR = [0, 2, 3, 5, 7, 8, 10, 12]
HIJAZ = [0, 1, 4, 5, 7, 8, 11, 12]

def deg_freq(root, scale, degree, octave=0):
    semis = scale[degree % len(scale)] + 12 * (degree // len(scale) + octave)
    return root * 2 ** (semis / 12)

# region -> root Hz, scale, motif, material voice, texture tag
BOSSES = {
    "desert":  (146.83, HIJAZ, SEAL, "ney", "wind"),       # D3 Marid
    "forest":  (146.83, MINOR, [3, 1, 2, 0], "pluck", "loom"),  # D3 Weaver, inverted
    "heights": (164.81, MINOR, SEAL, "anvil", "bells"),    # E3 Builder
    "marsh":   (130.81, MINOR, SEAL, "sonar", "bubbles"),  # C3 Diver
    "ruins":   (138.59, [0, 2, 3, 6, 7, 9, 10, 12], SEAL, "bell", "quill"),  # C#3 Scribe
    "throne":  (110.00, MINOR, [0, 2, 1, 3, 2, 4, 0], "ney", "tolls"),  # A2 Seventh King, 7 notes
    "waste":   (98.00, MINOR, SEAL, "heart", "roots"),     # G2 Rootheart
}

def boss_voice(kind, dur, f, rng):
    if kind == "ney":
        return ney(dur, f, rng)
    if kind == "pluck":
        return pluck(dur, f)
    if kind == "anvil":
        return modal(dur, f * 2, "black_iron", decay_scale=1.4) \
            + 0.5 * modal(dur, f, "basalt")
    if kind == "sonar":
        return tone(dur, f * 2, f * 1.7, harmonics=((1, 1.0, dur / 2),
                    (2.76, 0.3, dur / 4)), attack=0.005)
    if kind == "bell":
        return modal(dur, f * 2, "bronze", decay_scale=0.8)
    if kind == "heart":
        return weight(dur, f * 1.4, f * 0.8, decay=0.22) \
            + 0.4 * modal(dur, f, "basalt")
    return modal(dur, f * 2, "bronze")  # generic

def boss_texture(tag, dur, rng, root):
    x = np.zeros(int(round(dur * SR)))
    if tag == "wind":
        add(x, sweep_noise(dur, rng, 500, 1400, 1.6) * env_swell(len(x), 0.55), 0, 0.35)
        add(x, crackle(dur, rng, 25, 4200), 0, 0.12)          # hot sand grains
    elif tag == "loom":
        for i in range(9):                                      # loom shuttle ticks L/R feel via timing
            add(x, modal(0.08, 1900 + 300 * (i % 2), "wood"), 0.12 + i * 0.24, 0.30)
        add(x, noise(dur, rng, "band", 5200) * env_swell(len(x), 0.5), 0, 0.10)  # leaves
    elif tag == "bells":
        for i, f in enumerate((2637, 2093, 3136)):
            add(x, modal(1.2, f, "copper", decay_scale=0.7), 0.5 + i * 0.55, 0.16)
        add(x, crackle(dur, rng, 14, 2600), 0, 0.10)           # iron clinks
    elif tag == "bubbles":
        add(x, chirps(dur, rng, 26, 300, 900, glide=2.2), 0, 0.30)
        add(x, noise(dur, rng, "low", 420) * env_swell(len(x), 0.5), 0, 0.30)
    elif tag == "quill":
        add(x, crackle(dur, rng, 90, 6500) * env_swell(len(x), 0.45), 0, 0.20)
        add(x, tone(dur, root * 2.83, harmonics=((1, 0.5, dur),), attack=0.2), 0, 0.20)  # tritone drone
    elif tag == "tolls":
        for i in range(7):
            add(x, modal(1.4, root * 2, "bronze", decay_scale=0.55), 0.25 + i * 0.34, 0.22)
    elif tag == "roots":
        add(x, sweep_noise(dur, rng, 220, 90, 1.0) * env_swell(len(x), 0.5), 0, 0.40)  # root creak
        add(x, crackle(dur, rng, 40, 2400), 0, 0.16)           # ember crackle
    return x

def boss_intro(region, dur, rng):
    if region is None:
        root, scale, motif, kind, tag = 146.83, MINOR, SEAL, "bell", "wind"
    else:
        root, scale, motif, kind, tag = BOSSES[region]
    x = np.zeros(int(round(dur * SR)))
    add(x, modal(0.9, root * 2, "bronze", decay_scale=0.5), 0.0, 0.42)  # instant attack
    add(x, noise(0.18, rng, "band", 2000) * env_exp(int(round(0.18 * SR)), 0.002, 0.05), 0, 0.30)
    add(x, boss_texture(tag, dur, rng, root), 0, 0.8)
    add(x, tone(dur, root / 2, harmonics=((1, 0.7, None), (2, 0.2, None)),
                attack=0.25, decay=dur / 1.4), 0, 0.55)        # weight drone
    step = (dur - 0.9) / max(len(motif) - 1, 1)
    for i, d in enumerate(motif):                               # seal motif quote
        f = deg_freq(root, scale, d, octave=1)
        add(x, boss_voice(kind, dur - i * step, f, rng), 0.18 + i * step,
            0.62 + 0.10 * i)
    hit_at = dur - 0.72
    add(x, modal(dur - hit_at, root, "bronze", decay_scale=0.9), hit_at, 0.85)
    add(x, weight(dur - hit_at, 120, 40, 0.30), hit_at, 0.95)  # arrival weight
    add(x, noise(0.25, rng, "band", 2600) * env_exp(int(round(0.25 * SR)), 0.002, 0.05),
        hit_at, 0.35)                                          # ash burst attack
    return reverb(x, rng, mix=0.34, decay=0.75, damp=2600, stereo=True), 0.92

def boss_defeat(region, dur, rng):
    root, scale, motif, kind, tag = BOSSES[region]
    x = np.zeros(int(round(dur * SR)))
    add(x, growl(1.1, root * 1.6, root * 0.55, rng), 0.0, 0.75)   # dying voice
    add(x, weight(dur, 130, 34, 0.45), 0.05, 1.0)                  # collapse weight
    add(x, sweep_noise(1.3, rng, 1800, 240, 1.8)
        * env_exp(int(round(1.3 * SR)), 0.01, 0.38), 0.03, 0.55)         # ash collapse body
    add(x, crackle(dur, rng, 55, 2000) * env_exp(len(x), 0.01, 0.7), 0, 0.30)
    add(x, boss_texture(tag, dur, rng, root), 0.35, 0.45)          # region texture fades
    resolve = list(reversed(motif)) if region != "forest" else SEAL
    step = 0.30
    for i, d in enumerate(resolve):                                # motif resolves home
        f = deg_freq(root, scale, d, octave=1)
        add(x, boss_voice(kind, dur - 0.55 - i * step, f, rng),
            0.55 + i * step, 0.42 + 0.06 * i)
    add(x, modal(dur - 1.75, root * 2, "bronze"), 1.75, 0.55)      # final root bell
    add(x, chirps(0.8, rng, 10, 2400, 5200, glide=1.4, note=0.16), 1.55, 0.14)  # ember rise
    return reverb(x, rng, mix=0.36, decay=0.85, damp=2400, stereo=True), 0.92

# ------------------------------------------------------------------ elements
# element -> (base Hz, noise band, motif semis, texture)
ELEMENTS = {
    "ash":       (392, 900, [0, 3], "fall"),
    "ember":     (440, 1600, [0, 4], "crackle"),
    "frost":     (587, 5200, [0, 7], "shards"),
    "heat":      (494, 1100, [0, 5], "shimmer"),
    "lightning": (659, 6800, [0, 6], "zap"),
    "poison":    (349, 700, [0, 1], "bubbles"),
    "shadow":    (262, 480, [0, -2], "whisper"),
    "void":      (196, 320, [0, 6], "inhale"),
}

def element_texture(tag, dur, rng, base):
    x = np.zeros(int(round(dur * SR)))
    if tag == "fall":
        add(x, crackle(dur, rng, 70, 1500) * env_exp(len(x), 0.005, dur / 2), 0, 0.5)
    elif tag == "crackle":
        add(x, crackle(dur, rng, 130, 3400), 0, 0.55)
    elif tag == "shards":
        for i in range(7):
            add(x, modal(0.16, rng.uniform(2800, 6200), "shard", decay_scale=0.35),
                rng.uniform(0, dur * 0.7), 0.30)
    elif tag == "shimmer":
        t = t_axis(dur)
        add(x, tone(dur, base * 3, harmonics=((1, 0.4, None),), attack=0.02)
            * (0.5 + 0.5 * np.sin(2 * np.pi * 13 * t)), 0, 0.5)
    elif tag == "zap":
        add(x, crackle(dur, rng, 200, 7500) * env_exp(len(x), 0.001, dur / 3), 0, 0.6)
    elif tag == "bubbles":
        add(x, chirps(dur, rng, 12, 240, 640, glide=2.0, note=0.07), 0, 0.55)
    elif tag == "whisper":
        add(x, sweep_noise(dur, rng, 1400, 500, 1.4) * env_swell(len(x), 0.45), 0, 0.55)
    elif tag == "inhale":
        add(x, sweep_noise(dur, rng, 1600, 180, 1.6) * env_swell(len(x), 0.8), 0, 0.6)
    return x

def cast(elem, dur, rng):
    base, band, semis, tag = ELEMENTS[elem]
    x = np.zeros(int(round(dur * SR)))
    add(x, sweep_noise(dur, rng, band * 0.6, band * 1.9, 1.3)
        * env_swell(len(x), 0.62), 0, 0.55)                    # gathering body
    for i, s in enumerate(semis):                               # two-note sigil
        add(x, modal(dur - i * 0.09, base * 2 ** (s / 12), "copper",
                     decay_scale=0.55), i * 0.09, 0.55 - 0.12 * i)
    add(x, element_texture(tag, dur, rng, base), 0, 0.8)
    add(x, weight(dur, 150, 80, 0.10), 0.02, 0.35)              # weight
    return reverb(x, rng, mix=0.16, decay=0.30, damp=3800), 0.86

def nova(elem, dur, rng):
    base, band, semis, tag = ELEMENTS[elem]
    x = np.zeros(int(round(dur * SR)))
    add(x, noise(0.06, rng, "band", band * 2.2) * env_exp(int(round(0.06 * SR)), 0.001, 0.015),
        0, 0.8)                                                 # attack burst
    add(x, sweep_noise(dur, rng, band * 2.4, band * 0.45, 1.7)
        * env_exp(len(x), 0.004, dur / 2.6), 0, 0.85)          # expanding body
    add(x, weight(dur, 160, 38, 0.24), 0, 1.0)                  # weight
    for i, s in enumerate(semis + [12]):                        # sigil + octave flare
        add(x, modal(dur - i * 0.07, base * 2 ** (s / 12), "bronze",
                     decay_scale=0.45), 0.02 + i * 0.07, 0.50)
    add(x, element_texture(tag, dur, rng, base), 0.02, 0.9)
    return reverb(x, rng, mix=0.24, decay=0.45, damp=3200), 0.90

# ------------------------------------------------------------------- recipes
def coins(x, rng, count, at0, spread, f_lo=2600, f_hi=4200, gain=0.5):
    for i in range(count):
        at = at0 + spread * (i / max(count - 1, 1)) + rng.uniform(0, 0.02)
        add(x, modal(0.30, rng.uniform(f_lo, f_hi), "coin"), at,
            gain * rng.uniform(0.6, 1.0))

def recipe(name, dur, rng):
    """Returns (signal, peak_target). Signal mono 1-D or stereo (n,2)."""
    n = int(round(dur * SR))
    x = np.zeros(n)

    if name.startswith("boss_intro"):
        region = name.replace("boss_intro", "").strip("_") or None
        return boss_intro(region, dur, rng)
    if name.startswith("boss_defeat_"):
        return boss_defeat(name.replace("boss_defeat_", ""), dur, rng)
    if name.startswith("cast_"):
        return cast(name[5:], dur, rng)
    if name.startswith("nova_"):
        return nova(name[5:], dur, rng)

    if name == "ui_click":  # copper tick, soft enough for rapid repeats
        add(x, modal(dur, 2100, "copper", decay_scale=0.35), 0, 0.9)
        add(x, noise(0.015, rng, "band", 4200) * env_exp(int(round(0.015 * SR)), 0.001, 0.004), 0, 0.35)
        return x, 0.55
    if name.startswith("npc_blip_"):
        kind = name[9:]
        f0, f1, peak = {"low": (196, 175, 0.50), "soft": (330, 392, 0.45),
                        "bright": (587, 784, 0.48)}[kind]
        add(x, tone(dur, f0, f1, harmonics=((1, 1.0, None), (2, 0.22, None),
                                            (3, 0.06, None)),
                    attack=0.012, decay=dur / 1.7), 0, 0.95)
        add(x, noise(dur, rng, "band", f0 * 3) * env_swell(n, 0.4), 0, 0.06)  # breath
        return x, peak
    if name == "swing":  # black-iron blade through ash air, faint ring
        add(x, sweep_noise(dur, rng, 700, 3400, 1.1) * env_swell(n, 0.58), 0, 0.95)
        add(x, sweep_noise(dur, rng, 3400, 900, 1.1) * env_swell(n, 0.75), 0, 0.35)
        add(x, modal(dur, 1760, "black_iron", decay_scale=0.5), 0.10, 0.16)
        return x, 0.86
    if name == "dodge":  # ash burst + cloth, no blade
        add(x, sweep_noise(dur, rng, 500, 1600, 1.5) * env_swell(n, 0.42), 0, 0.9)
        add(x, crackle(dur, rng, 45, 1800) * env_swell(n, 0.4), 0, 0.30)
        add(x, weight(dur, 120, 65, 0.09), 0, 0.30)
        return x, 0.80
    if name == "hit":  # armour thud: attack tick, basalt body, weight
        add(x, noise(0.03, rng, "band", 3200) * env_exp(int(round(0.03 * SR)), 0.001, 0.008), 0, 0.8)
        add(x, modal(dur, 210, "basalt", decay_scale=1.3), 0, 0.95)
        add(x, modal(dur, 1180, "black_iron", decay_scale=0.6), 0, 0.38)
        add(x, weight(dur, 140, 55, 0.11), 0, 0.85)
        return reverb(x, rng, mix=0.12, decay=0.22, damp=3000), 0.89
    if name == "heavy_strike":
        add(x, sweep_noise(0.12, rng, 600, 2600, 1.2)
            * env_swell(int(round(0.12 * SR)), 0.8), 0, 0.55)         # wind-up whoosh
        at = 0.09
        add(x, noise(0.08, rng, "band", 2400) * env_exp(int(round(0.08 * SR)), 0.001, 0.02), at, 0.9)
        add(x, modal(dur - at, 98, "black_iron", decay_scale=2.2), at, 1.0)
        add(x, modal(dur - at, 740, "bronze", decay_scale=0.7), at, 0.42)
        add(x, weight(dur - at, 150, 32, 0.38), at, 1.05)
        add(x, crackle(dur - at, rng, 60, 1700)
            * env_exp(n - int(round(at * SR)), 0.005, 0.30), at, 0.38)  # debris tail
        return reverb(x, rng, mix=0.22, decay=0.55, damp=2600), 0.92
    if name == "chop":  # axe into wood: whoosh, crack, thunk, splinters
        add(x, sweep_noise(0.10, rng, 800, 2400, 1.2) * env_swell(int(round(0.10 * SR)), 0.85), 0, 0.45)
        add(x, crackle(0.12, rng, 160, 2600) * env_exp(int(round(0.12 * SR)), 0.001, 0.03), 0.085, 0.85)
        add(x, modal(dur - 0.085, 165, "wood", decay_scale=1.6), 0.085, 1.0)
        add(x, weight(dur - 0.085, 130, 60, 0.08), 0.085, 0.6)
        add(x, crackle(dur - 0.10, rng, 50, 3800), 0.10, 0.22)
        return x, 0.89
    if name == "mine":  # pick on basalt: iron ring, stone crack, rubble
        add(x, modal(dur, 1560, "black_iron", decay_scale=1.1), 0, 0.85)
        add(x, modal(dur, 240, "basalt", decay_scale=1.2), 0, 0.8)
        add(x, crackle(0.18, rng, 140, 2100) * env_exp(int(round(0.18 * SR)), 0.001, 0.05), 0.01, 0.7)
        add(x, weight(dur, 125, 52, 0.12), 0, 0.65)
        add(x, crackle(dur - 0.08, rng, 45, 1500), 0.08, 0.25)  # falling rubble
        return reverb(x, rng, mix=0.14, decay=0.30, damp=3000), 0.89
    if name == "craft":  # smith: two anvil strikes + quench hiss (the hero's trade)
        for at, f, g in ((0.02, 1245, 0.95), (0.30, 1568, 0.80)):
            add(x, modal(dur - at, f, "black_iron", decay_scale=1.5), at, g)
            add(x, modal(dur - at, f / 4, "basalt"), at, 0.55 * g)
            add(x, weight(dur - at, 135, 58, 0.10), at, 0.55 * g)
        add(x, sweep_noise(0.34, rng, 5200, 2400, 1.4)
            * env_exp(int(round(0.34 * SR)), 0.01, 0.13), 0.34, 0.42)  # quench steam
        add(x, crackle(0.30, rng, 90, 4600), 0.36, 0.20)
        return reverb(x, rng, mix=0.16, decay=0.40, damp=3400), 0.88
    if name == "monster_death":
        add(x, growl(0.62, 220, 74, rng), 0, 0.95)
        add(x, weight(dur, 120, 36, 0.34), 0.10, 0.9)
        add(x, sweep_noise(0.7, rng, 1500, 260, 1.7)
            * env_exp(int(round(0.7 * SR)), 0.01, 0.26), 0.08, 0.5)   # body to ash
        add(x, crackle(dur, rng, 50, 1900) * env_exp(n, 0.01, 0.4), 0, 0.28)
        return reverb(x, rng, mix=0.20, decay=0.45, damp=2600), 0.90
    if name == "pickup":  # cloth + copper chime, two rising notes
        add(x, noise(0.09, rng, "band", 1100) * env_swell(int(round(0.09 * SR)), 0.5), 0, 0.35)
        add(x, modal(dur, 1319, "copper", decay_scale=0.7), 0.03, 0.65)
        add(x, modal(dur - 0.11, 1760, "copper", decay_scale=0.7), 0.11, 0.55)
        return reverb(x, rng, mix=0.14, decay=0.30, damp=4200), 0.80
    if name == "merchant_coin":
        coins(x, rng, 9, 0.02, 0.30, gain=0.55)
        add(x, modal(dur, 2093, "coin", decay_scale=1.4), 0.34, 0.5)  # final spin ring
        add(x, noise(0.12, rng, "band", 900) * env_swell(int(round(0.12 * SR)), 0.5), 0, 0.22)  # pouch
        return reverb(x, rng, mix=0.12, decay=0.28, damp=4500), 0.84
    if name == "bank_deposit":  # coins into a bronze coffer, lid thud
        coins(x, rng, 14, 0.03, 0.38, gain=0.5)
        add(x, modal(dur - 0.48, 196, "bronze", decay_scale=0.6), 0.48, 0.7)
        add(x, weight(dur - 0.48, 115, 48, 0.16), 0.48, 0.8)
        return reverb(x, rng, mix=0.16, decay=0.40, damp=3200), 0.86
    if name == "bank_withdraw":  # lid lifts, fewer coins counted out
        add(x, modal(0.3, 880, "bronze", decay_scale=0.4), 0.0, 0.4)  # lid tick
        add(x, sweep_noise(0.22, rng, 420, 900, 1.2) * env_swell(int(round(0.22 * SR)), 0.5), 0, 0.4)
        add(x, modal(dur, 262, "bronze", decay_scale=0.5), 0.05, 0.45)
        coins(x, rng, 8, 0.24, 0.36, gain=0.5)
        add(x, modal(dur - 0.66, 1568, "coin", decay_scale=1.2), 0.66, 0.45)
        return reverb(x, rng, mix=0.16, decay=0.40, damp=3200), 0.84
    if name == "board_open":  # parchment unroll + wooden frame creak + pin
        add(x, sweep_noise(0.34, rng, 900, 2600, 1.6) * env_swell(int(round(0.34 * SR)), 0.45), 0, 0.55)
        add(x, sweep_noise(0.30, rng, 300, 190, 0.8) * env_swell(int(round(0.30 * SR)), 0.5), 0.04, 0.45)
        add(x, modal(dur - 0.38, 2349, "copper", decay_scale=0.4), 0.38, 0.4)
        return x, 0.78
    if name == "board_accept":  # seal stamp: thud + bronze tick + motif pair
        add(x, modal(dur, 147, "wood", decay_scale=2.0), 0.02, 0.95)
        add(x, weight(dur, 120, 50, 0.16), 0.02, 0.85)
        add(x, noise(0.10, rng, "band", 1500) * env_exp(int(round(0.10 * SR)), 0.002, 0.03), 0.02, 0.5)
        for i, d in enumerate((0, 2)):
            add(x, modal(dur - 0.16 - i * 0.13, deg_freq(587.33, MINOR, d),
                         "copper", decay_scale=0.6), 0.16 + i * 0.13, 0.5)
        return reverb(x, rng, mix=0.14, decay=0.35, damp=3400), 0.86
    if name == "board_complete":  # full seal motif arpeggio + coins + parchment
        for i, d in enumerate(SEAL):
            add(x, modal(dur - i * 0.13, deg_freq(587.33, MINOR, d),
                         "bronze", decay_scale=0.55), 0.04 + i * 0.13, 0.62)
        coins(x, rng, 7, 0.30, 0.28, gain=0.38)
        add(x, sweep_noise(0.4, rng, 1000, 2400, 1.5) * env_swell(int(round(0.4 * SR)), 0.5), 0, 0.30)
        add(x, weight(dur - 0.55, 130, 55, 0.20), 0.55, 0.55)
        return reverb(x, rng, mix=0.20, decay=0.50, damp=3600), 0.88
    if name == "meter_full":  # rising seal motif, ember flare at the top
        for i, d in enumerate(SEAL):
            add(x, modal(dur - i * 0.12, deg_freq(440, MINOR, d, octave=1),
                         "copper", decay_scale=0.8), i * 0.12, 0.55 + 0.08 * i)
        add(x, crackle(0.4, rng, 110, 3800) * env_swell(int(round(0.4 * SR)), 0.35), 0.36, 0.35)
        add(x, weight(dur - 0.40, 140, 60, 0.22), 0.40, 0.6)
        return reverb(x, rng, mix=0.20, decay=0.50, damp=4000), 0.88
    if name == "fishing_cast":  # rod whoosh, line zip, distant plip
        add(x, sweep_noise(0.38, rng, 600, 3000, 1.2) * env_swell(int(round(0.38 * SR)), 0.65), 0, 0.7)
        add(x, sweep_noise(0.30, rng, 5200, 6800, 0.7) * env_swell(int(round(0.30 * SR)), 0.5), 0.22, 0.28)
        add(x, chirps(0.22, rng, 3, 700, 900, glide=1.7, note=0.12), 0.58, 0.5)
        add(x, noise(0.16, rng, "low", 800) * env_exp(int(round(0.16 * SR)), 0.005, 0.05), 0.60, 0.35)
        return reverb(x, rng, mix=0.14, decay=0.35, damp=3400), 0.82
    if name == "fishing_splash":
        add(x, sweep_noise(0.34, rng, 2400, 700, 1.8)
            * env_exp(int(round(0.34 * SR)), 0.004, 0.13), 0, 0.95)
        add(x, chirps(dur, rng, 16, 500, 1400, glide=1.9, note=0.08), 0.03, 0.45)
        add(x, weight(dur, 110, 55, 0.10), 0, 0.4)
        return reverb(x, rng, mix=0.16, decay=0.35, damp=3000), 0.86
    if name == "fishing_catch":  # splash, flop, bright motif pair
        add(x, sweep_noise(0.36, rng, 2600, 800, 1.8)
            * env_exp(int(round(0.36 * SR)), 0.004, 0.14), 0, 0.9)
        add(x, chirps(0.6, rng, 20, 500, 1500, glide=1.9, note=0.08), 0, 0.45)
        for at in (0.34, 0.52):                                 # fish flops
            add(x, modal(0.18, 180, "wood", decay_scale=1.2), at, 0.55)
            add(x, noise(0.10, rng, "low", 900) * env_exp(int(round(0.10 * SR)), 0.003, 0.03), at, 0.4)
        for i, d in enumerate((2, 3)):
            add(x, modal(dur - 0.62 - i * 0.13, deg_freq(587.33, MINOR, d),
                         "copper", decay_scale=0.6), 0.62 + i * 0.13, 0.5)
        return reverb(x, rng, mix=0.16, decay=0.40, damp=3400), 0.88
    if name == "tome_empty":  # dull page thud, low denied tick
        add(x, modal(dur, 130, "wood", decay_scale=1.4), 0, 0.9)
        add(x, noise(0.07, rng, "band", 800) * env_exp(int(round(0.07 * SR)), 0.002, 0.02), 0, 0.45)
        add(x, tone(dur - 0.05, 220, 196, harmonics=((1, 0.7, 0.05),),
                    attack=0.004), 0.05, 0.6)
        return x, 0.72
    if name == "tome_saved":  # page turn, quill scratch, seal chime
        add(x, sweep_noise(0.20, rng, 1100, 2800, 1.5) * env_swell(int(round(0.20 * SR)), 0.5), 0, 0.5)
        add(x, crackle(0.16, rng, 120, 6000) * env_swell(int(round(0.16 * SR)), 0.5), 0.01, 0.34)
        add(x, modal(dur - 0.16, 1174.66, "copper", decay_scale=0.7), 0.16, 0.6)
        add(x, modal(dur - 0.24, 1567.98, "copper", decay_scale=0.7), 0.24, 0.45)
        return reverb(x, rng, mix=0.14, decay=0.32, damp=4200), 0.80
    if name == "region_title":  # bronze gong + seal motif + ash wind (stereo)
        add(x, modal(dur, 110, "bronze", decay_scale=1.1), 0.02, 0.95)
        add(x, weight(dur, 105, 42, 0.40), 0.02, 0.9)
        add(x, sweep_noise(dur, rng, 420, 1100, 1.6) * env_swell(n, 0.45), 0, 0.30)
        for i, d in enumerate(SEAL):
            add(x, ney(dur - 0.25 - i * 0.24, deg_freq(293.66, MINOR, d), rng),
                0.25 + i * 0.24, 0.42)
        return reverb(x, rng, mix=0.34, decay=0.80, damp=2600, stereo=True), 0.90
    if name == "shard_pickup":  # crystal seal shard: motif arpeggio + shimmer bloom
        for i, d in enumerate(SEAL + [7]):
            add(x, modal(dur - i * 0.16, deg_freq(587.33, MINOR, d),
                         "shard", decay_scale=1.1), 0.01 + i * 0.16, 0.62)
        add(x, chirps(1.4, rng, 22, 2600, 6400, glide=1.35, note=0.22), 0.25, 0.20)
        add(x, sweep_noise(1.2, rng, 900, 3400, 1.4) * env_swell(int(round(1.2 * SR)), 0.55), 0.1, 0.28)
        add(x, weight(dur, 130, 52, 0.35), 0.05, 0.55)
        add(x, modal(dur - 1.05, 1174.66, "bronze", decay_scale=0.8), 1.05, 0.45)
        return reverb(x, rng, mix=0.34, decay=0.85, damp=3800, stereo=True), 0.90
    if name == "shrine_rest":  # incense breath, bronze bowl, soft motif, embers
        add(x, sweep_noise(dur, rng, 500, 950, 1.5) * env_swell(n, 0.45), 0, 0.26)
        add(x, modal(dur, 220, "bronze", decay_scale=1.3), 0.01, 0.75)
        add(x, modal(dur - 0.7, 330, "bronze", decay_scale=1.0), 0.70, 0.45)
        for i, d in enumerate((0, 2, 1)):
            add(x, ney(dur - 0.35 - i * 0.34, deg_freq(293.66, MINOR, d), rng),
                0.35 + i * 0.34, 0.34)
        add(x, crackle(dur, rng, 22, 3200) * env_swell(n, 0.5), 0, 0.14)  # incense embers
        return reverb(x, rng, mix=0.36, decay=0.90, damp=2800, stereo=True), 0.86
    raise KeyError(f"no recipe for {name}")

# --------------------------------------------------------------------- main
def measure(x):
    peak = float(np.max(np.abs(x)))
    rms = float(np.sqrt(np.mean(x ** 2)))
    clipped = int(np.sum(np.abs(x) >= 0.999))
    max_step = float(np.max(np.abs(np.diff(x, axis=0)))) if len(x) > 1 else 0.0
    ends = float(max(abs(x[0]).max(), abs(x[-1]).max()))
    dc = float(np.max(np.abs(np.mean(x, axis=0))))
    return {"peak": round(peak, 4), "rms": round(rms, 4),
            "rms_db": round(20 * np.log10(rms + 1e-12), 1),
            "clipped": clipped, "max_step": round(max_step, 4),
            "endpoint": round(ends, 5), "dc": round(dc, 5)}

def write_wav(path, x):
    pcm = np.clip(np.round(x * 32767), -32768, 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(x.shape[1])
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())

def main(argv):
    dry = "--dry-run" in argv
    wanted = [a for a in argv if not a.startswith("--")]
    names = [n for n in sorted(DUR) if not wanted
             or any(w in n for w in wanted)]
    report = {}
    for name in names:
        dur = DUR[name]
        sig, peak_target = recipe(name, dur, rng_for(name))
        # Loudness band per class (originals: boss ~0.10-0.13 RMS but thin;
        # cast/nova 0.24-0.26 and harsh. New set: fuller, not louder overall.
        # SFX bus is -2 dB vs music -8 dB in core_util.gd.)
        if name.startswith("boss_"):
            cap = 0.19
        elif name.startswith(("cast_", "nova_")):
            cap = 0.21
        elif name in ("region_title", "shard_pickup", "shrine_rest",
                      "monster_death", "meter_full", "board_complete"):
            cap = 0.18
        elif name.startswith("npc_blip_") or name == "ui_click":
            cap = 0.11
        elif name.startswith("fishing_") or name.startswith("tome_"):
            cap = 0.14
        else:
            cap = 0.16
        x = finalize(sig, peak_target, rms_cap=cap)
        assert len(x) == int(round(dur * SR)), name
        assert (x.shape[1] == 2) == (name in STEREO), name
        m = measure(x)
        m.update(dur=dur, channels=x.shape[1])
        report[name] = m
        print(f"sfx_{name}.wav {dur:5.3f}s ch{x.shape[1]} peak {m['peak']:.3f} "
              f"rms {m['rms']:.4f} ({m['rms_db']:.1f}dB) clip {m['clipped']} "
              f"step {m['max_step']:.3f} end {m['endpoint']:.5f} dc {m['dc']:.5f}")
        if not dry:
            write_wav(os.path.join(AUDIO, f"sfx_{name}.wav"), x)
    bad = [n for n, m in report.items()
           if m["clipped"] or m["peak"] > 0.95 or m["endpoint"] > 0.01
           or m["dc"] > 0.01 or m["max_step"] > 0.65]
    print(f"\n{len(report)} SFX {'measured (dry run)' if dry else 'written'}; "
          f"flagged: {bad or 'none'}")
    if not dry and len(names) == len(DUR):
        out = os.path.join(ROOT, "SFX-REDESIGN-20270101.json")
        with open(out, "w") as fh:
            json.dump(report, fh, indent=1, sort_keys=True)
        print(f"measurements -> {out}")
    return 1 if bad else 0

if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

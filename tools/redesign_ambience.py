#!/usr/bin/env python3
"""Beyond the Veil — ambience redesign (Nour sub 3, 2027-01-01, Lucas order).

Original synthesis only (numpy + ffmpeg/libvorbis). No samples, no external
audio, no other game's sounds. Provenance: this file is the source; license
is the project's own (see NOTICE/LICENSE in repo root).

Design (sfx-skill: separable layers, seamless loop, one loudness target):
  Each region = named layers with own gain, so one layer can be rebalanced
  without redoing the set: wind / ash hiss / flame / water / incense-breath /
  distant fauna / material events (iron, stone, forge, bell, thunder).
  Stereo width: shared mid + decorrelated side noise; events panned with
  circular echo taps (distance). Mono-compatible: side energy kept modest.

Seamless by construction, not by crossfade:
  - continuous noise is FFT-shaped white noise (periodic over the loop)
  - every LFO/envelope uses integer cycles over the loop duration
  - every tone frequency is quantized to integer cycles over the loop
  - discrete events are added with wrap-around (circular placement)
  Decoded Ogg seam is still measured after encode (see --check).

Loudness: RMS targets match the previous set (~-22 dBFS, ruins quieter) so
the existing per-region gain table in world_regions.gd _set_ambience stays
valid; peak ceiling 0.70 (soft-knee tanh only if needed).
Agent cannot hear: measurements only; Lucas/phone listen is the verdict.

Deterministic: fixed seeds; decoded audio hash-identical across reruns
(Ogg container serial number varies, audio does not).
Usage:  python3 tools/redesign_ambience.py [--check] [--only hub,valley]
Writes: game/assets/audio/amb_<region>_loop.ogg  (same filenames)
"""
import argparse, math, os, subprocess, sys, tempfile, wave
import numpy as np

SR = 44100
DUR = 30.0
N = int(SR * DUR)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "audio")
PEAK_CEIL = 0.70


# ---------------------------------------------------------------- primitives
def qfreq(f):
    """Quantize to integer cycles over the loop -> seamless tone."""
    return max(1, round(f * DUR)) / DUR


def t_axis():
    return np.arange(N) / SR


def periodic_env(rng, cycles, lo=0.0, hi=1.0, power=1.0):
    """Smooth random envelope, periodic: random-phase sines, integer cycles."""
    t = t_axis()
    env = np.zeros(N)
    for c in cycles:
        env += rng.uniform(0.5, 1.0) / (1.0 + 0.35 * c) * np.sin(
            2 * np.pi * c * t / DUR + rng.uniform(0, 2 * np.pi))
    env /= (np.abs(env).max() + 1e-9)
    env = 0.5 + 0.5 * env
    return lo + (hi - lo) * env ** power


def shaped_noise(rng, f_lo, f_hi, slope=0.0):
    """FFT band-shaped noise, periodic. slope: dB/oct tilt above band centre."""
    white = rng.standard_normal(N)
    spec = np.fft.rfft(white)
    freqs = np.fft.rfftfreq(N, 1 / SR)
    with np.errstate(divide="ignore"):
        logf = np.log2(np.maximum(freqs, 1.0))
    centre, half = 0.5 * (np.log2(f_lo) + np.log2(f_hi)), 0.5 * np.log2(f_hi / f_lo)
    shape = np.exp(-0.5 * ((logf - centre) / max(half, 0.3)) ** 2)
    shape *= 10 ** (slope * (logf - centre) / 20.0)
    shape[0] = 0.0
    x = np.fft.irfft(spec * shape, N)
    return x / (np.sqrt((x ** 2).mean()) + 1e-12)


def stereo(rng, mono_fn, width=0.55):
    """Shared mid + decorrelated side -> width without mono cancellation."""
    mid = mono_fn()
    side = mono_fn()
    left, right = mid + width * side, mid - width * side
    rms = np.sqrt((np.stack([left, right]) ** 2).mean()) + 1e-12
    return np.stack([left, right], axis=1) / rms


def place(buf, seg, start_s, pan=0.0, gain=1.0, echoes=()):
    """Circular (wrap-around) event placement with pan + echo taps."""
    start = int(start_s * SR) % N
    idx = (start + np.arange(len(seg))) % N
    gl = gain * math.cos((pan + 1) * math.pi / 4)
    gr = gain * math.sin((pan + 1) * math.pi / 4)
    buf[idx, 0] += seg * gl
    buf[idx, 1] += seg * gr
    for delay_s, att in echoes:
        eidx = (idx + int(delay_s * SR)) % N
        buf[eidx, 0] += seg * gl * att
        buf[eidx, 1] += seg * gr * att
    return buf


def decay_env(n, attack_s=0.005, curve=3.0):
    t = np.arange(n) / SR
    env = np.exp(-curve * t / (n / SR))
    a = max(1, int(attack_s * SR))
    env[:a] *= np.linspace(0, 1, a)
    return env


# ------------------------------------------------------------------- layers
def layer_wind(rng, f_lo, f_hi, gust_cycles, depth=0.55, width=0.6, slope=-2.0):
    env = periodic_env(rng, gust_cycles, 1 - depth, 1.0)
    env_r = np.roll(env, N // 7)  # gust arrives across the stereo field
    base = stereo(rng, lambda: shaped_noise(rng, f_lo, f_hi, slope), width)
    return base * np.stack([env, env_r], axis=1)


def layer_rumble(rng, f_lo=32, f_hi=110, swell_cycles=(1, 2, 3)):
    env = periodic_env(rng, swell_cycles, 0.35, 1.0)
    base = stereo(rng, lambda: shaped_noise(rng, f_lo, f_hi, -4.0), width=0.25)
    return base * env[:, None]


def layer_hiss(rng, f_lo=2800, f_hi=8500, cycles=(2, 3, 5, 8)):
    """Ash/sand hiss, breathing against the wind gusts."""
    env = periodic_env(rng, cycles, 0.25, 1.0)
    base = stereo(rng, lambda: shaped_noise(rng, f_lo, f_hi, -3.0), width=0.8)
    return base * env[:, None]


def layer_flame(rng, crackles=26, body=(110, 650)):
    """Smokeless-flame body: flickering low-mid noise + sparse crackle pops."""
    flicker = periodic_env(rng, (13, 21, 34, 55), 0.55, 1.0)
    out = stereo(rng, lambda: shaped_noise(rng, *body, slope=-2.0), 0.45)
    out = out * flicker[:, None]
    for _ in range(crackles):
        n = int(rng.uniform(0.015, 0.05) * SR)
        seg = np.diff(rng.standard_normal(n + 1)) * decay_env(n, 0.001, 5.0)
        place(out, seg / (np.abs(seg).max() + 1e-9), rng.uniform(0, DUR),
              pan=rng.uniform(-0.7, 0.7), gain=rng.uniform(0.10, 0.30))
    return out


def layer_water(rng, laps=7, droplets=10, bubbles=0, echo=(0.19, 0.35)):
    """Lapping band noise + droplet pings (pitch-drop sine) + bubble blips."""
    env = periodic_env(rng, (2, 3, 5), 0.45, 1.0)
    out = stereo(rng, lambda: shaped_noise(rng, 420, 2400, slope=-2.5), 0.65)
    out = out * env[:, None] * 0.8
    for _ in range(laps):  # slow swell laps, stereo-offset
        n = int(rng.uniform(1.2, 2.4) * SR)
        seg = shaped_noise(rng, 300, 1500)[:n] * np.hanning(n) ** 1.5
        place(out, seg, rng.uniform(0, DUR), pan=rng.uniform(-0.8, 0.8),
              gain=rng.uniform(0.25, 0.5))
    for _ in range(droplets):
        f0 = rng.uniform(900, 1700)
        n = int(rng.uniform(0.12, 0.3) * SR)
        tt = np.arange(n) / SR
        phase = 2 * np.pi * (f0 * tt - 0.35 * f0 * tt ** 2 / (n / SR))
        seg = np.sin(phase) * decay_env(n, 0.002, 4.0)
        place(out, seg, rng.uniform(0, DUR), pan=rng.uniform(-0.85, 0.85),
              gain=rng.uniform(0.10, 0.26), echoes=[echo, (echo[0] * 2.1, echo[1] ** 2)])
    for _ in range(bubbles):
        f0 = rng.uniform(280, 620)
        n = int(rng.uniform(0.05, 0.12) * SR)
        tt = np.arange(n) / SR
        seg = np.sin(2 * np.pi * (f0 * tt + 0.8 * f0 * tt ** 2 / (n / SR))) \
            * np.hanning(n)
        place(out, seg, rng.uniform(0, DUR), pan=rng.uniform(-0.8, 0.8),
              gain=rng.uniform(0.08, 0.2))
    return out


def layer_incense(rng, base_freq=196.0, swells=5):
    """Incense/smoke breath: soft high breath-noise swells + faint bronze
    partials (quantized, slow tremolo). No voice, no melody."""
    env = periodic_env(rng, (1, 2, 3), 0.15, 1.0, power=1.6)
    out = stereo(rng, lambda: shaped_noise(rng, 900, 4200, slope=-4.0), 0.7)
    out = out * env[:, None] * 0.55
    t = t_axis()
    for ratio, g in [(1.0, 0.16), (2.02, 0.07), (2.94, 0.045), (4.16, 0.025)]:
        f = qfreq(base_freq * ratio)
        trem = 0.6 + 0.4 * np.sin(2 * np.pi * rng.integers(2, 5) * t / DUR
                                  + rng.uniform(0, 6.28))
        tone = np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28)) * trem * g
        out[:, 0] += tone
        out[:, 1] += np.roll(tone, int(0.011 * SR)) * 0.9  # slight width
    return out


def layer_fauna(rng, kind, count):
    """Distant fauna, sparse and quiet. kind: cricket|owl|frog|chirp|howl|tick"""
    out = np.zeros((N, 2))
    for _ in range(count):
        pan, start = rng.uniform(-0.85, 0.85), rng.uniform(0, DUR)
        if kind == "cricket":
            f, n = rng.uniform(3800, 4600), int(rng.uniform(0.5, 1.4) * SR)
            tt = np.arange(n) / SR
            seg = np.sin(2 * np.pi * f * tt) * (0.5 + 0.5 * np.sin(2 * np.pi * 22 * tt)) ** 2
            seg *= np.hanning(n) ** 0.7
            place(out, seg, start, pan, rng.uniform(0.05, 0.11))
        elif kind == "owl":
            n = int(0.55 * SR); tt = np.arange(n) / SR
            f = rng.uniform(340, 420)
            seg = np.sin(2 * np.pi * (f * tt - 18 * tt ** 2)) * np.hanning(n) ** 1.2
            seg += 0.3 * np.sin(4 * np.pi * f * tt) * np.hanning(n) ** 1.2
            place(out, seg, start, pan, rng.uniform(0.10, 0.18),
                  echoes=[(0.31, 0.3), (0.63, 0.15)])
        elif kind == "frog":
            n = int(rng.uniform(0.18, 0.3) * SR); tt = np.arange(n) / SR
            f = rng.uniform(160, 240)
            seg = np.sin(2 * np.pi * f * tt) * (0.5 + 0.5 * np.sin(2 * np.pi * 28 * tt))
            seg *= decay_env(n, 0.01, 2.2)
            place(out, seg, start, pan, rng.uniform(0.12, 0.24),
                  echoes=[(0.23, 0.25)])
        elif kind == "chirp":  # distant night bird, two-note glide
            n = int(0.34 * SR); tt = np.arange(n) / SR
            f0 = rng.uniform(2100, 2900)
            glide = f0 * (1 + 0.18 * np.sin(2 * np.pi * 3 * tt))
            seg = np.sin(2 * np.pi * np.cumsum(glide) / SR) * np.hanning(n) ** 1.4
            place(out, seg, start, pan, rng.uniform(0.05, 0.10),
                  echoes=[(0.27, 0.28), (0.55, 0.12)])
        elif kind == "howl":  # far, low, slow — valley/waste only, very sparse
            n = int(rng.uniform(1.6, 2.4) * SR); tt = np.arange(n) / SR
            f0 = rng.uniform(380, 480)
            glide = f0 * (0.82 + 0.36 * np.sin(np.pi * tt / (n / SR)) ** 1.5)
            seg = np.sin(2 * np.pi * np.cumsum(glide) / SR)
            seg += 0.25 * np.sin(4 * np.pi * np.cumsum(glide) / SR)
            seg *= np.hanning(n) ** 1.3
            place(out, seg, start, pan, rng.uniform(0.05, 0.09),
                  echoes=[(0.42, 0.3), (0.9, 0.14)])
        elif kind == "tick":  # insect / stone tick
            n = int(rng.uniform(0.02, 0.05) * SR); tt = np.arange(n) / SR
            seg = np.sin(2 * np.pi * rng.uniform(2400, 3800) * tt) * decay_env(n, 0.001, 6.0)
            place(out, seg, start, pan, rng.uniform(0.04, 0.10))
    return out


def layer_material(rng, kind, count):
    """Material events: iron clink / forge hammer / bell / stone / thunder /
    branch creak / market murmur bed."""
    out = np.zeros((N, 2))
    if kind == "murmur":  # unintelligible distant market: syllabic AM noise
        env = periodic_env(rng, (17, 29, 43, 71), 0.25, 1.0)
        bed = stereo(rng, lambda: shaped_noise(rng, 280, 950, slope=-1.5), 0.75)
        return bed * env[:, None]
    for _ in range(count):
        pan, start = rng.uniform(-0.8, 0.8), rng.uniform(0, DUR)
        if kind == "iron":
            f0 = rng.uniform(1400, 2600); n = int(rng.uniform(0.4, 0.9) * SR)
            tt = np.arange(n) / SR; seg = np.zeros(n)
            for ratio, g in [(1.0, 1.0), (2.76, 0.5), (5.4, 0.22), (8.9, 0.08)]:
                seg += g * np.sin(2 * np.pi * f0 * ratio * tt) * np.exp(-tt * rng.uniform(6, 11))
            place(out, seg, start, pan, rng.uniform(0.05, 0.13),
                  echoes=[(0.29, 0.25)])
        elif kind == "forge":  # distant hammer: low thump + iron ring
            n = int(0.7 * SR); tt = np.arange(n) / SR
            seg = np.sin(2 * np.pi * 82 * tt) * np.exp(-tt * 14)
            seg += 0.35 * np.sin(2 * np.pi * rng.uniform(1100, 1600) * tt) * np.exp(-tt * 9)
            seg += 0.4 * np.diff(np.concatenate([[0], rng.standard_normal(n)])) \
                * decay_env(n, 0.001, 9.0)
            place(out, seg, start, pan * 0.6, rng.uniform(0.14, 0.26),
                  echoes=[(0.24, 0.22)])
        elif kind == "bell":
            f0 = rng.uniform(520, 780); n = int(rng.uniform(2.2, 3.2) * SR)
            tt = np.arange(n) / SR; seg = np.zeros(n)
            for ratio, g, d in [(0.5, 0.6, 1.1), (1.0, 1.0, 1.6), (1.19, 0.5, 2.2),
                                (1.5, 0.35, 2.8), (2.0, 0.25, 3.6), (2.74, 0.12, 5.0)]:
                seg += g * np.sin(2 * np.pi * f0 * ratio * tt) * np.exp(-tt * d)
            place(out, seg, start, pan, rng.uniform(0.06, 0.12),
                  echoes=[(0.38, 0.3), (0.8, 0.14)])
        elif kind == "stone":  # settling tick / falling pebble
            n = int(rng.uniform(0.06, 0.14) * SR)
            seg = np.diff(rng.standard_normal(n + 1)) * decay_env(n, 0.001, 7.0)
            seg = seg / (np.abs(seg).max() + 1e-9)
            place(out, seg, start, pan, rng.uniform(0.06, 0.16),
                  echoes=[(0.21, 0.3), (0.44, 0.13)])
        elif kind == "thunder":  # far rumble swell, no crack
            n = int(rng.uniform(2.5, 4.0) * SR)
            seg = shaped_noise(rng, 28, 95, slope=-3.0)[:n] * np.hanning(n) ** 1.6
            place(out, seg, start, pan * 0.4, rng.uniform(0.5, 0.9))
        elif kind == "creak":  # dead branch / rope strain
            n = int(rng.uniform(0.5, 1.0) * SR); tt = np.arange(n) / SR
            f0 = rng.uniform(180, 320)
            glide = f0 * (1 - 0.35 * tt / (n / SR)) * (1 + 0.05 * np.sin(2 * np.pi * 9 * tt))
            seg = np.sin(2 * np.pi * np.cumsum(glide) / SR)
            seg += 0.4 * np.sin(6 * np.pi * np.cumsum(glide) / SR)
            seg *= np.hanning(n) ** 1.2
            place(out, seg, start, pan, rng.uniform(0.05, 0.11),
                  echoes=[(0.3, 0.2)])
    return out


def layer_void(rng, base=55.0):
    """Throne void hum: quantized low partials, slow beating, breath swells."""
    t = t_axis(); out = np.zeros((N, 2))
    for ratio, g in [(1.0, 0.55), (1.5, 0.30), (2.0, 0.22), (2.99, 0.10), (4.02, 0.05)]:
        f = qfreq(base * ratio)
        beat = 0.75 + 0.25 * np.sin(2 * np.pi * rng.integers(1, 4) * t / DUR
                                    + rng.uniform(0, 6.28))
        tone = np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28)) * beat * g
        out[:, 0] += tone
        out[:, 1] += np.roll(tone, int(0.017 * SR))
    breath = stereo(rng, lambda: shaped_noise(rng, 240, 1100, slope=-3.0), 0.5)
    out += breath * periodic_env(rng, (1, 2), 0.1, 0.55, power=1.8)[:, None]
    return out


def layer_whistle(rng):
    """Heights: thin wind whistle, slow glide, integer-cycle vibrato."""
    t = t_axis()
    f = 1150 + 260 * np.sin(2 * np.pi * 2 * t / DUR + 1.0) \
        + 90 * np.sin(2 * np.pi * 5 * t / DUR)
    # periodic: 1150*30 is integer cycles and sine glides integrate to zero
    seg = np.sin(2 * np.pi * np.cumsum(f) / SR)
    env = periodic_env(rng, (1, 3, 4), 0.05, 0.5, power=1.7)
    out = np.stack([seg * env, np.roll(seg * env, int(0.009 * SR))], axis=1)
    return out


# ------------------------------------------------------------- region recipes
# (layer builder, gain) — gains are relative; final RMS normalized per region.
def recipe(region, rng):
    R = {
        # عَتَبَة الرَّماد hub: forge, market murmur, braziers, incense, bell
        "hub": lambda: [("wind light", layer_wind(rng, 240, 900, (1, 2, 3), 0.4), 0.35),
                ("forge", layer_material(rng, "forge", 9), 0.85),
                ("market murmur", layer_material(rng, "murmur", 0), 0.55),
                ("flame braziers", layer_flame(rng, 30), 0.55),
                ("incense", layer_incense(rng, 196.0), 0.45),
                ("bell distant", layer_material(rng, "bell", 2), 0.7),
                ("ash hiss", layer_hiss(rng), 0.10)],
        # valley: ash wind, far stream, fauna, ember crackle
        "valley": lambda: [("ash wind", layer_wind(rng, 200, 1100, (1, 2, 4), 0.6), 0.75),
                   ("rumble", layer_rumble(rng), 0.35),
                   ("stream distant", layer_water(rng, laps=5, droplets=6), 0.40),
                   ("crickets", layer_fauna(rng, "cricket", 7), 0.8),
                   ("chirps", layer_fauna(rng, "chirp", 5), 0.9),
                   ("howl far", layer_fauna(rng, "howl", 1), 0.9),
                   ("ember flame", layer_flame(rng, 16), 0.30),
                   ("ash hiss", layer_hiss(rng), 0.16)],
        # forest غابة العُتْمَة: leaf rustle, drips, owl, crickets
        "forest": lambda: [("leaf wind", layer_wind(rng, 500, 2600, (1, 2, 3, 5), 0.65, slope=-1.0), 0.80),
                   ("canopy rumble", layer_rumble(rng, 40, 130), 0.30),
                   ("drips", layer_water(rng, laps=0, droplets=14), 0.55),
                   ("owl", layer_fauna(rng, "owl", 3), 0.9),
                   ("crickets", layer_fauna(rng, "cricket", 9), 0.85),
                   ("chirps", layer_fauna(rng, "chirp", 4), 0.8),
                   ("branch creak", layer_material(rng, "creak", 4), 0.7)],
        # marsh سَبْخَة النُّحاس: laps, bubbles, frogs, reeds
        "marsh": lambda: [("water laps", layer_water(rng, laps=9, droplets=8, bubbles=16), 0.95),
                  ("reed wind", layer_wind(rng, 600, 2200, (2, 3, 5), 0.5, slope=-1.5), 0.45),
                  ("frogs", layer_fauna(rng, "frog", 10), 0.9),
                  ("crickets", layer_fauna(rng, "cricket", 6), 0.7),
                  ("mud rumble", layer_rumble(rng, 30, 90), 0.30)],
        # desert صحراء الصَّهْد: hot gusts, sand hiss, far thunder, ticks
        "desert": lambda: [("hot wind", layer_wind(rng, 260, 1500, (1, 2, 3, 4), 0.75), 0.95),
                   ("sand hiss", layer_hiss(rng, 2200, 7500, (1, 2, 4, 7)), 0.34),
                   ("heat rumble", layer_rumble(rng, 34, 100), 0.38),
                   ("thunder far", layer_material(rng, "thunder", 2), 0.55),
                   ("stone ticks", layer_material(rng, "stone", 6), 0.6),
                   ("insect ticks", layer_fauna(rng, "tick", 8), 0.8)],
        # heights مرتفعات الحديد: thin whistle wind, iron, sparse ticks
        "heights": lambda: [("high wind", layer_wind(rng, 420, 2100, (1, 2, 4, 6), 0.7, slope=-1.0), 0.85),
                    ("whistle", layer_whistle(rng), 0.30),
                    ("iron clinks", layer_material(rng, "iron", 9), 0.9),
                    ("cold rumble", layer_rumble(rng, 36, 105), 0.30),
                    ("stone ticks", layer_material(rng, "stone", 5), 0.55),
                    ("ash hiss", layer_hiss(rng, 3200, 9000), 0.12)],
        # ruins أطلال المدينة الغارقة: water, echo drips, thunder, bell, stone
        "ruins": lambda: [("flood water", layer_water(rng, laps=7, droplets=16,
                                             echo=(0.34, 0.42)), 0.85),
                  ("hollow wind", layer_wind(rng, 180, 800, (1, 2, 3), 0.55), 0.50),
                  ("thunder far", layer_material(rng, "thunder", 3), 0.65),
                  ("bell drowned", layer_material(rng, "bell", 2), 0.65),
                  ("stone settling", layer_material(rng, "stone", 8), 0.8),
                  ("incense faint", layer_incense(rng, 147.0), 0.30)],
        # throne عرش الحِجاب: void hum, braziers, incense, bell
        "throne": lambda: [("void hum", layer_void(rng), 0.95),
                   ("flame braziers", layer_flame(rng, 20, body=(90, 520)), 0.45),
                   ("incense", layer_incense(rng, 164.8), 0.50),
                   ("bell distant", layer_material(rng, "bell", 2), 0.6),
                   ("still air", layer_wind(rng, 140, 560, (1, 2), 0.35), 0.28)],
        # waste أرض البوار: hollow ash wind, creaks, ember, far howl
        "waste": lambda: [("ash wind hollow", layer_wind(rng, 170, 950, (1, 2, 3, 5), 0.7), 0.90),
                  ("ash hiss", layer_hiss(rng, 2600, 8000, (2, 3, 6)), 0.24),
                  ("dead creaks", layer_material(rng, "creak", 6), 0.85),
                  ("ember crackle", layer_flame(rng, 22, body=(90, 480)), 0.38),
                  ("howl far", layer_fauna(rng, "howl", 2), 0.85),
                  ("rumble", layer_rumble(rng, 30, 95), 0.36)],
    }
    return R[region]()


# RMS targets (dBFS): match previous set so existing gain table stays valid;
# ruins raised 1.4 dB from -25.4 (was near-inaudible under music).
TARGET_RMS_DB = {"hub": -22.0, "valley": -21.9, "forest": -22.1, "marsh": -22.0,
                 "desert": -21.9, "heights": -21.8, "ruins": -24.0,
                 "throne": -22.1, "waste": -21.9}
SEEDS = {r: 20270101 + 7919 * i for i, r in enumerate(sorted(TARGET_RMS_DB))}


def build(region):
    rng = np.random.default_rng(SEEDS[region])
    layers = recipe(region, rng)
    mix = sum(g * buf for _, buf, g in layers)
    mix -= mix.mean(axis=0)  # no DC
    # Gentle mid scoop / dark tilt (circular FFT EQ, seamless): ambience sits
    # under music+dialogue instead of masking 500Hz-2kHz at equal RMS.
    freqs = np.fft.rfftfreq(N, 1 / SR)
    logf = np.log2(np.maximum(freqs, 20.0) / 300.0)
    tilt = np.where(logf <= 0, 1.0, 10 ** (-2.6 * logf / 20.0))
    tilt = np.maximum(tilt, 0.30)
    mix = np.stack([np.fft.irfft(np.fft.rfft(mix[:, c]) * tilt, N)
                    for c in range(2)], axis=1)
    # Rotate loop start to the quietest 200ms: PCM stays seamless, and the
    # Vorbis codec boundary lands where a click cannot be heard.
    energy = (mix ** 2).mean(axis=1) + 4.0 * (np.diff(mix, axis=0,
              prepend=mix[-1:]) ** 2).mean(axis=1)
    win = int(0.2 * SR)
    smooth = np.convolve(np.concatenate([energy, energy[:win]]),
                         np.ones(win) / win, mode="valid")[:N]
    mix = np.roll(mix, -int(np.argmin(smooth)), axis=0)
    # Proper circular crossfade (0.25s) at that quiet point: the last samples
    # blend into the head, so the loop join is a normal sample step in PCM
    # and the Vorbis boundary sits in near-silence.
    m = int(0.25 * SR)
    w = (0.5 - 0.5 * np.cos(np.linspace(0, np.pi, m)))[:, None]
    out = np.empty_like(mix)
    out[:N - m] = mix[m:]
    out[N - m:] = mix[N - m:] * (1 - w) + mix[:m] * w
    mix = out
    target = 10 ** (TARGET_RMS_DB[region] / 20)
    for _ in range(6):  # normalize RMS, soft-knee only above ceiling
        rms = np.sqrt((mix ** 2).mean())
        mix *= target / rms
        peak = np.abs(mix).max()
        if peak <= PEAK_CEIL:
            break
        mix = PEAK_CEIL * np.tanh(mix / PEAK_CEIL)
    return mix, [(name, g) for name, _, g in layers]


def encode(mix, path, region):
    pcm = np.clip(mix, -1, 1)
    ints = (pcm * 32767).astype("<i2")
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        tmp = tf.name
    with wave.open(tmp, "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(ints.tobytes())
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", tmp,
                    "-c:a", "libvorbis", "-q:a", "4",
                    "-metadata", f"title=Beyond the Veil ambience {region}",
                    "-metadata", "comment=Original synthesis tools/redesign_ambience.py; "
                                 "seamless 30s loop; no samples",
                    path], check=True)
    os.unlink(tmp)


def measure(path):
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", path,
                                   "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"])
    x = np.frombuffer(raw, dtype=np.float32).reshape(-1, 2).astype(np.float64)
    rms = np.sqrt((x ** 2).mean()); peak = np.abs(x).max()
    seam = np.abs(x[0] - x[-1]).max()
    # seam vs typical sample step: click audibility proxy
    step = np.abs(np.diff(x, axis=0)).mean()
    corr = np.corrcoef(x[:, 0], x[:, 1])[0, 1]
    mono_rms = np.sqrt((x.mean(axis=1) ** 2).mean())
    spec = np.abs(np.fft.rfft(x.mean(axis=1) * np.hanning(len(x)))) ** 2
    fr = np.fft.rfftfreq(len(x), 1 / SR)
    bands = [100 * spec[(fr >= a) & (fr < b)].sum() / spec.sum()
             for a, b in [(0, 120), (120, 500), (500, 2000), (2000, 6000), (6000, 20000)]]
    return dict(dur=len(x) / SR, rms_db=20 * math.log10(rms), peak=peak,
                seam=seam, seam_x=seam / (step + 1e-12), corr=corr,
                mono_db=20 * math.log10(mono_rms / rms), bands=bands,
                size=os.path.getsize(path))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="measure only")
    ap.add_argument("--only", default="")
    args = ap.parse_args()
    regions = [r for r in sorted(TARGET_RMS_DB)
               if not args.only or r in args.only.split(",")]
    for region in regions:
        path = os.path.join(OUT, f"amb_{region}_loop.ogg")
        if not args.check:
            mix, layers = build(region)
            encode(mix, path, region)
            print(f"{region}: layers " + ", ".join(f"{n}@{g}" for n, g in layers))
        m = measure(path)
        print(f"{region:8s} {m['dur']:.2f}s {m['size']//1024}KB RMS {m['rms_db']:.1f}dB "
              f"peak {m['peak']:.3f} seam {m['seam']:.4f} ({m['seam_x']:.1f}x step) "
              f"corr {m['corr']:.2f} mono {m['mono_db']:+.1f}dB bands% "
              + " ".join(f"{b:.0f}" for b in m["bands"]))


if __name__ == "__main__":
    main()

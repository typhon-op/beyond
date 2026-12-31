#!/usr/bin/env python3
"""Restore intro cinematic voices to the SAME narrator voice Lucas approved
in intro-shards-under1mb.mp4 (904KB shards version).

That voice is the raw TTS in tools/intro_shards_voice.mp3, used unprocessed
(raw, over low throne music) in tools/make_intro_shards.py — measured
F0 median ~100Hz, deep adult male. The cinematic per-king files in
intro-cinematic/voice/ are the same voice (F0 ~93-105Hz), but pitch/formant
shifting them (0.48-0.60x rubberband) made them sound wrong/childlike and
Lucas rejected both shifted versions.

Fix: use the king/narrator files RAW — no pitch, no formant, no tempo, no
EQ/echo/compression — the shards mix at matched level (mean -21.7dB vs shards -21.8dB). Only trim+fade at scene windows to avoid overlap, and a limiter for
the mix. Audio-swaps into existing intro.ogv (video copied) and renders
preview mp4 <500KB."""
import subprocess
ROOT = "/home/hatch/workspace/graphic-design-office"
TOTAL = 41.0
# name, delay_ms, window_end_s (trim+fade to avoid overlap)
LINES = [
    ("narr1", 300, 9.45),
    ("k1", 9500, 12.85),
    ("k2", 12900, 15.05),
    ("k3", 15100, 18.15),
    ("k4", 18200, 20.55),
    ("k5", 20600, 23.25),
    ("k6", 23300, 26.05),
    ("k7", 26100, 29.45),
    ("narr2", 29800, 40.9),
]

def audio_filter():
    filt, labels = [], []
    for i, (name, delay, end) in enumerate(LINES):
        dur = end - delay / 1000.0
        filt.append(
            f"[{i+1}:a]aresample=44100,"
            f"atrim=0:{dur:.2f},afade=t=out:st={max(dur-0.25,0):.2f}:d=0.25,"
            f"adelay={delay}|{delay},volume=0.95[v{i}]"
        )
        labels.append(f"[v{i}]")
    mi = len(LINES)
    filt.append(f"[{mi+1}:a]atrim=0:{TOTAL},volume=0.13,"
                f"afade=t=in:d=2,afade=t=out:st={TOTAL-3}:d=3[m]")
    labels.append("[m]")
    filt.append("".join(labels) +
                f"amix=inputs={len(labels)}:duration=longest:normalize=0,"
                f"alimiter=level_in=1:level_out=0.89:limit=0.89:attack=2:release=60:asc=1[a]")
    return ";".join(filt)

def inputs():
    ins = []
    for name, *_ in LINES:
        ins += ["-i", f"{ROOT}/intro-cinematic/voice/{name}.mp3"]
    ins += ["-i", f"{ROOT}/game/assets/audio/mus_throne_loop.ogg"]
    return ins

def run(cmd):
    print(" ".join(cmd[:6]), "...")
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stderr[-3000:])
        raise SystemExit(r.returncode)

SRC = f"{ROOT}/backups/intro-voice-restore-20261229/intro.ogv"
# 1) ogv: copy Theora video, restored raw-voice audio Vorbis 64k
run(["ffmpeg", "-y", "-i", SRC] + inputs() +
    ["-filter_complex", audio_filter(),
     "-map", "0:v", "-map", "[a]", "-c:v", "copy",
     "-c:a", "libvorbis", "-b:a", "64k", "-ac", "1",
     "-t", str(TOTAL), f"{ROOT}/game/assets/video/intro.ogv"])

# 2) preview mp4 <500KB: 480x270, ~62kbps video + 24kbps audio over 41s
run(["ffmpeg", "-y", "-i", SRC] + inputs() +
    ["-filter_complex", audio_filter(),
     "-map", "0:v", "-map", "[a]",
     "-vf", "scale=480:270,fps=20",
     "-c:v", "libx264", "-preset", "slow", "-b:v", "62k",
     "-maxrate", "68k", "-bufsize", "160k", "-pix_fmt", "yuv420p",
     "-c:a", "aac", "-b:a", "24k", "-ac", "1",
     "-movflags", "+faststart",
     "-t", str(TOTAL), f"{ROOT}/shots-intro/intro-cinematic-under500kb.mp4"])
print("done")

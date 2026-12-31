#!/usr/bin/env python3
"""Deepen intro cinematic voices: source TTS sounded childlike because pitch
cut was only 0.72-1.0x. Now narrator 0.60x, kings 0.48-0.58x pitch with
formant shifting down (rubberband default), tempo 0.94x slower regal
delivery, chest EQ + subtle hall echo + compression. Audio-swaps into
existing intro.ogv (video stream copied, visuals/timing unchanged) and
renders preview mp4 <500KB."""
import subprocess
ROOT = "/home/hatch/workspace/graphic-design-office"
TOTAL = 41.0
# name, delay_ms, pitch_factor, window_end_s (trim+fade to avoid overlap)
LINES = [
    ("narr1", 300, 0.60, 9.45),
    ("k1", 9500, 0.54, 12.85),
    ("k2", 12900, 0.57, 15.05),
    ("k3", 15100, 0.51, 18.15),
    ("k4", 18200, 0.56, 20.55),
    ("k5", 20600, 0.53, 23.25),
    ("k6", 23300, 0.58, 26.05),
    ("k7", 26100, 0.48, 29.45),
    ("narr2", 29800, 0.60, 40.9),
]
TEMPO = 0.94  # slower, regal

def audio_filter():
    filt, labels = [], []
    for i, (name, delay, pitch, end) in enumerate(LINES):
        dur = end - delay / 1000.0
        filt.append(
            f"[{i+1}:a]aresample=44100,"
            f"rubberband=tempo={TEMPO}:pitch={pitch}:formant=shifted:pitchq=quality:transients=smooth,"
            f"atrim=0:{dur:.2f},afade=t=out:st={max(dur-0.25,0):.2f}:d=0.25,"
            f"bass=g=7:f=110,equalizer=f=250:t=q:w=1:g=3,"
            f"equalizer=f=2600:t=q:w=1.4:g=1.5,lowpass=f=4600,"
            f"aecho=0.8:0.55:55:0.16,"
            f"acompressor=threshold=-18dB:ratio=3:attack=8:release=180,"
            f"adelay={delay}|{delay},volume=1.5[v{i}]"
        )
        labels.append(f"[v{i}]")
    mi = len(LINES)
    filt.append(f"[{mi+1}:a]atrim=0:{TOTAL},volume=0.13,"
                f"afade=t=in:d=2,afade=t=out:st={TOTAL-3}:d=3[m]")
    labels.append("[m]")
    filt.append("".join(labels) +
                f"amix=inputs={len(labels)}:duration=longest:normalize=0,"
                f"alimiter=limit=0.92[a]")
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

# 1) ogv: copy Theora video from backup, new deep audio Vorbis 64k
run(["ffmpeg", "-y",
     "-i", f"{ROOT}/backups/intro-voices-deep-20261229/intro.ogv"]
    + inputs() +
    ["-filter_complex", audio_filter(),
     "-map", "0:v", "-map", "[a]", "-c:v", "copy",
     "-c:a", "libvorbis", "-b:a", "64k", "-ac", "1",
     "-t", str(TOTAL), f"{ROOT}/game/assets/video/intro.ogv"])

# 2) preview mp4 <500KB: 480x270, ~78kbps video + 28kbps audio over 41s
run(["ffmpeg", "-y",
     "-i", f"{ROOT}/backups/intro-voices-deep-20261229/intro.ogv"]
    + inputs() +
    ["-filter_complex", audio_filter(),
     "-map", "0:v", "-map", "[a]",
     "-vf", "scale=480:270,fps=20",
     "-c:v", "libx264", "-preset", "slow", "-b:v", "62k",
     "-maxrate", "68k", "-bufsize", "160k", "-pix_fmt", "yuv420p",
     "-c:a", "aac", "-b:a", "24k", "-ac", "1",
     "-movflags", "+faststart",
     "-t", str(TOTAL), f"{ROOT}/shots-intro/intro-cinematic-under500kb.mp4"])
print("done")

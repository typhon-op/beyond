#!/usr/bin/env python3
"""Beyond the Veil intro cinematic from existing key art + hub shot.
Renders Ken Burns frames with PIL, pipes to ffmpeg Theora (Godot-native
VideoStreamTheora) + Vorbis audio. Small size: 640x360, 24fps, ~31s, Theora q3 + Vorbis 48k.
Subtitles are overlaid in Godot (crisp Arabic), not burned in.
"""
import subprocess, sys, math, random
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = "/home/hatch/workspace/graphic-design-office"
W, H, FPS = 640, 360, 24  # smallest acceptable: soft cinematic, upscaled in-game
SCENE, FADE = 6.0, 1.0
random.seed(7)

key = Image.open(f"{ROOT}/release/feature_graphic_v04.webp").convert("RGB")  # 2048x992
hub = Image.open(f"{ROOT}/shots-fixremaining/02-hub.png").convert("RGB")    # 1600x900

# (image, crop box start, crop box end) 16:9-ish boxes, slow push/pan
def box(cx, cy, w, img):
    h = w * 9 / 16
    x = min(max(cx - w / 2, 0), img.width - w)
    y = min(max(cy - h / 2, 0), img.height - h)
    return (x, y, x + w, y + h)

SCENES = [
    (key, box(1024, 496, 2048, key), box(1024, 480, 1760, key)),   # full world
    (key, box(330, 560, 1050, key), box(300, 540, 820, key)),      # the smith
    (key, box(1720, 480, 1050, key), box(1750, 460, 820, key)),    # Seventh King
    (key, box(760, 470, 1000, key), box(790, 440, 700, key)),      # tree / veil heart
    (hub, box(800, 450, 1600, hub), box(760, 430, 1280, hub)),     # woke in hub
    (key, box(1024, 430, 1700, key), box(1024, 420, 2048, key)),   # title pull-back
]
TOTAL = SCENE * len(SCENES) - FADE * (len(SCENES) - 1)

def frame_at(t):
    # find scene(s)
    idx = min(int(t // (SCENE - FADE)), len(SCENES) - 1)
    local = t - idx * (SCENE - FADE)
    def render(i, lt):
        img, b0, b1 = SCENES[i]
        p = min(max(lt / SCENE, 0), 1)
        p = p * p * (3 - 2 * p)  # smoothstep
        b = tuple(b0[k] + (b1[k] - b0[k]) * p for k in range(4))
        f = img.crop([int(v) for v in b]).resize((W, H), Image.LANCZOS)
        return f
    f = render(idx, local)
    if local > SCENE - FADE and idx + 1 < len(SCENES):
        a = (local - (SCENE - FADE)) / FADE
        f = Image.blend(f, render(idx + 1, local - (SCENE - FADE)), a)
    # gentle darkening + vignette + letterbox feel via gradient bars
    f = ImageEnhance.Brightness(f).enhance(0.92)
    d = ImageDraw.Draw(f, "RGBA")
    for i in range(46):
        a = int(150 * (1 - i / 46))
        d.line([(0, i), (W, i)], fill=(0, 0, 0, a))
        d.line([(0, H - 1 - i), (W, H - 1 - i)], fill=(0, 0, 0, a))
    # ember motes
    for i in range(26):
        x = (i * 137 + t * (9 + i % 5 * 3)) % W
        y = H - ((i * 89 + t * (14 + i % 7 * 4)) % H)
        r = 1 + (i % 3)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 150, 60, 110))
    # fade from/to black
    if t < 0.8:
        f = Image.blend(Image.new("RGB", (W, H)), f, t / 0.8)
    if t > TOTAL - 1.0:
        f = Image.blend(f, Image.new("RGB", (W, H)), (t - (TOTAL - 1.0)) / 1.0)
    return f

def encode(out, qv, abitrate="48k"):
    cmd = ["ffmpeg", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24",
           "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-i", f"{ROOT}/game/assets/audio/mus_throne_loop.ogg",
           "-i", f"{ROOT}/game/assets/audio/sfx_boss_intro_throne.wav",
           "-filter_complex",
           f"[1:a]atrim=0:{TOTAL},afade=t=in:d=1.5,afade=t=out:st={TOTAL-2}:d=2,volume=0.85[m];"
           f"[2:a]adelay=10500|10500,volume=0.7[s];[m][s]amix=inputs=2:duration=first[a]",
           "-map", "0:v", "-map", "[a]",
           "-c:v", "libtheora", "-q:v", str(qv), "-pix_fmt", "yuv420p",
           "-c:a", "libvorbis", "-b:a", abitrate, "-ac", "2",
           "-t", str(TOTAL), out]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.DEVNULL)
    n = int(TOTAL * FPS)
    for i in range(n):
        p.stdin.write(frame_at(i / FPS).tobytes())
    p.stdin.close(); p.wait()
    print(out, "rc", p.returncode)

if __name__ == "__main__":
    encode(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 5)
    print("duration", TOTAL)

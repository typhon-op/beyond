#!/usr/bin/env python3
"""Qatir hub sprite v05: 3/4 top-down re-render (Lucas perspective spec).

Preferred source is the AI re-render in tools/qatir-gen/ (camera ~40deg
down: top of head/shoulders prominent, torso foreshortened, legs short).
White background is flood-removed, figure fitted into 128x160 with feet
on the bottom edge. Displayed at 0.5 scale = 64x80 world px; node origin
sits at the feet for y-sorting. Falls back to a perspective warp of v04
if the re-render is missing.
"""
from PIL import Image, ImageFilter
import glob
import os
from collections import deque

ROOT = os.path.expanduser("~/workspace/graphic-design-office/")
DST = ROOT + "game/assets/sprites/btv_npc_qatir_idle_v05.png"
W, H = 128, 160


def remove_white_bg(im):
    im = im.convert("RGBA")
    w, h = im.size
    px = im.load()
    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.append((x, 0)); q.append((x, h - 1))
    for y in range(h):
        q.append((0, y)); q.append((w - 1, y))
    while q:
        x, y = q.popleft()
        i = y * w + x
        if seen[i]:
            continue
        seen[i] = 1
        r, g, b, a = px[x, y]
        if r > 235 and g > 235 and b > 235:
            px[x, y] = (r, g, b, 0)
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                    q.append((nx, ny))
    # feather near-white fringe
    alpha = im.getchannel("A").filter(ImageFilter.GaussianBlur(1.2))
    im.putalpha(alpha)
    return im


def main():
    gens = sorted(glob.glob(ROOT + "tools/qatir-gen/*.webp"))
    if gens:
        fig = remove_white_bg(Image.open(gens[-1]))
        fig = fig.crop(fig.getchannel("A").getbbox())
    else:
        fig = Image.open(ROOT + "game/assets/sprites/btv_npc_qatir_idle_v04.png").convert("RGBA")
        fig = fig.crop(fig.getchannel("A").getbbox())
        fig = fig.resize((fig.width, int(fig.height * 0.82)), Image.LANCZOS)
    # fit into 120x156, feet grounded on bottom edge (y=H-2)
    scale = min(120 / fig.width, 156 / fig.height)
    nw, nh = max(1, round(fig.width * scale)), max(1, round(fig.height * scale))
    fig = fig.resize((nw, nh), Image.LANCZOS)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.alpha_composite(fig, ((W - nw) // 2, H - 2 - nh))
    out.save(DST)
    print(DST, out.size, out.getchannel("A").getbbox())


if __name__ == "__main__":
    main()

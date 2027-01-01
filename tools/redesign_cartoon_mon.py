#!/usr/bin/env python3
"""Redesign cartoon-flat monsters with new hand-painted silhouettes.

Species: jamra_zahifa, nafikh_aljamr, saratan_alnuhas, ayn_alzill,
raqis_aldukhan. New alpha geometry (not surface repaint): irregular
organic masses, tapered limbs, layered glazes, ink contour, rim light,
brush grain. Deterministic. Canvas 128x128, anchor feet near y=112.
Frames: idle, move_1, move_2, telegraph, hurt, death (v04 runtime set).
"""
import math, os, random, shutil
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
SPR = os.path.join(ROOT, "game/assets/sprites")
BACKUP = os.path.join(ROOT, "backups/pre-cartoon-fix-20270101")
S = 4  # supersample
W = 128 * S

def blob(cx, cy, rx, ry, seed, wob=0.16, n=26, squash_bottom=0.0):
    r = random.Random(seed); pts = []
    ph = [r.uniform(0, 6.28) for _ in range(3)]
    for i in range(n):
        a = 2 * math.pi * i / n
        k = 1 + wob * (0.55*math.sin(3*a+ph[0]) + 0.3*math.sin(5*a+ph[1]) + 0.15*math.sin(8*a+ph[2]))
        x = cx + rx * k * math.cos(a); y = cy + ry * k * math.sin(a)
        if squash_bottom and y > cy: y = cy + (y-cy)*(1-squash_bottom)
        pts.append((x, y))
    return pts

def tapered(draw, pts, w0, w1, fill):
    """Tapered limb/tendril along polyline pts."""
    for i in range(len(pts)-1):
        t = i / max(1, len(pts)-2) if len(pts) > 2 else 0
        w = w0 + (w1-w0)*t
        draw.line([pts[i], pts[i+1]], fill=fill, width=max(2, int(w)))
        r = w/2; x, y = pts[i]
        draw.ellipse([x-r, y-r, x+r, y+r], fill=fill)
    x, y = pts[-1]; r = max(2, w1/2)
    draw.ellipse([x-r, y-r, x+r, y+r], fill=fill)

def flame_tongue(cx, base_y, h, w, lean, seed):
    r = random.Random(seed); pts_l, pts_r = [], []
    for i in range(13):
        t = i/12
        x = cx + lean*t*t + 14*math.sin(t*5+seed)
        y = base_y - h*t
        ww = w * math.sin(math.pi*min(1, t*1.15)) * (1-t*0.75) + 2
        pts_l.append((x-ww, y)); pts_r.append((x+ww, y))
    return pts_l + pts_r[::-1]

class Canvas:
    def __init__(self):
        self.im = Image.new("RGBA", (W, W), (0,0,0,0))
        self.d = ImageDraw.Draw(self.im)
    def poly(self, pts, fill): self.d.polygon(pts, fill=fill)
    def ell(self, box, fill): self.d.ellipse(box, fill=fill)
    def limb(self, pts, w0, w1, fill): tapered(self.d, pts, w0, w1, fill)
    def glow(self, cx, cy, r, color):
        g = Image.new("RGBA", (W, W), (0,0,0,0)); gd = ImageDraw.Draw(g)
        gd.ellipse([cx-r, cy-r, cx+r, cy+r], fill=color+(150,))
        self.im.alpha_composite(g.filter(ImageFilter.GaussianBlur(r*0.55)))
        self.d = ImageDraw.Draw(self.im)

# ---------- species (pose: bob, lean, phase, flare) ----------
def jamra(c, bob, lean, ph, flare):
    cx, gy = 256+lean, 448+bob
    # trailing flame wisps behind
    for i, (dx, h, col) in enumerate([(-95,150,(120,32,10,255)),(90,170,(140,40,8,255)),
                                      (-45,210,(170,60,12,255)),(40,235,(190,80,16,255))]):
        c.poly(flame_tongue(cx+dx, gy-40, h*(1+0.25*flare), 44, dx*0.5, 11+i), col)
    # molten rock mound body
    c.poly(blob(cx, gy-125, 138, 128, 21, 0.13, squash_bottom=0.25), (84,44,28,255))
    c.poly(blob(cx-18, gy-125, 96, 82, 22, 0.15), (104,52,28,255))
    c.poly(blob(cx-30, gy-150, 62, 52, 23, 0.18), (138,70,30,255))
    # basalt plates
    r = random.Random(31)
    for i in range(16):
        x = cx + r.uniform(-105, 105); y = gy - r.uniform(35, 185)
        if ((x-cx)/125)**2 + ((y-(gy-100))/105)**2 < 0.92:
            c.poly(blob(x, y, r.uniform(20,42), r.uniform(13,26), 40+i, 0.3, 9),
                   r.choice([(52,34,30,255),(88,48,32,255),(64,40,34,255)]))
    # glowing fissures
    for i in range(9):
        x = cx + r.uniform(-90, 70); y = gy - r.uniform(45, 175)
        pts = [(x + j*16 + r.uniform(-7,7), y + j*r.uniform(4,13)) for j in range(4)]
        c.limb(pts, 9, 3, (255,122,26,255)); c.limb(pts, 4, 1.5, (255,205,90,255))
    # claw limbs crawling
    for sgn, p in [(-1, ph), (1, -ph)]:
        sx, sy = cx+sgn*105, gy-55
        ex, ey = cx+sgn*(150+18*p), gy-18-14*abs(p)
        c.limb([(sx,sy),(cx+sgn*140,gy-70),(ex,ey)], 34, 15, (60,34,28,255))
        for k in range(3):
            c.limb([(ex,ey),(ex+sgn*(26-k*6), ey+10+k*7)], 9, 2, (30,22,22,255))
    # recessed ember eyes + maw glow (no cartoon face)
    for dx in (-38, 34):
        c.glow(cx+dx, gy-138, 20+10*flare, (255,140,30))
        c.ell([cx+dx-16, gy-152, cx+dx+16, gy-124], (255,190,70,255))
    c.poly(blob(cx-2, gy-92, 46, 15, 55, 0.35, 12), (40,16,10,255))
    c.poly(blob(cx-2, gy-94, 34, 8, 56, 0.4, 12), (255,110,24,255))
    for i in range(7):  # teeth shards
        x = cx-36+i*12
        c.poly([(x,gy-102),(x+7,gy-102),(x+3,gy-86)], (226,205,180,255))

def nafikh(c, bob, lean, ph, flare):
    cx, gy = 256+lean, 448+bob
    # smokeless flame body: hunched teardrop layers (deep blue-teal jinn flame)
    for h, w, col, sd in [(330,150,(16,44,74,255),61),(300,124,(22,74,112,255),62),
                          (255,94,(30,110,150,255),63),(200,62,(64,160,190,255),64)]:
        c.poly(flame_tongue(cx, gy-30, h*(1+0.12*flare), w, 34+lean, sd), col)
    # bronze bellows ribs across torso
    for i in range(6):
        y = gy-88-i*34; wdt = 96-i*11
        c.d.arc([cx-wdt, y-30, cx+wdt, y+34], 15, 165, fill=(150,96,44,255), width=13)
        c.d.arc([cx-wdt, y-34, cx+wdt, y+30], 15, 165, fill=(196,138,66,255), width=5)
    # long wispy arms ending in ember claws
    for sgn, p in [(-1, ph), (1, -ph)]:
        sx, sy = cx+sgn*78, gy-215
        ex, ey = cx+sgn*(158+20*p), gy-120-26*flare-16*p
        c.limb([(sx,sy),(cx+sgn*138,gy-185),(ex,ey)], 40, 13, (20,66,102,255))
        c.limb([(sx,sy),(cx+sgn*132,gy-190),(ex,ey)], 18, 6, (52,140,178,255))
        for k in range(3):
            c.limb([(ex,ey),(ex+sgn*(30-k*7),ey+16+k*9)], 8, 2, (255,150,50,255))
    # head: flame crown + bronze nozzle mask
    hy = gy-322-14*flare
    for i, dx in enumerate((-44,-15,16,46)):
        c.poly(flame_tongue(cx+28+dx, hy+36, 92+((i*37)%40), 24, dx*0.7, 70+i),
               (36,120,164,255) if i%2 else (22,82,124,255))
    c.poly(blob(cx+26, hy, 52, 58, 77, 0.14), (24,60,92,255))
    c.poly(blob(cx+34, hy+16, 34, 30, 78, 0.2), (122,78,40,255))  # nozzle
    c.ell([cx+44, hy+8, cx+72, hy+34], (46,28,18,255))
    c.glow(cx+58, hy+21, 15+12*flare, (255,140,40))
    for dx in (-16, 22):  # ember eyes
        c.glow(cx+26+dx, hy-14, 13, (255,160,50))
        c.ell([cx+20+dx, hy-20, cx+32+dx, hy-8], (255,205,95,255))
    # ember belt sparks
    r = random.Random(80)
    for i in range(12):
        x, y = cx+r.uniform(-80,80), gy-r.uniform(40,270)
        c.ell([x-4,y-4,x+4,y+4], (255,170,60,220))

def saratan(c, bob, lean, ph, flare):
    cx, gy = 250+lean, 448+bob
    # jointed legs (far side dark)
    for i in range(4):
        for sgn, dark in [(-1, True), (1, False)]:
            p = ph if (i%2==0) else -ph
            sx, sy = cx+sgn*62, gy-78-i*8
            kx, ky = cx+sgn*(128+i*8), gy-118-i*16
            ex, ey = cx+sgn*(158+i*10+14*p), gy-8-10*abs(p)
            col = (84,48,30,255) if dark else (128,74,40,255)
            c.limb([(sx,sy),(kx,ky),(ex,ey)], 26, 9, col)
    # scorpion tail curving over back
    tail = [(cx+86,gy-120),(cx+150,gy-190),(cx+150,gy-282),(cx+96,gy-332-18*flare)]
    c.limb(tail, 66, 30, (110,62,34,255))
    for t in (0.25,0.5,0.75):  # segment bands
        i = int(t*3); x, y = tail[min(i,3)]
        c.ell([x-24,y-16,x+24,y+16], (150,92,48,255))
    c.poly([(cx+96,gy-332-18*flare),(cx+58,gy-372-24*flare),(cx+118,gy-358-20*flare)],
           (196,128,58,255))  # stinger
    c.glow(cx+66, gy-362-22*flare, 14+10*flare, (120,220,190))
    # segmented copper carapace
    c.poly(blob(cx, gy-128, 136, 100, 91, 0.10, squash_bottom=0.2), (104,58,32,255))
    for i in range(5):
        x = cx-78+i*40
        c.poly(blob(x, gy-138+abs(i-2)*12, 34, 58-abs(i-2)*7, 92+i, 0.16),
               [(138,80,42,255),(158,94,48,255),(126,70,38,255)][i%3])
    r = random.Random(95)  # verdigris patina + rivets
    for i in range(26):
        x, y = cx+r.uniform(-105,105), gy-r.uniform(60,195)
        if ((x-cx)/118)**2+((y-(gy-120))/84)**2 < 0.95:
            c.poly(blob(x,y,r.uniform(8,24),r.uniform(6,15),100+i,0.4,8),
                   r.choice([(70,140,124,200),(92,164,140,180),(210,150,80,255)]))
    # big asymmetric claw (left) + small claw (right)
    c.limb([(cx-92,gy-105),(cx-150,gy-140-16*flare)], 42, 30, (120,68,38,255))
    c.poly(blob(cx-168, gy-168-20*flare, 52, 62, 110, 0.18), (152,90,46,255))
    c.poly([(cx-196,gy-205-20*flare),(cx-150,gy-238-26*flare),(cx-140,gy-178-20*flare)],
           (178,110,54,255))
    c.poly([(cx-150,gy-150-20*flare),(cx-104,gy-176-22*flare),(cx-132,gy-118-18*flare)],
           (140,82,42,255))
    c.limb([(cx+92,gy-95),(cx+142,gy-118)], 30, 18, (116,66,38,255))
    c.poly(blob(cx+156, gy-132, 30, 36, 111, 0.2), (146,86,46,255))
    # eye stalks
    for dx in (-30, 26):
        c.limb([(cx+dx,gy-185),(cx+dx*1.3,gy-232)], 13, 9, (96,54,32,255))
        c.glow(cx+dx*1.3, gy-240, 13, (140,230,200))
        c.ell([cx+dx*1.3-9, gy-249, cx+dx*1.3+9, gy-231], (30,26,24,255))
        c.ell([cx+dx*1.3-4, gy-245, cx+dx*1.3+3, gy-238], (190,255,230,255))

def ayn(c, bob, lean, ph, flare):
    cx, gy = 256+lean, 440+bob  # hovering
    # tattered shadow cloak mass (no goblin body)
    pts = []
    for i in range(30):
        a = 2*math.pi*i/30
        rr = 1 + 0.14*math.sin(4*a+1.2) + 0.08*math.sin(7*a)
        x = cx + 112*rr*math.cos(a)
        y = gy-168 + 158*rr*math.sin(a)
        if y > gy-60:  # ragged hem spikes
            y += 34*abs(math.sin(i*2.7)) * (1+0.3*ph)
        pts.append((x, y))
    c.poly(pts, (34,24,52,255))
    c.poly(blob(cx-14, gy-196, 82, 112, 121, 0.16), (52,36,78,255))
    c.poly(blob(cx-26, gy-238, 54, 72, 122, 0.18), (72,50,102,255))
    # smoke tendril arms
    for sgn, p in [(-1, ph), (1, -ph)]:
        ex, ey = cx+sgn*(162+16*p), gy-120-30*flare
        c.limb([(cx+sgn*74,gy-215),(cx+sgn*140,gy-185+18*p),(ex,ey)], 38, 10, (44,30,68,255))
        for k in range(3):
            c.limb([(ex,ey),(ex+sgn*(24-k*6),ey+22+k*10)], 8, 2, (96,70,140,255))
    # the great eye in darkness
    ey_ = gy-222
    c.poly(blob(cx, ey_, 66, 50, 130, 0.12), (16,12,26,255))
    c.ell([cx-52, ey_-40, cx+52, ey_+40], (222,214,196,255))
    c.ell([cx-52, ey_-40, cx+52, ey_+40], (0,0,0,0))
    iris_r = 30+7*flare
    c.ell([cx-iris_r, ey_-iris_r, cx+iris_r, ey_+iris_r], (122,62,150,255))
    c.ell([cx-15, ey_-24, cx+15, ey_+24], (10,8,16,255))  # vertical pupil
    c.ell([cx-20, ey_-30, cx-6, ey_-16], (255,250,235,255))
    r = random.Random(135)  # veins
    for i in range(10):
        a = r.uniform(0, 6.28)
        c.limb([(cx+50*math.cos(a), ey_+38*math.sin(a)),
                (cx+30*math.cos(a), ey_+24*math.sin(a))], 3, 1.5, (168,84,84,200))
    # lid shadow top/bottom
    c.poly(blob(cx, ey_-46, 62, 22, 131, 0.2, 14), (40,28,60,255))
    c.poly(blob(cx, ey_+48, 56, 18, 132, 0.2, 14), (40,28,60,255))
    for i in range(9):  # drifting shadow motes
        x, y = cx+r.uniform(-150,150), gy-r.uniform(20,320)
        c.ell([x-5,y-5,x+5,y+5], (150,120,200,160))

def raqis(c, bob, lean, ph, flare):
    cx, gy = 256+lean, 448+bob
    # swirling smoke column skirt
    for i in range(7):
        t = i/6; y = gy-24-i*36; wdt = 104-i*10
        sway = 26*math.sin(t*4.2+ph*1.4)
        c.poly(blob(cx+sway, y, wdt, 34, 140+i, 0.22, 18),
               [(66,52,84,235),(84,64,104,235),(54,42,72,235)][i%3])
    # torso of smoke ribbons
    c.poly(blob(cx+8, gy-292, 56, 74, 150, 0.16), (96,74,118,255))
    c.poly(blob(cx-4, gy-316, 40, 52, 151, 0.18), (122,96,142,255))
    for i in range(5):  # ribbon wraps
        y = gy-252-i*30
        c.d.arc([cx-58+i*4, y-24, cx+66-i*4, y+30], 10, 175,
                fill=(168,132,182,255), width=9)
    # raised dancer arms (smoke, ember fingertips)
    for sgn, p in [(-1, 1), (1, -1)]:
        raise_ = 46*flare + (18 if sgn < 0 else -6)
        ex, ey = cx+sgn*138, gy-372-raise_
        c.limb([(cx+sgn*44,gy-322),(cx+sgn*112,gy-330-raise_*0.4),(ex,ey)],
               30, 11, (104,80,128,255))
        c.glow(ex, ey, 15, (255,170,80))
        for k in range(3):
            c.limb([(ex,ey),(ex+sgn*(20-k*6),ey-18+k*8)], 7, 2, (226,190,220,255))
    # veiled head: smoke hair mass, ember eyes, no flat face
    hy = gy-392-10*flare
    c.poly(blob(cx+4, hy, 50, 58, 160, 0.15), (58,44,76,255))
    for i, dx in enumerate((-42,-20,22,44)):
        c.poly(flame_tongue(cx+dx, hy+52, 118, 20, dx*0.8, 161+i), (74,56,96,235))
    c.poly(blob(cx+6, hy+4, 34, 42, 165, 0.14), (196,168,178,255))  # pale veil face
    c.poly(blob(cx+6, hy+26, 32, 22, 166, 0.2, 14), (110,84,132,235))  # veil cloth
    for dx in (-15, 15):
        c.glow(cx+6+dx, hy-4, 11, (255,180,90))
        c.ell([cx+dx-1, hy-9, cx+dx+13, hy+1], (70,36,30,255))
    # ember jewelry chain
    r = random.Random(170)
    for i in range(9):
        a = math.pi*(0.15+0.7*i/8)
        x, y = cx+52*math.cos(a), gy-330+40*math.sin(a)
        c.ell([x-5,y-5,x+5,y+5], (255,186,84,255))
    for i in range(12):
        x, y = cx+r.uniform(-130,130), gy-r.uniform(30,360)
        c.ell([x-4,y-4,x+4,y+4], (210,180,220,150))

SPECIES = {"jamra_zahifa": jamra, "nafikh_aljamr": nafikh,
           "saratan_alnuhas": saratan, "ayn_alzill": ayn,
           "raqis_aldukhan": raqis}
POSES = {  # bob, lean, phase, flare
    "idle": (0, 0, 0.0, 0.0), "move_1": (-8, 7, 1.0, 0.1),
    "move_2": (5, -6, -1.0, 0.1), "telegraph": (-14, 0, 0.4, 1.0),
    "hurt": (8, -16, -0.5, 0.3), "death": (26, 10, 0.0, -0.4)}

def paint_finish(im, seed, hurt=False, death=False):
    """Glazes, brush grain, ink contour, rim light clipped to alpha."""
    r = np.random.RandomState(seed)
    a = np.array(im).astype(np.float32)
    alpha = a[:, :, 3:4] / 255.0
    # multi-scale noise glaze
    noise = np.zeros((W, W), np.float32)
    for scale, amp in [(32, 0.16), (96, 0.11), (256, 0.07)]:
        n = r.rand(scale, scale).astype(np.float32)
        n = np.array(Image.fromarray((n*255).astype(np.uint8)).resize((W, W), Image.BICUBIC),
                     np.float32)/255.0
        noise += (n-0.5)*2*amp
    # top-left light
    yy, xx = np.mgrid[0:W, 0:W]
    light = 1.28 - 0.22*(xx/W) - 0.14*(yy/W)
    a[:, :, :3] *= (light + noise)[:, :, None]
    if hurt: a[:, :, 0] = a[:, :, 0]*0.75 + 95; a[:, :, 1:] *= 0.62
    if death:
        grey = a[:, :, :3].mean(2, keepdims=True)
        a[:, :, :3] = a[:, :, :3]*0.35 + grey*0.45
        holes = r.rand(W//16, W//16)
        holes = np.array(Image.fromarray((holes*255).astype(np.uint8)).resize((W, W), Image.BICUBIC),
                         np.float32)/255.0
        a[:, :, 3] *= np.clip((holes-0.28)*2.2, 0, 1)
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
    # brush strokes inside silhouette
    mask = im.split()[3]
    strokes = Image.new("RGBA", (W, W), (0,0,0,0)); sd = ImageDraw.Draw(strokes)
    rnd = random.Random(seed+7)
    for i in range(900):
        x, y = rnd.uniform(40, W-40), rnd.uniform(40, W-40)
        ln, ang = rnd.uniform(14, 52), rnd.uniform(-0.7, 0.7) + (0 if rnd.random()<0.7 else 1.57)
        col = rnd.choice([(255,235,210,26),(20,14,24,34),(255,180,110,22),(150,180,220,20)])
        sd.line([(x, y), (x+ln*math.cos(ang), y+ln*math.sin(ang))], fill=col,
                width=rnd.randint(3, 8))
    strokes.putalpha(Image.composite(strokes.split()[3], Image.new("L", (W, W), 0), mask))
    im.alpha_composite(strokes)
    # ink contour + rim from alpha edge
    al = np.array(mask)
    er = np.array(mask.filter(ImageFilter.MinFilter(9)))
    edge = (al > 40) & (er < 40)
    arr = np.array(im).astype(np.float32)
    rim = np.zeros_like(edge); rim[6:, 6:] = edge[:-6, :-6] & ~edge[6:, 6:]
    # rim on top-left facing edge: edge pixels with transparency above/left
    trans = al < 40
    rim2 = edge.copy(); rim2[1:, 1:] &= trans[:-1, 1:] | trans[1:, :-1]
    arr[edge, :3] *= 0.42
    arr[rim2, :3] = arr[rim2, :3]*0.35 + np.array([255, 196, 130], np.float32)*0.65
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")

def render(name, frame):
    bob, lean, ph, flare = POSES[frame]
    c = Canvas(); SPECIES[name](c, bob, lean, ph, flare)
    seed = abs(hash((name, frame))) % 100000
    im = paint_finish(c.im, seed, hurt=(frame == "hurt"), death=(frame == "death"))
    if frame == "death":  # sink + flatten
        im = im.resize((W, int(W*0.78)), Image.LANCZOS)
        base = Image.new("RGBA", (W, W), (0,0,0,0)); base.alpha_composite(im, (0, W-im.height))
        im = base
    k = 1.02 if name == 'raqis_aldukhan' else 1.18
    big = im.resize((int(W*k), int(W*k)), Image.LANCZOS)
    base = Image.new("RGBA", (W, W), (0,0,0,0))
    base.alpha_composite(big, ((W-big.width)//2, W-big.height+18))
    return base.resize((128, 128), Image.LANCZOS)

def main():
    os.makedirs(BACKUP, exist_ok=True)
    shots = os.path.join(ROOT, "shots-cartoon-fix"); os.makedirs(shots, exist_ok=True)
    cols = list(POSES); rows = list(SPECIES)
    for tag in ("before", "after"):
        sheet = Image.new("RGB", (len(cols)*150, len(rows)*168), (24,20,28))
        d = ImageDraw.Draw(sheet)
        for ri, name in enumerate(rows):
            for ci, frame in enumerate(cols):
                if tag == "before":
                    p = os.path.join(SPR, f"btv_mon_{name}_{frame}_v04.png")
                    im = Image.open(p).convert("RGBA") if os.path.exists(p) else Image.new("RGBA",(128,128))
                else:
                    im = render(name, frame)
                x, y = ci*150+11, ri*168+6
                sheet.paste(im, (x, y), im)
                d.text((x, y+132), f"{name[:14]} {frame}", fill=(255,255,255))
        sheet.save(os.path.join(shots, f"{tag}.jpg"), quality=90)
    count = 0
    for name in rows:
        for frame in cols:
            p = os.path.join(SPR, f"btv_mon_{name}_{frame}_v04.png")
            if os.path.exists(p) and not os.path.exists(os.path.join(BACKUP, os.path.basename(p))):
                shutil.copy2(p, BACKUP)
            render(name, frame).save(p); count += 1
    print(f"redesigned {count} frames, backup {BACKUP}, sheets {shots}")

if __name__ == "__main__":
    main()

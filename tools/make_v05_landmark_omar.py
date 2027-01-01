#!/usr/bin/env python3
"""V05 valley landmark/bridge props repaint (Omar).
Deterministic PIL, supersampled x8 then downscaled for a painted finish
matching the hero sprite (smooth shading, dark outline, warm copper/ember
against basalt + black iron). No medieval timber.
In-place, same filename/size:
  btv_prop_chain_anchor_v01.png 32x32 (scaled 7x in valley as landmark)
  btv_prop_bridge_gate_v01.png  64x64
  btv_prop_bridge_rail_v01.png  32x32
Backups: shots-v05/before/   Contact sheet: shots-v05/omar-sheet.png
"""
import math, os, random, shutil
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "game/assets/sprites")
BEFORE = os.path.join(ROOT, "shots-v05/before")
SS = 8  # supersample

# palette: basalt / black iron / copper / ember / patina
INK   = (18, 17, 22, 255)
BAS_D = (38, 42, 52, 255); BAS_M = (70, 78, 92, 255); BAS_L = (110, 120, 136, 255)
BAS_XL= (118, 128, 144, 255)
IRON_D= (24, 24, 29, 255); IRON_M= (48, 49, 56, 255); IRON_L= (96, 99, 108, 255)
COP_D = (110, 56, 26, 255); COP_M = (176, 106, 50, 255); COP_L = (224, 154, 82, 255)
COP_XL= (244, 196, 122, 255)
PAT   = (63, 138, 125, 255)
EMB_D = (178, 52, 16, 255); EMB_M = (255, 122, 38, 255); EMB_L = (255, 210, 122, 255)

def canvas(w, h): return Image.new("RGBA", (w*SS, h*SS), (0,0,0,0))
def S(v): return v*SS
def pts(p): return [(S(x), S(y)) for x, y in p]

def poly(d, p, fill, outline=INK, ow=0.55):
    d.polygon(pts(p), fill=fill)
    if outline: d.line(pts(p)+[pts(p)[0]], fill=outline, width=max(1,int(S(ow))), joint="curve")

def rect(d, box, fill, outline=INK, ow=0.5):
    d.rectangle([S(box[0]),S(box[1]),S(box[2]),S(box[3])], fill=fill,
                outline=outline, width=max(1,int(S(ow))) if outline else 1)

def ell(d, box, fill, outline=INK, ow=0.5):
    d.ellipse([S(box[0]),S(box[1]),S(box[2]),S(box[3])], fill=fill,
              outline=outline, width=max(1,int(S(ow))) if outline else 1)

def line(d, p, fill, w=0.7):
    d.line(pts(p), fill=fill, width=max(1,int(S(w))), joint="curve")

def speckle(img, seed, n, colors, alpha=70):
    """Painted stone grain only where already opaque."""
    rng = random.Random(seed)
    ov = Image.new("RGBA", img.size, (0,0,0,0)); d = ImageDraw.Draw(ov)
    for _ in range(n):
        x, y = rng.uniform(0, img.width), rng.uniform(0, img.height)
        r = rng.uniform(0.6, 2.2)*SS/4
        c = rng.choice(colors)
        d.ellipse([x-r, y-r*0.7, x+r, y+r*0.7], fill=c[:3]+(alpha,))
    mask = img.split()[3]
    ov.putalpha(Image.composite(ov.split()[3], Image.new("L", img.size, 0), mask))
    img.alpha_composite(ov)

def vgrad(img, top=(255,240,210,26), bot=(0,0,10,60)):
    """Warm light from top, shade at base, clipped to silhouette."""
    g = Image.new("RGBA", img.size)
    for y in range(img.height):
        t = y/img.height
        c = tuple(int(top[i]+(bot[i]-top[i])*t) for i in range(4))
        ImageDraw.Draw(g).line([(0,y),(img.width,y)], fill=c)
    g.putalpha(Image.composite(g.split()[3], Image.new("L", img.size, 0), img.split()[3]))
    img.alpha_composite(g)

def ember_disc(img, cx, cy, r):
    """Copper seal ring + glowing ember core + rune ticks. Drawn last."""
    glow = Image.new("RGBA", img.size, (0,0,0,0)); gd = ImageDraw.Draw(glow)
    ell(gd, (cx-r*1.55, cy-r*1.55, cx+r*1.55, cy+r*1.55), EMB_M[:3]+(70,), outline=None)
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(S(r*0.55))))
    d = ImageDraw.Draw(img)
    ell(d, (cx-r, cy-r, cx+r, cy+r), COP_D, ow=0.5)
    ell(d, (cx-r*0.82, cy-r*0.82, cx+r*0.82, cy+r*0.82), COP_M, outline=None)
    ell(d, (cx-r*0.62, cy-r*0.62, cx+r*0.62, cy+r*0.62), EMB_D, ow=0.35)
    ell(d, (cx-r*0.42, cy-r*0.42, cx+r*0.42, cy+r*0.42), EMB_M, outline=None)
    ell(d, (cx-r*0.2, cy-r*0.24, cx+r*0.2, cy+r*0.16), EMB_L, outline=None)
    for a in range(0, 360, 45):  # seal ticks
        x1, y1 = cx+math.cos(math.radians(a))*r*0.7, cy+math.sin(math.radians(a))*r*0.7
        x2, y2 = cx+math.cos(math.radians(a))*r*0.9, cy+math.sin(math.radians(a))*r*0.9
        line(d, [(x1,y1),(x2,y2)], COP_XL, 0.32)

def chain(d, p0, p1, sag, link=1.05, seed=1):
    """Heavy black-iron chain along a sagging quadratic curve."""
    rng = random.Random(seed)
    n = max(4, int(math.dist(p0, p1)/ (link*0.78)))
    for i in range(n+1):
        t = i/n
        x = (1-t)**2*p0[0] + 2*(1-t)*t*((p0[0]+p1[0])/2) + t*t*p1[0]
        y = (1-t)**2*p0[1] + 2*(1-t)*t*((p0[1]+p1[1])/2 + sag) + t*t*p1[1]
        w, h = (link, link*0.62) if i % 2 == 0 else (link*0.62, link)
        ell(d, (x-w/2, y-h/2, x+w/2, y+h/2), IRON_D, outline=IRON_L, ow=0.30)
        # top-left iron glint
        d.arc([S(x-w/2),S(y-h/2),S(x+w/2),S(y+h/2)], 150, 300,
              fill=IRON_L, width=max(1,int(S(0.22))))

def finish(img, w, h, seed):
    speckle(img, seed, 700, [BAS_L, BAS_D, COP_M, PAT], alpha=30)
    vgrad(img)
    return img.resize((w, h), Image.LANCZOS)

# ---------------------------------------------------------------- anchor 32
def anchor():
    img = canvas(32, 32); d = ImageDraw.Draw(img)
    # ground shadow
    ell(d, (3.5, 28.6, 28.5, 31.6), (0,0,0,110), outline=None)
    # anchor fluke arms sweeping up from base (reads ANCHOR at 7x)
    for sgn in (-1, 1):
        cx = 16
        arm = [(cx+sgn*1.6,24.5),(cx+sgn*7.5,26.8),(cx+sgn*11.2,23.2),
               (cx+sgn*11.6,19.6),(cx+sgn*8.6,21.8),(cx+sgn*4.6,22.6),(cx+sgn*1.6,21.8)]
        poly(d, arm, IRON_M, ow=0.6)
        poly(d, [(cx+sgn*2.2,23.4),(cx+sgn*7.2,25.2),(cx+sgn*10.4,22.4),
                 (cx+sgn*7.6,22.6),(cx+sgn*3.4,21.9)], IRON_L, outline=None)
        # copper fluke tip (arrow/spade)
        poly(d, [(cx+sgn*11.6,19.4),(cx+sgn*13.0,22.6),(cx+sgn*9.9,23.4)], COP_M, ow=0.5)
        line(d, [(cx+sgn*11.4,20.2),(cx+sgn*12.2,22.2)], COP_XL, 0.4)
    # stepped basalt plinth
    poly(d, [(6,31),(26,31),(24.4,27.6),(7.6,27.6)], BAS_D, ow=0.6)
    poly(d, [(7.6,27.6),(24.4,27.6),(23.2,25.4),(8.8,25.4)], BAS_M, ow=0.55)
    line(d, [(8.8,25.7),(23.2,25.7)], BAS_XL, 0.45)
    # tapered basalt pillar (the shank), faceted
    poly(d, [(10.6,25.6),(21.4,25.6),(19.9,9.5),(12.1,9.5)], BAS_M, ow=0.65)
    poly(d, [(10.6,25.6),(14.6,25.6),(14.4,9.5),(12.1,9.5)], BAS_L, outline=None)   # lit facet
    poly(d, [(18.2,25.6),(21.4,25.6),(19.9,9.5),(18.0,9.5)], BAS_D, outline=None)   # shade facet
    for y in (21.5, 17.0):  # stone courses
        line(d, [(11.2,y),(20.8,y)], BAS_D, 0.4)
    # copper bands + patina
    for y in (22.6, 12.4):
        w0 = 11.35 - (y-9.5)*0.055; w1 = 32-w0
        rect(d, (w0, y, w1, y+1.7), COP_M, ow=0.5)
        line(d, [(w0+0.3,y+0.35),(w1-0.3,y+0.35)], COP_XL, 0.45)
        ell(d, (14.6,y+0.55,15.5,y+1.35), PAT, outline=None)
    # cross-stock bar under the ring (anchor stock), black iron, copper ends
    rect(d, (7.4, 8.2, 24.6, 10.3), IRON_M, ow=0.6)
    line(d, [(7.8,8.65),(24.2,8.65)], IRON_L, 0.5)
    for x in (7.4, 22.8):
        rect(d, (x, 7.7, x+1.8, 10.8), COP_M, ow=0.5)
        line(d, [(x+0.35,8.1),(x+0.35,10.4)], COP_XL, 0.4)
    # great shackle ring at top
    ell(d, (11.2, 0.7, 20.8, 9.6), None, outline=IRON_D, ow=1.9)
    d.arc([S(11.9),S(1.4),S(20.1),S(8.9)], 140, 330, fill=IRON_L, width=int(S(0.75)))
    d.arc([S(12.6),S(2.1),S(19.4),S(8.2)], 200, 320, fill=COP_L, width=int(S(0.4)))
    # chains: ring -> fluke tips, draped heavy
    chain(d, (8.3, 10.2), (4.4, 20.8), sag=1.2, link=1.9, seed=3)
    chain(d, (23.7, 10.2), (27.6, 20.8), sag=1.2, link=1.9, seed=4)
    chain(d, (16, 9.2), (16, 13.2), sag=0, link=1.2, seed=5)
    out = finish(img, 32, 32, seed=11)
    # ember seal disc on pillar chest (after grain so it stays hot) at SS then redo:
    img2 = out.resize((256,256), Image.LANCZOS); ember_disc(img2, 16, 17.4, 3.05)
    return img2.resize((32,32), Image.LANCZOS)

# ------------------------------------------------------------------ gate 64
def gate():
    img = canvas(64, 64); d = ImageDraw.Draw(img)
    ell(d, (4, 59.5, 60, 63.4), (0,0,0,110), outline=None)
    # basalt pylons, tapered, faceted
    for x0 in (6, 46):
        poly(d, [(x0,61),(x0+12,61),(x0+10.6,15),(x0+1.4,15)], BAS_M, ow=0.8)
        poly(d, [(x0,61),(x0+4,61),(x0+3.6,15),(x0+1.4,15)], BAS_L, outline=None)
        poly(d, [(x0+8.6,61),(x0+12,61),(x0+10.6,15),(x0+8.4,15)], BAS_D, outline=None)
        for y in (48, 36, 25):
            line(d, [(x0+1.2,y),(x0+10.8,y)], BAS_D, 0.5)
        # stepped base + copper collar
        poly(d, [(x0-1.6,63),(x0+13.6,63),(x0+12.4,57),(x0-0.4,57)], BAS_D, ow=0.7)
        rect(d, (x0+0.6, 51.5, x0+11.4, 54.6), COP_M, ow=0.6)
        line(d, [(x0+1,52.3),(x0+11,52.3)], COP_XL, 0.6)
        ell(d, (x0+2.2,52.9,x0+4.0,54.2), PAT, outline=None)
        # copper cap + finial spike with ember tip
        poly(d, [(x0-0.6,15.5),(x0+12.6,15.5),(x0+9.8,10.5),(x0+2.2,10.5)], COP_D, ow=0.7)
        line(d, [(x0+1.8,11.2),(x0+10.2,11.2)], COP_L, 0.6)
        poly(d, [(x0+4.6,10.8),(x0+7.4,10.8),(x0+6,4.6)], IRON_M, ow=0.6)
        ell(d, (x0+5.0,3.2,x0+7.0,5.2), EMB_M, ow=0.45)
    # keyhole-arch lintel: basalt beam, pointed Jinn arch underside
    poly(d, [(10,17),(54,17),(54,8.5),(44,4.5),(32,2.8),(20,4.5),(10,8.5)], BAS_M, ow=0.85)
    poly(d, [(10,17),(54,17),(54,14.2),(10,14.2)], BAS_D, outline=None)
    line(d, [(11,9.2),(20,5.6),(32,4.1),(44,5.6),(53,9.2)], BAS_XL, 0.7)
    # copper arch trim following the opening
    arch = [(17.5,17),(21,12.5),(27,10.2),(32,9.6),(37,10.2),(43,12.5),(46.5,17)]
    line(d, arch, COP_M, 1.5); line(d, arch, COP_XL, 0.55)
    # hanging black-iron portcullis bars, half-raised (opening stays readable)
    for x in (21.5, 26, 30.5, 35, 39.5, 43.5):
        rect(d, (x, 13.5, x+1.7, 27), IRON_M, ow=0.45)
        line(d, [(x+0.4,14),(x+0.4,26)], IRON_L, 0.4)
        poly(d, [(x,27),(x+1.7,27),(x+0.85,29.6)], IRON_D, ow=0.4)
    rect(d, (19.5, 24.6, 45.2, 26.6), IRON_D, ow=0.5)
    line(d, [(20,25.2),(44.7,25.2)], COP_L, 0.5)
    # chains: swag across + drops from lintel to pylons
    chain(d, (18, 18.5), (46, 18.5), sag=7.0, link=2.7, seed=7)
    chain(d, (12, 15), (19.5, 30), sag=2.2, link=2.5, seed=8)
    chain(d, (52, 15), (44.5, 30), sag=2.2, link=2.5, seed=9)
    out = finish(img, 64, 64, seed=12)
    img2 = out.resize((512,512), Image.LANCZOS); ember_disc(img2, 32, 8.6, 4.6)
    return img2.resize((64,64), Image.LANCZOS)

# ------------------------------------------------------------------ rail 32
def rail():
    img = canvas(32, 32); d = ImageDraw.Draw(img)
    ell(d, (1.5, 28.4, 30.5, 31.5), (0,0,0,100), outline=None)
    # basalt posts (tileable: half-posts implied by edge rails)
    for cx in (5.5, 16, 26.5):
        poly(d, [(cx-2.8,30),(cx+2.8,30),(cx+2.2,11),(cx-2.2,11)], BAS_M, ow=0.6)
        poly(d, [(cx-2.3,30),(cx-0.6,30),(cx-0.7,11),(cx-1.8,11)], BAS_L, outline=None)
        poly(d, [(cx+1.1,30),(cx+2.3,30),(cx+1.8,11),(cx+0.9,11)], BAS_D, outline=None)
        rect(d, (cx-2.5, 24.5, cx+2.5, 26.6), COP_M, ow=0.5)          # collar
        line(d, [(cx-2.2,25.0),(cx+2.2,25.0)], COP_XL, 0.4)
        poly(d, [(cx-2.9,30.8),(cx+2.9,30.8),(cx+2.3,28.6),(cx-2.3,28.6)], BAS_D, ow=0.55)
        # copper cap + ember stud
        poly(d, [(cx-3.1,11.4),(cx+3.1,11.4),(cx+2.4,9.2),(cx-2.4,9.2)], COP_D, ow=0.55)
        line(d, [(cx-1.4,9.2),(cx+1.4,9.2)], COP_L, 0.45)
        ell(d, (cx-0.8,7.3,cx+0.8,8.9), EMB_M, ow=0.45)
        ell(d, (cx-0.35,7.6,cx+0.35,8.3), EMB_L, outline=None)
    # black-iron top + mid rails running edge to edge (tiles horizontally)
    rect(d, (-0.5, 12.6, 32.5, 15.2), IRON_M, ow=0.6)
    line(d, [(0,13.3),(32,13.3)], IRON_L, 0.55)
    rect(d, (-0.5, 20.6, 32.5, 22.3), IRON_D, ow=0.5)
    line(d, [(0,21.1),(32,21.1)], COP_L, 0.4)
    # chain swags between posts under top rail
    chain(d, (6.5, 15.6), (15, 15.6), sag=3.2, link=1.7, seed=13)
    chain(d, (17, 15.6), (25.5, 15.6), sag=3.2, link=1.7, seed=14)
    # copper rivets on top rail
    for x in (2.5, 10.8, 21.2, 29.5):
        ell(d, (x-0.65,13.25,x+0.65,14.55), COP_L, ow=0.35)
    out = finish(img, 32, 32, seed=15)
    return out

JOBS = [("btv_prop_chain_anchor_v01.png", anchor, (32,32)),
        ("btv_prop_bridge_gate_v01.png",  gate,   (64,64)),
        ("btv_prop_bridge_rail_v01.png",  rail,   (32,32))]

def main():
    os.makedirs(BEFORE, exist_ok=True)
    for name, fn, size in JOBS:
        src = os.path.join(SPR, name)
        bak = os.path.join(BEFORE, name)
        if not os.path.exists(bak): shutil.copy2(src, bak)
        im = fn(); assert im.size == size, (name, im.size)
        im.save(src); print("painted", name, im.size)
    # contact sheet: before (top) / after (bottom), anchor shown at 7x smooth
    try: font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 16)
    except Exception: font = ImageFont.load_default()
    W, H = 1060, 660
    sheet = Image.new("RGBA", (W,H), (38,34,46,255)); d = ImageDraw.Draw(sheet)
    for row, (label, folder) in enumerate([("BEFORE", BEFORE), ("AFTER (Omar V05)", SPR)]):
        y = 16 + row*316
        d.text((18, y), label, fill=(240,225,200,255), font=font)
        x = 18
        for name, _, _ in JOBS:
            im = Image.open(os.path.join(folder, name)).convert("RGBA")
            scale = 7 if "anchor" in name else (4 if "gate" in name else 7)
            big = im.resize((im.width*scale, im.height*scale), Image.LANCZOS)
            d.rectangle([x-4, y+34, x+big.width+4, y+38+big.height], outline=(90,84,104,255))
            sheet.alpha_composite(big, (x, y+38))
            d.text((x, y+42+big.height), f"{name.replace('btv_prop_','').replace('_v01.png','')} {im.width}x{im.height} @{scale}x",
                   fill=(200,192,210,255), font=font)
            x += big.width + 42
    out = os.path.join(ROOT, "shots-v05/omar-sheet.png")
    sheet.convert("RGB").save(out); print("sheet", out, sheet.size)

if __name__ == "__main__":
    main()

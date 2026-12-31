#!/usr/bin/env python3
"""VF2-study hub atmosphere assets (original, procedural-painted).
Lessons from Vampire's Fall 2 screenshot (mood only, no copying):
unified muddy ground, muted weathered buildings framing the village,
warm light pools vs cool ambient, clutter props, soft shadows.
"""
import math, random
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

S = "game/assets/sprites/"
random.seed(608592)

# --- 1. muted merchant stall v05 (weathered ash/leather, not bright stripes) ---
im = Image.open(S + "btv_prop_merchant_stall_v04.png").convert("RGBA")
px = im.load()
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = px[x, y]
        if a < 10: continue
        lum = 0.299*r + 0.587*g + 0.114*b
        # desaturate strongly, darken, warm-grey grade
        r = lum + (r-lum)*0.38; g = lum + (g-lum)*0.38; b = lum + (b-lum)*0.38
        r, g, b = r*0.82+14, g*0.76+8, b*0.70+2
        if r > 110 and r > g*1.5:  # red stripes -> worn rust leather
            r, g, b = r*0.62, g*0.85, b*0.8
        px[x, y] = (int(min(255,r)), int(min(255,g)), int(min(255,b)), a)
im.save(S + "btv_prop_merchant_stall_v05.png")

def canvas(w, h): return Image.new("RGBA", (w, h), (0,0,0,0))
def shade(d, box, base, dark, light):
    d.rounded_rectangle(box, 4, fill=base, outline=dark, width=3)
    d.line([box[0]+3, box[1]+3, box[2]-3, box[1]+3], fill=light, width=2)

# --- 2. timber house facade/roof 256x256 (3/4 top-down) ---
def house(path, roof, wall):
    im = canvas(256, 256); d = ImageDraw.Draw(im)
    # roof: big shingled slope (top 60%)
    d.polygon([(8,150),(40,30),(216,30),(248,150)], fill=roof, outline=(28,22,18,255))
    for row in range(6):
        y = 42 + row*18
        for x in range(30 + (row%2)*14, 226, 28):
            d.arc([x, y, x+26, y+20], 0, 180, fill=(0,0,0,90), width=3)
            d.line([x+2, y+9, x+24, y+9], fill=(255,235,200,36), width=2)
    d.rectangle([8,144,248,156], fill=(52,38,26,255))  # eave beam
    # timber wall
    d.rectangle([24,156,232,248], fill=wall, outline=(30,24,18,255), width=3)
    for x in range(24, 233, 34):
        d.line([x,156,x,248], fill=(58,42,28,255), width=5)
    d.line([24,196,232,196], fill=(58,42,28,255), width=5)
    # door + warm window
    d.rounded_rectangle([108,182,148,248], 6, fill=(44,30,20,255), outline=(20,14,10,255), width=3)
    d.ellipse([138,212,146,220], fill=(212,164,84,255))
    for wx in (48, 176):
        d.rectangle([wx,176,wx+34,208], fill=(255,176,84,255), outline=(30,22,14,255), width=3)
        d.line([wx+17,176,wx+17,208], fill=(30,22,14,255), width=3)
        d.line([wx,192,wx+34,192], fill=(30,22,14,255), width=3)
    # chimney + smoke hint
    d.rectangle([188,8,214,44], fill=(96,84,76,255), outline=(40,34,28,255), width=3)
    im = im.filter(ImageFilter.GaussianBlur(0.6))
    im.save(path)
house(S+"btv_prop_hub_house_a_v05.png", (74,58,48,255), (112,92,70,255))
house(S+"btv_prop_hub_house_b_v05.png", (62,54,52,255), (98,84,68,255))

# --- 3. clutter props ---
def barrels(path):
    im = canvas(128,128); d = ImageDraw.Draw(im)
    for (x,y,w,h) in [(8,44,52,76),(58,34,56,86),(34,66,48,58)]:
        d.rounded_rectangle([x,y,x+w,y+h], 10, fill=(96,70,44,255), outline=(34,24,14,255), width=3)
        d.ellipse([x,y-6,x+w,y+12], fill=(124,94,58,255), outline=(34,24,14,255), width=3)
        for yy in (y+16, y+h-18):
            d.line([x+2,yy,x+w-2,yy], fill=(52,54,58,255), width=5)
        d.line([x+w//2,y,x+w//2,y+h], fill=(0,0,0,70), width=3)
    im.filter(ImageFilter.GaussianBlur(0.5)).save(path)
barrels(S+"btv_prop_barrels_v05.png")

def crates(path):
    im = canvas(128,128); d = ImageDraw.Draw(im)
    for (x,y,s) in [(6,58,62),(62,66,58),(34,14,56)]:
        shade(d,[x,y,x+s,y+s],(104,80,52,255),(36,26,16,255),(150,118,76,255))
        d.line([x,y,x+s,y+s], fill=(60,44,26,255), width=4)
        d.line([x+s,y,x,y+s], fill=(60,44,26,255), width=4)
    im.filter(ImageFilter.GaussianBlur(0.5)).save(path)
crates(S+"btv_prop_crates_v05.png")

def fence(path):
    im = canvas(128,64); d = ImageDraw.Draw(im)
    for x in range(4,124,24):
        d.polygon([(x,58),(x,14),(x+7,4),(x+14,14),(x+14,58)], fill=(88,66,44,255), outline=(32,22,12,255))
    d.rectangle([0,22,128,30], fill=(70,52,34,255)); d.rectangle([0,42,128,50], fill=(70,52,34,255))
    im.filter(ImageFilter.GaussianBlur(0.5)).save(path)
fence(S+"btv_prop_fence_v05.png")

def lantern(path):
    im = canvas(64,128); d = ImageDraw.Draw(im)
    d.rectangle([28,34,36,124], fill=(52,40,28,255), outline=(24,18,10,255))
    d.rectangle([14,6,50,38], fill=(40,34,28,255), outline=(16,12,8,255), width=3)
    d.rectangle([20,12,44,32], fill=(255,186,92,255))
    d.polygon([(10,8),(54,8),(32,-2)], fill=(30,24,18,255))
    im.filter(ImageFilter.GaussianBlur(0.5)).save(path)
lantern(S+"btv_prop_lantern_post_v05.png")

def well(path):
    im = canvas(128,128); d = ImageDraw.Draw(im)
    d.ellipse([14,58,114,116], fill=(92,88,82,255), outline=(36,34,30,255), width=4)
    d.ellipse([30,68,98,106], fill=(22,30,38,255))
    d.ellipse([38,74,70,92], fill=(70,110,130,160))
    for x in (22,96): d.rectangle([x,18,x+10,72], fill=(72,54,36,255), outline=(30,22,12,255))
    d.polygon([(8,26),(120,26),(100,4),(28,4)], fill=(66,54,44,255), outline=(28,22,16,255))
    d.line([64,26,64,66], fill=(40,32,22,255), width=3)
    d.rectangle([54,62,74,78], fill=(96,70,44,255), outline=(34,24,14,255), width=2)
    im.filter(ImageFilter.GaussianBlur(0.5)).save(path)
well(S+"btv_prop_well_v05.png")

# --- 4. warm light pool + mottled ground wash (break checker, unify mood) ---
im = canvas(256,256); px = im.load()
for y in range(256):
    for x in range(256):
        dd = math.hypot(x-128, y-128)/128.0
        a = max(0.0, 1.0-dd)**2
        px[x,y] = (255, 178, 92, int(a*150))
im.save(S+"btv_fx_light_pool_v05.png")

im = canvas(512,512); d = ImageDraw.Draw(im)
for _ in range(260):
    x,y = random.uniform(-60,512), random.uniform(-60,512)
    r = random.uniform(30,130)
    tone = random.choice([(58,50,42),(44,42,40),(72,60,46),(50,48,52)])
    d.ellipse([x-r,y-r*0.6,x+r,y+r*0.6], fill=tone+(random.randint(26,58),))
im = im.filter(ImageFilter.GaussianBlur(18))
# fade edges for seamless tiling
px = im.load()
for y in range(512):
    for x in range(512):
        e = min(x,511-x,y,511-y)/90.0
        r,g,b,a = px[x,y]; px[x,y] = (r,g,b,int(a*min(1.0,e)))
im.save(S+"btv_tile_hub_wash_v05.png")
print("vf2 hub assets done")

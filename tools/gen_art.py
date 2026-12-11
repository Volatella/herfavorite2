#!/usr/bin/env python3
"""Procedural pixel-art generator for HER FAVORITE.

Every background, sprite sheet, portrait and fx texture in assets/ is produced
by this script, so the whole look of the game can be re-tuned from one place.

    python3 tools/gen_art.py            # regenerate everything
    python3 tools/gen_art.py bg cave    # just one background

Conventions
  * Virtual screen is 320x180. Backgrounds are 320x180 unless they are
    walking-scene layers (wide).
  * Character sheets are 4 frames of 20x36 (idle, step, pass, step).
  * Portraits are 48x48.
  * Shading uses a 4x4 Bayer matrix so every gradient is a dithered ramp.
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "assets")

B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def hx(s):
    s = s.lstrip("#")
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def R(*cols):
    return [hx(c) for c in cols]


# ---------------------------------------------------------------- palettes
NIGHT = R("#07080e", "#0d1019", "#151a27", "#1f2738", "#2c364b", "#3e4a61", "#56637c", "#76839b", "#9eaabd", "#c8d1de", "#e8eef6")
ASH = R("#1a1d27", "#232733", "#2e3340", "#3b404d", "#4b505c", "#5d626d", "#71757f", "#878a92")
SNOW = R("#3e4a61", "#56637c", "#76839b", "#9eaabd", "#b9c3d3", "#d3dbe6", "#e8eef6", "#f6f8fb")
ROCK = R("#050407", "#0b090e", "#121017", "#1a1720", "#24202b", "#302a37")
WARM = R("#0a0506", "#160a0a", "#26100d", "#3d1710", "#5a2012", "#7f2f16", "#a8461c", "#cf6523", "#ec8f34", "#f9bd5a", "#ffe49c")
BLOOD = R("#2a0508", "#4a0a0f", "#6e1016", "#93161c", "#b82424")
WOOD = R("#120a07", "#1f120c", "#2e1b11", "#402616", "#55321c", "#6c4225")
REDSTONE = R("#0c0405", "#1a080a", "#2a0d0f", "#3d1214", "#531a19", "#6e231f", "#8c3125")
COPPER = R("#3a1a0e", "#5c2a14", "#80401d", "#a85a2a", "#cc7a3c", "#eba363")
GOLD = R("#3a2a0e", "#5e4716", "#8a6a20", "#b8922e", "#e0c05a")
WHITE = R("#2a3040", "#46506a", "#7884a0", "#aab4cc", "#d6def0", "#f2f6ff", "#ffffff")
GREEN = R("#1d3320", "#2a4a2a", "#3b6634", "#52853e", "#73a64a", "#9cc65c", "#cfe486")
SKY_DAY = R("#5c8ec4", "#73a5d6", "#8fbde6", "#aed3f0", "#cfe6f7")
LITSTONE = R("#050407", "#0d0a0d", "#171114", "#24181a", "#36201c", "#4c2a1e", "#683820", "#8a4a24")
LITWOOD = R("#0e0806", "#1a0f0a", "#28170e", "#382012", "#4c2c16", "#64391b", "#7e4a22", "#9c5e2c")
STONE_PALE = R("#3a3a40", "#55555c", "#75747a", "#97958f", "#b9b6aa", "#d8d4c4")


def bayer(h, w, ox=0, oy=0):
    yy, xx = np.mgrid[0:h, 0:w]
    return B4[(yy + oy) % 4, (xx + ox) % 4]


def ramp_colors(t, ramp, ox=0, oy=0):
    """t: HxW array in [0,1] -> HxWx3 colours, dithered between ramp steps."""
    n = len(ramp)
    v = np.clip(t, 0, 0.9999) * (n - 1)
    lo = np.floor(v).astype(int)
    fr = v - lo
    th = bayer(*t.shape, ox, oy)
    idx = np.clip(lo + (fr > th), 0, n - 1)
    return np.array(ramp, dtype=np.uint8)[idx]


class Canvas:
    def __init__(self, w, h, fill=None):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 4), dtype=np.uint8)
        if fill is not None:
            self.a[..., :3] = fill
            self.a[..., 3] = 255
        self.yy, self.xx = np.mgrid[0:h, 0:w]

    def paint(self, mask, t, ramp):
        cols = ramp_colors(t if np.ndim(t) else np.full((self.h, self.w), t), ramp)
        self.a[mask, :3] = cols[mask]
        self.a[mask, 3] = 255

    def solid(self, mask, col):
        self.a[mask, :3] = col
        self.a[mask, 3] = 255

    def px(self, x, y, col, alpha=255):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.a[y, x, :3] = col
            self.a[y, x, 3] = alpha

    def rect(self, x0, y0, x1, y1):
        return (self.xx >= x0) & (self.xx < x1) & (self.yy >= y0) & (self.yy < y1)

    def ellipse(self, cx, cy, rx, ry):
        return ((self.xx - cx) / max(rx, 0.01)) ** 2 + ((self.yy - cy) / max(ry, 0.01)) ** 2 <= 1.0

    def poly(self, pts):
        m = Image.new("L", (self.w, self.h), 0)
        ImageDraw.Draw(m).polygon(pts, fill=255)
        return np.array(m) > 0

    def line_mask(self, pts, width=1):
        m = Image.new("L", (self.w, self.h), 0)
        ImageDraw.Draw(m).line(pts, fill=255, width=width)
        return np.array(m) > 0

    def opaque(self):
        return self.a[..., 3] > 0

    def save(self, path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        Image.fromarray(self.a, "RGBA").save(path)


def noise2(w, h, scale, seed, octaves=3):
    rng = np.random.RandomState(seed)
    out = np.zeros((h, w))
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        sw = max(2, int(w / scale) + 2)
        sh = max(2, int(h / scale) + 2)
        small = (rng.rand(sh, sw) * 255).astype(np.uint8)
        big = np.array(Image.fromarray(small).resize((w, h), Image.BICUBIC), dtype=float) / 255.0
        out += big * amp
        tot += amp
        amp *= 0.5
        scale = max(1.5, scale / 2)
    return np.clip(out / tot, 0, 1)


def ridge(w, base, amp, seed, freq=1.0, octaves=4, sharp=False):
    rng = random.Random(seed)
    xs = np.arange(w)
    y = np.zeros(w)
    a, f = amp, 0.008 * freq
    for _ in range(octaves):
        ph = rng.random() * 100
        s = np.sin(xs * f + ph)
        if sharp:
            s = 1 - 2 * np.abs(s)
        y += s * a
        a *= 0.5
        f *= 2.1
    return base + y


def light(c, x, y, r, power=1.0):
    d = np.sqrt((c.xx - x) ** 2 + (c.yy - y) ** 2)
    return np.clip(1 - d / r, 0, 1) ** power


def vignette(c, strength=0.6):
    cx, cy = c.w / 2, c.h / 2
    d = np.sqrt(((c.xx - cx) / cx) ** 2 + ((c.yy - cy) / cy) ** 2)
    return np.clip((d - 0.55) * strength, 0, 1)


def darken(c, amount_map, ramp_dark=(5, 4, 8)):
    """Ordered-dither darken: pixels whose amount beats bayer become a step darker."""
    th = bayer(c.h, c.w)
    m = amount_map > th
    a = c.a[..., :3].astype(int)
    a[m] = (a[m] * 0.55 + np.array(ramp_dark) * 0.45).astype(int)
    c.a[..., :3] = np.clip(a, 0, 255).astype(np.uint8)


def window_glow(c, x0, y0, x1, y1, col=WARM, frame=WOOD[1], cross=True):
    c.solid(c.rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1), frame)
    inner = c.rect(x0, y0, x1, y1)
    t = 0.75 + 0.25 * (c.yy - y0) / max(1, (y1 - y0))
    c.paint(inner, t, col)
    if cross:
        mx, my = (x0 + x1) // 2, (y0 + y1) // 2
        c.solid(c.rect(mx, y0, mx + 1, y1) | c.rect(x0, my, x1, my + 1), frame)


def halo(c, x, y, r, ramp_over, strength=0.5, mask=None):
    """Brighten existing pixels toward a warm ramp near a light (dithered)."""
    L = light(c, x, y, r, 1.6) * strength
    th = bayer(c.h, c.w)
    m = L > th
    if mask is not None:
        m &= mask
    base = c.a[..., :3].astype(int)
    tint = np.array(ramp_over, dtype=int)
    base[m] = (base[m] * 0.5 + tint * 0.5).astype(int)
    c.a[..., :3] = np.clip(base, 0, 255).astype(np.uint8)


def fire_shape(c, x, y, w, h, seed=0):
    """A static stylised flame; the engine adds flicker/particles on top."""
    rng = random.Random(seed)
    for i in range(w):
        fx = x - w // 2 + i
        local = h * (1 - abs(i - w / 2) / (w / 2 + 0.5)) * (0.7 + 0.3 * rng.random())
        for j in range(int(local)):
            t = j / max(local, 1)
            col = WARM[10] if t < 0.25 else WARM[9] if t < 0.5 else WARM[8] if t < 0.75 else WARM[6]
            c.px(fx, y - j, col)


def stars(c, n, y_max, seed, cols=(NIGHT[8], NIGHT[9])):
    rng = random.Random(seed)
    for _ in range(n):
        c.px(rng.randrange(c.w), rng.randrange(y_max), rng.choice(cols))


def frame_portrait(c, x, y, w, h, scene_ramp, seed, faceless=True, gold=True):
    """Gilt-framed painting of a warlord whose face has been burned away."""
    rng = random.Random(seed)
    fr = GOLD if gold else WOOD
    c.paint(c.rect(x - 2, y - 2, x + w + 2, y + h + 2), 0.55 + 0.4 * ((c.xx + c.yy) % 3 == 0), fr)
    c.solid(c.rect(x - 1, y - 1, x + w + 1, y + h + 1), fr[0])
    inner = c.rect(x, y, x + w, y + h)
    t = (c.yy - y) / h
    c.paint(inner, 0.2 + 0.5 * t, scene_ramp)
    # burning city in the lower third
    for i in range(w):
        hh = rng.randint(1, max(2, h // 4))
        for j in range(hh):
            c.px(x + i, y + h - 1 - j, WARM[rng.choice([3, 4, 5])])
    # the figure
    cx = x + w // 2 + rng.randint(-2, 2)
    body = c.poly([(cx - w * 0.22, y + h), (cx - w * 0.16, y + h * 0.42), (cx + w * 0.16, y + h * 0.42), (cx + w * 0.22, y + h)]) & inner
    c.paint(body, 0.4 + 0.3 * ((c.xx - cx) > 0), R("#2a1a1a", "#4a2a24", "#6a3a2e", "#8a8090"))
    head = c.ellipse(cx, y + h * 0.3, w * 0.12, h * 0.12) & inner
    c.solid(head, R("#c9a890")[0])
    if faceless:
        burn = c.ellipse(cx, y + h * 0.3, w * 0.17, h * 0.16) & inner
        c.solid(burn, (12, 8, 8))
        edge = c.ellipse(cx, y + h * 0.3, w * 0.2, h * 0.19) & ~burn & inner
        th = bayer(c.h, c.w)
        c.solid(edge & (th > 0.4), (60, 30, 18))



# ------------------------------------------------------------ set dressing
def stone_blocks(c, mask, bw=20, bh=10, seed=0, mortar=None, chip=None, lit=None):
    """Offset courses of dressed stone: mortar lines, a lit top edge on each
    block, the odd chipped corner."""
    rng = random.Random(seed)
    a = c.a[..., :3].astype(int)
    for y0 in range(0, c.h, bh):
        off = (y0 // bh) % 2 * (bw // 2)
        for x0 in range(-off, c.w, bw):
            w = bw + rng.randint(-3, 3)
            if mortar is not None:
                c.solid(mask & c.rect(x0, y0, x0 + w, y0 + 1), mortar)
                c.solid(mask & c.rect(x0, y0, x0 + 1, y0 + bh), mortar)
            # each block a slightly different shade
            k = rng.uniform(-0.12, 0.1)
            blk = mask & c.rect(x0 + 1, y0 + 1, x0 + w, y0 + bh)
            sub = c.a[blk, :3].astype(int)
            c.a[blk, :3] = np.clip(sub * (1 + k), 0, 255).astype(np.uint8)
            if lit is not None:
                top = mask & c.rect(x0 + 1, y0 + 1, x0 + w, y0 + 2)
                sub = c.a[top, :3].astype(int)
                c.a[top, :3] = np.clip(sub * 1.18 + 6, 0, 255).astype(np.uint8)
            if chip is not None and rng.random() < 0.18:
                c.solid(mask & c.rect(x0 + w - 3, y0 + bh - 2, x0 + w, y0 + bh), chip)


def planks(c, mask, pw=9, seed=0, gap=None, grain=None, vertical=True):
    rng = random.Random(seed)
    for i, x0 in enumerate(range(0, c.w if vertical else c.h, pw)):
        k = rng.uniform(-0.12, 0.12)
        band = mask & (c.rect(x0, 0, x0 + pw, c.h) if vertical else c.rect(0, x0, c.w, x0 + pw))
        sub = c.a[band, :3].astype(int)
        c.a[band, :3] = np.clip(sub * (1 + k), 0, 255).astype(np.uint8)
        if gap is not None:
            c.solid(mask & (c.rect(x0, 0, x0 + 1, c.h) if vertical else c.rect(0, x0, c.w, x0 + 1)), gap)
        if grain is not None:
            for _ in range(6 if vertical else 30):
                if vertical:
                    gx = x0 + rng.randint(2, pw - 2); gy = rng.randrange(c.h); ln = rng.randint(4, 14)
                    c.solid(mask & c.rect(gx, gy, gx + 1, gy + ln), grain)
                else:
                    gy = x0 + rng.randint(2, pw - 2); gx = rng.randrange(c.w); ln = rng.randint(6, 24)
                    c.solid(mask & c.rect(gx, gy, gx + ln, gy + 1), grain)
            if rng.random() < 0.4:  # a knot
                kx = x0 + pw // 2
                ky = rng.randrange(c.h)
                c.solid(mask & c.ellipse(kx, ky, 1.5, 1) if vertical else mask & c.ellipse(ky, kx, 1, 1.5), grain)


def cobweb(c, x, y, r, col, flip=False):
    d = -1 if flip else 1
    for k in range(5):
        a = k / 4 * math.pi / 2
        c.solid(c.line_mask([(x, y), (x + d * int(r * math.cos(a)), y + int(r * math.sin(a)))]) & (bayer(c.h, c.w) > 0.3), col)
    for rr in (r * 0.4, r * 0.7, r * 0.95):
        pts = [(x + d * int(rr * math.cos(k / 6 * math.pi / 2)), y + int(rr * math.sin(k / 6 * math.pi / 2)) + 1) for k in range(7)]
        c.solid(c.line_mask(pts) & (bayer(c.h, c.w) > 0.5), col)


def candle(c, x, y, h=6, wax=None):
    wax = wax or hx("#d8ccb0")
    c.solid(c.rect(x, y - h, x + 2, y), wax)
    c.px(x + 1, y - h, hx("#fff0c0"))
    c.px(x, y - h - 1, WARM[10]); c.px(x, y - h - 2, WARM[9])
    c.px(x + 1, y - h + 2, hx("#f0e4c8"))  # a drip
    halo(c, x, y - h - 1, 22, WARM[7], 0.45)


def drip_stain(c, x, y0, y1, col, seed=0):
    rng = random.Random(seed)
    for k in range(3):
        xx = x + rng.randint(-2, 2)
        ln = rng.randint((y1 - y0) // 2, y1 - y0)
        c.solid(c.rect(xx, y0, xx + 1, y0 + ln) & (bayer(c.h, c.w) > 0.35), col)


def rug(c, x0, y0, x1, y1, ramp, border, seed=0):
    m = c.poly([(x0 + 6, y0), (x1 - 6, y0), (x1, y1), (x0, y1)])
    c.paint(m, np.clip(0.3 + ((c.xx // 3 + c.yy // 2) % 4 == 0) * 0.25, 0, 1), ramp)
    inner = c.poly([(x0 + 9, y0 + 2), (x1 - 9, y0 + 2), (x1 - 4, y1 - 2), (x0 + 4, y1 - 2)])
    c.solid(m & ~inner, border)
    for x in range(x0 + 2, x1 - 1, 3):  # fringe
        c.px(x, y1, border)


# ===================================================================== BG
BG = {}


def bg(name):
    def deco(fn):
        BG[name] = fn
        return fn
    return deco


@bg("storm_far")
def _():
    c = Canvas(640, 180)
    n = noise2(640, 180, 60, 1)
    t = (c.yy / 140.0) + (n - 0.5) * 0.35
    c.paint(c.rect(0, 0, 640, 180), np.clip(t, 0, 1) * 0.95, ASH)
    # wind streaks
    rng = random.Random(4)
    for _ in range(90):
        x, y = rng.randrange(640), rng.randrange(120)
        for k in range(rng.randint(6, 18)):
            c.px(x + k, y + k // 4, ASH[6] if k % 3 else ASH[7])
    far = ridge(640, 108, 14, 3, 0.8, sharp=True)
    m = c.yy > far[c.xx]
    c.paint(m, 0.25 + (c.yy - far[c.xx]) / 200, R("#4a5262", "#3e4555", "#333a49", "#2a303d"))
    cap = m & (c.yy < far[c.xx] + 3)
    c.solid(cap & (bayer(180, 640) > 0.3), hx("#8a93a3"))
    mid = ridge(640, 126, 9, 8, 1.2)
    m2 = c.yy > mid[c.xx]
    c.paint(m2, 0.3 + (c.yy - mid[c.xx]) / 120, R("#5e6879", "#4c5566", "#3d4555"))
    c.save(f"{OUT}/bg/storm_far.png")


@bg("storm_near")
def _():
    W = 1800
    c = Canvas(W, 180)
    surf = ridge(W, 146, 3, 11, 2.2, octaves=3)
    n = noise2(W, 180, 25, 12)
    m = c.yy >= surf[c.xx]
    t = 1 - np.clip((c.yy - surf[c.xx]) / 40.0 + (n - 0.5) * 0.4, 0, 1)
    c.paint(m, t * 0.85 + 0.1, SNOW)
    top = m & (c.yy < surf[c.xx] + 1.5)
    c.solid(top, SNOW[7])
    rng = random.Random(5)
    for _ in range(14):  # half-buried black rocks
        x = rng.randrange(W)
        r = rng.randint(2, 6)
        rk = c.ellipse(x, surf[min(x, W - 1)] + 1, r * 1.6, r) & (c.yy >= surf[c.xx] - r)
        c.paint(rk, 0.3 + 0.4 * (c.xx > x), ROCK)
        c.solid(rk & (c.yy < surf[c.xx] - r + 2), SNOW[6])
    c.save(f"{OUT}/bg/storm_near.png")


def cave_base(door_lit=False):
    c = Canvas(320, 180)
    n = noise2(320, 180, 18, 21, 4)
    fire = light(c, 150, 148, 150, 1.3)
    if door_lit:
        fire = np.maximum(fire, light(c, 262, 118, 140, 1.1) * 1.2)
    t = np.clip(n * 0.45 + fire * 0.75, 0, 1)
    c.paint(c.rect(0, 0, 320, 180), t, R("#030204", "#08060a", "#110c10", "#1e1210", "#341a12", "#552614", "#7f3a18"))
    # ceiling fades to black
    darken(c, np.clip(1 - c.yy / 50.0, 0, 1) * 0.9)
    # cave mouth on the left: blue storm
    mouth = c.poly([(0, 40), (22, 52), (40, 80), (46, 120), (44, 152), (0, 158)])
    c.paint(mouth, np.clip(c.yy / 160.0, 0, 1) * 0.6 + 0.15, NIGHT[3:9])
    rng = random.Random(3)
    for _ in range(60):
        x, y = rng.randrange(0, 44), rng.randrange(40, 156)
        if mouth[y, x]:
            c.px(x, y, NIGHT[9])
    snow_drift = c.poly([(0, 150), (30, 146), (60, 152), (70, 160), (0, 162)])
    c.paint(snow_drift, 0.6, SNOW)
    # floor
    floor = c.yy >= 150
    ft = np.clip(0.25 + fire * 0.7 + (noise2(320, 180, 6, 9) - 0.5) * 0.3, 0, 1)
    c.paint(floor, ft, R("#050405", "#0e0a0b", "#1e1311", "#3a1f15", "#5c3018", "#86461d"))
    # wet gleams
    for _ in range(80):
        x, y = rng.randrange(60, 320), rng.randrange(50, 150)
        if fire[y, x] > 0.2 or door_lit:
            c.px(x, y, WARM[7] if door_lit and x > 200 else WARM[6])
    # the door at the back
    dx0, dy0, dx1, dy1 = 246, 96, 280, 150
    door = c.rect(dx0, dy0, dx1, dy1) | c.ellipse((dx0 + dx1) / 2, dy0, (dx1 - dx0) / 2, 8) & (c.yy < dy0)
    if door_lit:
        dn = noise2(320, 180, 4, 77)
        c.paint(door, np.clip(0.55 + dn * 0.45, 0, 1), WARM[4:])
        for yb in (104, 122, 140):
            c.solid(c.rect(dx0, yb, dx1, yb + 2) & door, (18, 10, 10))
        c.solid(c.rect(dx0 - 2, dy0 - 8, dx0, dy1) | c.rect(dx1, dy0 - 8, dx1 + 2, dy1), (10, 6, 6))
    else:
        c.paint(door, 0.15 + 0.25 * fire, WOOD)
        for yb in (104, 122, 140):
            c.solid(c.rect(dx0, yb, dx1, yb + 2) & door, (14, 13, 16))
    # fire pit stones
    for i, x in enumerate(range(134, 168, 5)):
        st = c.ellipse(x, 153, 3, 2)
        c.paint(st, 0.4 + 0.3 * (i % 2), ROCK + [WARM[4]])
    c.solid(c.rect(140, 149, 162, 151), WOOD[2])
    return c


@bg("cave")
def _():
    cave_base(False).save(f"{OUT}/bg/cave.png")


@bg("cave_door")
def _():
    cave_base(True).save(f"{OUT}/bg/cave_door.png")


@bg("inn_ext")
def _():
    c = Canvas(320, 180)
    t = np.clip(c.yy / 130.0, 0, 1)
    c.paint(c.rect(0, 0, 320, 180), t * 0.45, NIGHT)
    stars(c, 40, 70, 9)
    # distant town roofs
    rng = random.Random(14)
    for i in range(10):
        x = 10 + i * 18 + rng.randint(-4, 4)
        h = rng.randint(10, 18)
        roof = c.poly([(x, 128 - h), (x + 8, 120 - h - 6), (x + 16, 128 - h), (x + 16, 132), (x, 132)])
        c.paint(roof, 0.15, NIGHT)
        c.solid(c.poly([(x, 128 - h), (x + 8, 120 - h - 6), (x + 16, 128 - h)]) & (bayer(180, 320) > 0.4), NIGHT[6])
        if rng.random() < 0.5:
            c.solid(c.rect(x + 6, 128 - h + 4, x + 8, 128 - h + 6), WARM[8])
    # slope / ground
    ground = ridge(320, 140, 5, 15, 0.7)
    m = c.yy >= ground[c.xx]
    c.paint(m, 0.75 - (c.yy - 140) / 160.0, SNOW)
    # the inn
    ix0, ix1, iy0, iy1 = 150, 300, 106, 156
    walls = c.rect(ix0, iy0, ix1, iy1)
    c.paint(walls, 0.35 + 0.25 * noise2(320, 180, 3, 2), WOOD)
    for yy in range(iy0, iy1, 5):
        c.solid(c.rect(ix0, yy, ix1, yy + 1), WOOD[0])
    roof = c.poly([(ix0 - 8, iy0 + 1), (ix0 + 14, 84), (ix1 - 14, 84), (ix1 + 8, iy0 + 1)])
    c.paint(roof, 0.65 + 0.3 * (c.yy - 84) / 22.0, SNOW)
    c.solid(c.rect(ix0 - 8, iy0, ix1 + 8, iy0 + 2), SNOW[2])
    c.solid(c.rect(264, 70, 272, 86), ROCK[3])  # chimney
    for wx in (160, 184, 236, 262, 284):
        window_glow(c, wx, 120, wx + 9, 132)
        halo(c, wx + 4, 126, 26, WARM[8], 0.55)
    # door
    c.paint(c.rect(208, 126, 222, 156), 0.3, WOOD)
    c.solid(c.rect(210, 128, 220, 138), WARM[7])
    halo(c, 215, 140, 40, WARM[8], 0.45, c.yy > 150)
    # sign
    c.solid(c.rect(196, 112, 197, 120), (20, 14, 10))
    c.paint(c.rect(188, 119, 206, 126), 0.5, WOOD)
    # road
    road = c.poly([(0, 172), (120, 158), (208, 156), (222, 156), (150, 180), (0, 180)])
    c.paint(road, 0.45, SNOW)
    c.save(f"{OUT}/bg/inn_ext.png")


@bg("inn_common")
def _():
    c = Canvas(320, 180)
    hearth_l = light(c, 46, 130, 200, 1.1)
    lamp = np.maximum(light(c, 130, 70, 90, 1.5), light(c, 230, 70, 90, 1.5)) * 0.35
    L = np.clip(hearth_l + lamp, 0, 1)
    n = noise2(320, 180, 2.5, 31, 2)
    wall = c.rect(0, 0, 320, 150)
    plank = ((c.xx // 11) % 2) * 0.06
    c.paint(wall, np.clip(L * 0.8 + n * 0.15 + plank, 0, 1), LITWOOD)
    for x in range(0, 320, 11):
        c.solid(c.rect(x, 0, x + 1, 150), WOOD[0])
    # beams
    for y in (18, 20):
        c.solid(c.rect(0, y, 320, y + 1), WOOD[0])
    c.paint(c.rect(0, 10, 320, 18), 0.2 + L * 0.5, WOOD)
    # floor boards
    fl = c.yy >= 150
    c.paint(fl, np.clip(0.2 + L * 0.7 + ((c.xx + (c.yy - 150) * 3) // 20 % 2) * 0.08, 0, 1), WOOD + [WARM[5]])
    # hearth
    c.paint(c.rect(14, 60, 80, 150), 0.25 + hearth_l * 0.5, ROCK + [R("#3a3036")[0], R("#4f4248")[0]])
    for yy in range(62, 150, 6):
        off = 0 if (yy // 6) % 2 else 6
        for xx in range(14 + off, 80, 12):
            c.px(xx, yy, ROCK[0])
        c.solid(c.rect(14, yy, 80, yy + 1) & (bayer(180, 320) > 0.6), ROCK[1])
    c.solid(c.rect(24, 112, 70, 150), (8, 4, 4))
    fire_shape(c, 47, 148, 30, 26, 2)
    c.solid(c.rect(10, 108, 84, 112), ROCK[4])
    # bar on the right
    c.paint(c.rect(236, 118, 320, 150), 0.35 + lamp[130] .mean() * 0, WOOD)
    c.solid(c.rect(234, 116, 320, 119), WOOD[5])
    for i, bx in enumerate(range(244, 316, 7)):  # bottles
        col = [R("#3a5a2a")[0], R("#6a2020")[0], R("#2a3a5a")[0], R("#7a6a2a")[0]][i % 4]
        c.solid(c.rect(bx, 92, bx + 3, 102) | c.rect(bx + 1, 88, bx + 2, 92), col)
        c.px(bx + 2, 94, WARM[9])
    c.solid(c.rect(240, 102, 318, 104), WOOD[4])
    # stairs rising to the right toward a landing door
    for i in range(12):
        x = 170 + i * 6
        y = 150 - i * 6
        c.paint(c.rect(x, y, x + 8, y + 2), 0.55, WOOD)
        c.solid(c.rect(x, y + 2, x + 8, y + 3), WOOD[0])
    c.solid(c.line_mask([(170, 140), (240, 70)], 1), WOOD[5])
    c.paint(c.rect(244, 40, 262, 70), 0.3, WOOD)  # upstairs door
    c.solid(c.rect(244, 68, 262, 70), WARM[7])
    # lamps
    for lx in (130, 230):
        c.solid(c.rect(lx, 30, lx + 1, 62), (20, 14, 10))
        c.solid(c.rect(lx - 2, 62, lx + 3, 68), WARM[9])
    # tables / benches silhouettes in the foreground
    for tx in (96, 150):
        c.paint(c.rect(tx, 140, tx + 34, 144), 0.35, WOOD)
        c.solid(c.rect(tx + 2, 144, tx + 4, 160) | c.rect(tx + 30, 144, tx + 32, 160), WOOD[1])
    c.paint(c.rect(0, 166, 320, 180), 0.1, WOOD)
    darken(c, vignette(c, 1.2))
    c.save(f"{OUT}/bg/inn_common.png")


@bg("inn_bath")
def _():
    c = Canvas(320, 180)
    L = np.clip(light(c, 160, 110, 190, 1.2) + light(c, 70, 90, 60, 1.5) + light(c, 250, 90, 60, 1.5), 0, 1)
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.7 + noise2(320, 180, 3, 5) * 0.12, 0, 1), LITWOOD)
    for x in range(0, 320, 13):
        c.solid(c.rect(x, 0, x + 1, 138), WOOD[0])
    c.paint(c.yy >= 138, np.clip(0.2 + L * 0.6, 0, 1), WOOD + [WARM[5]])
    # window with night snow
    window_glow(c, 26, 38, 56, 78, NIGHT[2:7], WOOD[1])
    # candles
    for cx, cy in ((70, 96), (76, 100), (250, 96), (244, 101), (290, 120)):
        c.solid(c.rect(cx, cy, cx + 2, cy + 8), R("#e8dcc0")[0])
        c.px(cx, cy - 1, WARM[10])
        c.px(cx, cy - 2, WARM[9])
        c.px(cx + 1, cy - 1, WARM[9])
    c.solid(c.rect(64, 104, 84, 108), WOOD[4])
    c.solid(c.rect(238, 108, 258, 112), WOOD[4])
    # copper tub
    tub = c.poly([(108, 118), (214, 118), (208, 150), (114, 150)])
    c.paint(tub, np.clip(0.3 + (c.xx - 108) / 140.0 * 0.6, 0, 1), COPPER)
    rim = c.ellipse(161, 118, 56, 5)
    c.paint(rim, 0.85, COPPER)
    water = c.ellipse(161, 118, 52, 3.5)
    c.paint(water, 0.4, R("#3a1a18", "#5a2a20", "#7a3c2a"))
    for x in range(112, 212, 9):
        c.solid(c.rect(x, 124, x + 1, 148) & tub, COPPER[2])
    c.solid(c.rect(118, 150, 124, 154) | c.rect(198, 150, 204, 154), COPPER[1])
    # stool with soap and jug
    c.paint(c.rect(226, 132, 246, 136), 0.6, WOOD)
    c.solid(c.rect(228, 136, 230, 152) | c.rect(242, 136, 244, 152), WOOD[2])
    c.solid(c.rect(230, 126, 238, 132), R("#7a8aa0")[0])
    darken(c, vignette(c, 1.4))
    c.save(f"{OUT}/bg/inn_bath.png")


@bg("inn_room")
def _():
    c = Canvas(320, 180)
    L = np.clip(light(c, 268, 150, 170, 1.3) * 0.8, 0, 1)
    moon = light(c, 60, 50, 90, 1.4) * 0.35
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.6 + noise2(320, 180, 3, 8) * 0.1, 0, 1), R("#040306", "#0b0709", "#160c0c", "#26120e", "#3d1a10", "#5a2612"))
    halo(c, 60, 60, 90, NIGHT[4], 0.5)
    window_glow(c, 44, 34, 76, 74, NIGHT[3:8], WOOD[0])
    # wardrobe in the corner (where the shadow stands)
    c.paint(c.rect(10, 60, 40, 150), 0.12, WOOD)
    c.solid(c.rect(24, 64, 25, 146), WOOD[0])
    # bed
    c.paint(c.rect(110, 118, 236, 140), 0.3 + L[130] .mean() * 0, R("#2a1a1a", "#3e2622", "#55342c"))
    c.paint(c.rect(108, 96, 114, 148), 0.4, WOOD)
    c.paint(c.rect(232, 108, 238, 148), 0.4, WOOD)
    c.paint(c.rect(114, 112, 138, 120), 0.5, R("#6a6a74", "#8a8a94"))  # pillow
    c.paint(c.rect(130, 116, 232, 132), 0.35 + (c.xx - 130) / 300.0, R("#3a2a3a", "#4e3644", "#6a4a52"))
    # grate fire
    c.paint(c.rect(252, 120, 290, 152), 0.2, ROCK)
    c.solid(c.rect(258, 132, 284, 152), (10, 4, 4))
    fire_shape(c, 271, 151, 18, 9, 5)
    c.solid(c.yy >= 152, WOOD[0])
    c.paint(c.yy >= 152, np.clip(L * 0.6, 0, 1), WOOD)
    # plank walls and floorboards
    planks(c, c.rect(0, 0, 320, 152) & ~c.rect(43, 33, 78, 76) & ~c.rect(10, 60, 40, 150) & ~c.rect(108, 96, 238, 148) & ~c.rect(252, 120, 290, 152), 11, 61, gap=hx("#060404"))
    planks(c, c.yy >= 152, 5, 62, gap=hx("#0a0504"), grain=hx("#1a0c08"), vertical=False)
    # moonlight from the window, laid across the floor
    shaft = c.poly([(60, 152), (104, 152), (150, 176), (96, 176)])
    th = bayer(180, 320)
    a = c.a[..., :3].astype(int)
    m = shaft & (th > 0.72) & ~c.rect(108, 96, 238, 148)
    a[m] = (a[m] * 0.6 + np.array(NIGHT[5]) * 0.4).astype(int)
    c.a[..., :3] = np.clip(a, 0, 255).astype(np.uint8)
    # frost in the window corners
    for (fx, fy) in ((44, 34), (75, 34), (44, 73)):
        for k in range(6):
            c.px(fx + (k if fx < 60 else -k), fy + (k % 3 if fy < 50 else -(k % 3)), NIGHT[9])
    c.solid(c.rect(42, 76, 78, 78), WOOD[2])  # sill
    # wardrobe: panels, a handle, a crack of dark where it stands open
    c.solid(c.rect(13, 66, 22, 100) & ~c.rect(14, 67, 21, 99), WOOD[0])
    c.solid(c.rect(27, 66, 37, 100) & ~c.rect(28, 67, 36, 99), WOOD[0])
    c.solid(c.rect(13, 106, 22, 144) & ~c.rect(14, 107, 21, 143), WOOD[0])
    c.solid(c.rect(27, 106, 37, 144) & ~c.rect(28, 107, 36, 143), WOOD[0])
    c.px(22, 104, GOLD[2]); c.px(27, 104, GOLD[2])
    c.paint(c.rect(8, 56, 42, 60), 0.4, WOOD)  # cornice
    # bed: carved posts, a quilt with a stitched pattern, a rumpled sheet
    for bx in (108, 232):
        c.solid(c.rect(bx + 1, 92, bx + 5, 96), WOOD[3]); c.px(bx + 2, 92, WOOD[5])
    for qx in range(140, 232, 8):
        for qy in (120, 126):
            c.px(qx, qy, hx("#7a5a64"))
            c.px(qx + 4, qy + 3, hx("#2e1e2a"))
    c.solid(c.line_mask([(130, 132), (150, 134), (170, 132), (200, 135), (232, 132)]), hx("#8a7a84"))
    # washstand with a basin and a stub of candle
    c.paint(c.rect(244, 104, 252, 106), 0.5, WOOD)
    c.paint(c.rect(84, 112, 104, 115), 0.55, WOOD)
    c.solid(c.rect(86, 115, 88, 150) | c.rect(100, 115, 102, 150), WOOD[1])
    c.paint(c.ellipse(94, 111, 7, 2) & (c.yy <= 112), 0.5, R("#6a6a74", "#9a9aa4", "#c8c8d0"))
    candle(c, 99, 112, 4)
    # a rag rug by the bed
    rug(c, 150, 154, 226, 166, R("#1e1418", "#3a2026", "#5a2e30"), hx("#2a1210"), 63)
    cobweb(c, 319, 0, 12, NIGHT[4], flip=True)
    darken(c, vignette(c, 1.6))
    c.save(f"{OUT}/bg/inn_room.png")


@bg("dream")
def _():
    c = Canvas(320, 180)
    n = noise2(320, 180, 30, 99, 4)
    t = np.clip(light(c, 160, 100, 220, 1.0) * 0.7 + n * 0.4, 0, 1)
    c.paint(c.rect(0, 0, 320, 180), t, REDSTONE + [WARM[6], WARM[7]])
    # the enormous bed, far off
    c.paint(c.rect(110, 112, 214, 140), 0.5, BLOOD)
    c.paint(c.rect(104, 70, 112, 140) | c.rect(212, 70, 220, 140), 0.3, REDSTONE)
    c.paint(c.rect(104, 64, 220, 72), 0.6, BLOOD)
    for x in (30, 290):
        c.paint(c.rect(x - 6, 120, x + 6, 132), 0.2, ROCK)
        fire_shape(c, x, 120, 14, 22, x)
    darken(c, vignette(c, 2.0))
    c.save(f"{OUT}/bg/dream.png")


@bg("road_far")
def _():
    c = Canvas(640, 180)
    n = noise2(640, 180, 70, 41)
    c.paint(c.rect(0, 0, 640, 180), np.clip(c.yy / 150.0 * 0.8 + (n - 0.5) * 0.25 + 0.1, 0, 1), ASH)
    p1 = ridge(640, 92, 26, 42, 0.9, sharp=True)
    m = c.yy > p1[c.xx]
    nn = noise2(640, 180, 5, 43)
    c.paint(m, np.clip(0.2 + nn * 0.5 - (c.yy - p1[c.xx]) / 120, 0, 1), ROCK + [R("#3a3440")[0]])
    snow = m & (nn > 0.55) & (c.yy < p1[c.xx] + 30)
    c.paint(snow, 0.6, SNOW[2:7])
    p2 = ridge(640, 128, 10, 44, 1.6, sharp=True)
    m2 = c.yy > p2[c.xx]
    c.paint(m2, 0.15 + nn * 0.2, ROCK)
    c.solid(m2 & (c.yy < p2[c.xx] + 2), SNOW[4])
    c.save(f"{OUT}/bg/road_far.png")


@bg("road_near")
def _():
    W = 2400
    c = Canvas(W, 180)
    surf = ridge(W, 148, 2, 51, 1.5, octaves=2)
    n = noise2(W, 180, 12, 52)
    m = c.yy >= surf[c.xx]
    c.paint(m, np.clip(0.75 - (c.yy - 148) / 70.0 + (n - 0.5) * 0.35, 0, 1), SNOW)
    ruts = (np.abs(c.yy - 160) < 1) | (np.abs(c.yy - 168) < 1)
    c.solid(m & ruts & (bayer(180, W) > 0.35), SNOW[3])
    rng = random.Random(53)
    for _ in range(40):
        x = rng.randrange(W)
        h = rng.randint(6, 26)
        w = rng.randint(6, 18)
        rock = c.poly([(x, 150), (x + w * 0.3, 150 - h), (x + w * 0.7, 150 - h * 0.8), (x + w, 150)])
        c.paint(rock, 0.25 + 0.35 * ((c.xx - x) > w / 2), ROCK)
        c.solid(rock & (bayer(180, W) > 0.8), SNOW[5])
    c.save(f"{OUT}/bg/road_near.png")


@bg("pass")
def _():
    c = Canvas(320, 180)
    sky = c.rect(0, 0, 320, 180)
    c.paint(sky, np.clip(0.1 + c.yy / 220.0, 0, 1), R("#1a0c14", "#3a1414", "#6a2418", "#9a3c1c", "#c8622a"))
    lw = ridge(180, 120, 10, 61, 2, sharp=True)
    rw = ridge(180, 210, 10, 62, 2, sharp=True)
    n = noise2(320, 180, 4, 63)
    for y in range(180):
        a = int(lw[y] - (180 - y) * 0.45)
        b = int(rw[y] + (180 - y) * 0.45)
        c.paint(c.rect(0, y, a, y + 1), np.clip(0.1 + n * 0.5, 0, 1), ROCK)
        c.paint(c.rect(b, y, 320, y + 1), np.clip(0.15 + n * 0.5, 0, 1), ROCK)
    edge = light(c, 165, 40, 120, 1.3)
    halo(c, 165, 40, 140, WARM[5], 0.35)
    c.paint(c.yy >= 150, np.clip(0.55 - (c.yy - 150) / 60.0, 0, 1), SNOW)
    rng = random.Random(64)
    for _ in range(30):  # ledges
        x, y = rng.randrange(320), rng.randrange(40, 140)
        if c.a[y, x, 0] < 40:
            c.solid(c.rect(x, y, x + rng.randint(3, 9), y + 1), SNOW[3])
    c.save(f"{OUT}/bg/pass.png")


@bg("carriage_in")
def _():
    c = Canvas(320, 180)
    L = light(c, 160, 40, 220, 1.0)
    pleat = ((c.xx // 6) % 2) * 0.08
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.8 + pleat, 0, 1), R("#120408", "#24070d", "#3a0b13", "#521019", "#6c1820", "#8a2428", "#a83a32"))
    # window
    window_glow(c, 132, 30, 188, 80, NIGHT[1:5], GOLD[1], cross=False)
    rng = random.Random(70)
    for _ in range(50):
        x, y = rng.randrange(132, 188), rng.randrange(30, 80)
        c.px(x, y, NIGHT[8])
    # gold trim
    for y in (24, 96):
        c.paint(c.rect(0, y, 320, y + 2), 0.7, GOLD)
    # benches
    for x0, x1 in ((0, 110), (210, 320)):
        c.paint(c.rect(x0, 100, x1, 144), np.clip(0.25 + L * 0.6, 0, 1), R("#24070d", "#3a0b13", "#521019", "#6c1820", "#8a2428"))
        for bx in range(x0 + 10, x1, 18):
            for by in (110, 124):
                c.px(bx, by, GOLD[3])
        c.paint(c.rect(x0, 140, x1, 150), 0.3, R("#24070d", "#3a0b13", "#521019"))
    c.paint(c.yy >= 150, 0.3, R("#0c0206", "#1a050a", "#2a0a10"))
    # lamp hooks
    for lx in (100, 220):
        c.solid(c.rect(lx, 12, lx + 1, 30), GOLD[2])
        c.solid(c.rect(lx - 2, 30, lx + 3, 38), WARM[9])
        c.px(lx, 33, WARM[10])
    # real folds in the velvet: lit crests, deep valleys
    wall = c.rect(0, 26, 320, 96) & ~c.rect(128, 26, 192, 84)
    fold = np.sin(c.xx / 5.0 + np.sin(c.yy / 23.0) * 0.8)
    a = c.a[..., :3].astype(int)
    lift = (fold > 0.75) & wall & (bayer(180, 320) > 0.3)
    sink = (fold < -0.7) & wall
    a[lift] = np.clip(a[lift] * 1.25 + 10, 0, 255)
    a[sink] = (a[sink] * 0.6).astype(int)
    c.a[..., :3] = a.astype(np.uint8)
    # curtains drawn back from the window, held with gold cord and tassels
    for side in (-1, 1):
        x0 = 160 + side * 34
        cur = c.poly([(x0, 26), (x0 + side * 14, 26), (x0 + side * 6, 60), (x0 + side * 12, 92), (x0 + side * 2, 92), (x0 - side * 3, 60)])
        c.paint(cur, np.clip(0.35 + np.sin(c.xx / 2.0) * 0.2, 0, 1), R("#3a0b13", "#6c1820", "#a83a32", "#c85040"))
        c.solid(c.rect(x0 + side * 2 - 2, 58, x0 + side * 2 + 3, 61), GOLD[3])
        c.solid(c.rect(x0 + side * 2, 61, x0 + side * 2 + 1, 70), GOLD[2])
        c.solid(c.rect(x0 + side * 2 - 1, 70, x0 + side * 2 + 2, 74), GOLD[4])
    # a gilt frame for the window, frost and the moon
    c.solid(c.rect(130, 28, 190, 30) | c.rect(130, 80, 190, 82) | c.rect(130, 28, 132, 82) | c.rect(188, 28, 190, 82), GOLD[3])
    for (gx, gy) in ((130, 28), (188, 28), (130, 80), (188, 80)):
        c.solid(c.rect(gx - 1, gy - 1, gx + 3, gy + 3), GOLD[4])
    c.paint(c.ellipse(172, 42, 5, 5), 0.8, R("#c8d1de", "#e8eef6", "#ffffff"))
    c.solid(c.ellipse(170, 41, 4, 4), NIGHT[2])  # a thin crescent
    for k in range(10):
        c.px(133 + k, 78 - (k % 3), NIGHT[9]); c.px(186 - k, 78 - (k % 2), NIGHT[9])
    # tufted seats: diamond pleats between gold buttons, a rolled front edge
    for x0, x1 in ((0, 110), (210, 320)):
        for by in range(104, 140, 7):
            for bx in range(x0 + 4 + (by // 7 % 2) * 6, x1 - 2, 12):
                c.px(bx, by, GOLD[4])
                c.solid(c.line_mask([(bx - 5, by + 3), (bx, by), (bx + 5, by + 3)]) & (bayer(180, 320) > 0.4), hx("#24070d"))
        c.paint(c.rect(x0, 138, x1, 141), 0.75, R("#521019", "#8a2428", "#c8503a"))
        c.solid(c.rect(x0, 150, x1, 151), GOLD[2])
    # a rug with a border on the carriage floor
    rug(c, 104, 152, 216, 178, R("#14040a", "#2a0810", "#4a1018"), GOLD[1], 71)
    # lamps: glass panes in brass
    for lx in (100, 220):
        c.solid(c.rect(lx - 3, 29, lx + 4, 30) | c.rect(lx - 3, 38, lx + 4, 39), GOLD[3])
        c.solid(c.rect(lx - 3, 30, lx - 2, 38) | c.rect(lx + 3, 30, lx + 4, 38), GOLD[2])
        halo(c, lx, 34, 40, WARM[7], 0.4)
    darken(c, vignette(c, 1.4))
    c.save(f"{OUT}/bg/carriage_in.png")


def manor_house(c, cx, base, scale=1.0, lit=True):
    """The black manor: towers crowding over each other, red-gold windows."""
    rng = random.Random(81)
    s = scale
    n = noise2(c.w, c.h, 2.5, 82, 2)
    towers = [(-46, 34, 10), (-30, 56, 12), (-12, 70, 9), (2, 92, 11), (18, 62, 12), (34, 44, 10), (50, 30, 12), (-60, 20, 14), (64, 22, 9)]
    for dx, h, w in sorted(towers, key=lambda t: -t[1]):
        x0 = cx + dx * s
        y0 = base - h * s
        body = c.rect(int(x0), int(y0), int(x0 + w * s), base)
        c.paint(body, np.clip(0.15 + n * 0.35, 0, 1), ROCK + [REDSTONE[4]])
        roof = c.poly([(x0 - 2 * s, y0), (x0 + w * s / 2, y0 - 12 * s - rng.random() * 8 * s), (x0 + w * s + 2 * s, y0)])
        c.paint(roof, 0.15 + n * 0.2, ROCK)
        for wy in range(int(y0 + 4 * s), base - 4, max(3, int(9 * s))):
            for wx in range(int(x0 + 2 * s), int(x0 + w * s - 2 * s), max(3, int(5 * s))):
                if lit:
                    c.solid(c.rect(wx, wy, wx + max(1, int(2 * s)), wy + max(1, int(3 * s))), WARM[8] if rng.random() < 0.7 else WARM[6])
                else:
                    c.solid(c.rect(wx, wy, wx + max(1, int(2 * s)), wy + max(1, int(3 * s))), NIGHT[1])
    # red veins
    th = bayer(c.h, c.w)
    vein = (noise2(c.w, c.h, 6, 83) > 0.62) & (th > 0.5)
    return vein


@bg("manor_ext")
def _():
    c = Canvas(320, 180)
    n = noise2(320, 180, 50, 84)
    c.paint(c.rect(0, 0, 320, 180), np.clip(c.yy / 150.0 * 0.7 + (n - 0.5) * 0.3 + 0.05, 0, 1), ASH)
    # frozen lake, white as bone
    lake = c.yy >= 132
    c.paint(lake, np.clip(0.55 + (c.yy - 132) / 140 + (noise2(320, 180, 20, 85) - 0.5) * 0.3, 0, 1), R("#7a8090", "#9aa0ac", "#b8bcc4", "#d6d6d8", "#ecebe6"))
    for _ in range(6):
        pass
    # the rock spur
    spur = c.poly([(60, 180), (90, 130), (120, 118), (210, 116), (250, 126), (290, 180)])
    c.paint(spur, np.clip(0.1 + noise2(320, 180, 5, 86) * 0.5, 0, 1), ROCK)
    manor_house(c, 160, 118, 1.0)
    # heat shimmer: no snow near the house; snow halo stops
    halo(c, 160, 70, 120, WARM[6], 0.25)
    # steps
    for i in range(8):
        c.paint(c.rect(146 - i * 3, 118 + i * 5, 176 + i * 3, 121 + i * 5), 0.4, ROCK)
    # barracks against the cliff
    c.paint(c.rect(246, 128, 286, 142), 0.3, ROCK)
    c.solid(c.rect(260, 133, 263, 137), WARM[5])
    darken(c, vignette(c, 1.0))
    c.save(f"{OUT}/bg/manor_ext.png")


def manor_hall(lit=True):
    c = Canvas(320, 180)
    if lit:
        L = np.clip(light(c, 0, 130, 160) + light(c, 320, 130, 160) + light(c, 160, 110, 110) * 0.5, 0, 1)
    else:
        L = light(c, 160, 160, 200) * 0.2
    n = noise2(320, 180, 3, 91, 2)
    wall = c.rect(0, 0, 320, 150)
    ramp = ROCK + ([REDSTONE[3], WARM[5], WARM[6]] if lit else [NIGHT[2], NIGHT[3]])
    c.paint(wall, np.clip(L * 0.7 + n * 0.25, 0, 1), ramp)
    # a damask in the stone: a repeating flame-lily, worn in places
    motif = np.zeros((16, 12), bool)
    for (mx, my) in ((6, 1), (5, 2), (7, 2), (6, 3), (4, 4), (8, 4), (3, 5), (9, 5), (6, 5), (5, 6), (7, 6), (6, 7), (6, 8), (4, 9), (8, 9), (5, 10), (7, 10), (6, 11), (2, 8), (10, 8), (6, 13), (6, 14)):
        motif[my, mx] = True
    dm = np.tile(motif, (180 // 16 + 1, 320 // 12 + 1))[:180, :320]
    shift_rows = ((c.yy // 16) % 2 == 1)
    dm2 = np.roll(np.tile(motif, (180 // 16 + 1, 320 // 12 + 1))[:180, :320], 6, axis=1)
    dm = np.where(shift_rows, dm2, dm)
    worn = noise2(320, 180, 6, 93) > 0.38
    c.solid(dm & wall & worn & (c.yy > 22) & (c.yy < 112), REDSTONE[4] if lit else NIGHT[3])
    # wainscot panels along the lower wall
    c.paint(c.rect(0, 112, 320, 150), np.clip(0.15 + L * 0.5, 0, 1), WOOD)
    for x in range(4, 320, 26):
        c.solid(c.rect(x, 116, x + 22, 146) & ~c.rect(x + 1, 117, x + 21, 145), WOOD[0])
        c.solid(c.rect(x + 1, 117, x + 21, 118), WOOD[4] if lit else WOOD[2])
    c.paint(c.rect(0, 110, 320, 113), 0.6, WOOD)
    for x in range(0, 320, 64):  # beams
        c.paint(c.rect(x, 0, x + 6, 16), 0.2, WOOD)
    c.paint(c.rect(0, 14, 320, 20), 0.25, WOOD)
    sr = REDSTONE if lit else NIGHT[:6]
    for i, px in enumerate((56, 104, 196, 244)):
        frame_portrait(c, px, 40, 22, 32, sr, 100 + i)
    for hx_ in (0, 298):  # hearths, ox-sized
        c.paint(c.rect(hx_, 70, hx_ + 22, 150), 0.3, ROCK)
        c.solid(c.rect(hx_ + 2 if hx_ else 0, 96, hx_ + 20 if hx_ else 20, 150), (8, 4, 4))
        if lit:
            fire_shape(c, hx_ + 11 if hx_ else 10, 148, 20, 34, hx_)
    for bx in (88, 228):  # braziers
        c.solid(c.rect(bx, 120, bx + 2, 150), (16, 12, 12))
        c.paint(c.rect(bx - 5, 114, bx + 7, 120), 0.4, ROCK)
        if lit:
            fire_shape(c, bx + 1, 114, 10, 12, bx)
    fl = c.yy >= 150
    c.paint(fl, np.clip(0.1 + L * 0.6 + ((c.xx // 16 + c.yy // 8) % 2) * 0.06, 0, 1), ramp)
    # polished stone: the fires reflected in long smears
    if lit:
        for rx in (10, 89, 229, 309):
            for y in range(152, 176, 2):
                w = 3 + (y - 150) // 6
                c.solid(c.rect(rx - w // 2, y, rx + w // 2 + 1, y + 1) & (bayer(180, 320) > 0.55), WARM[5])
    for y in range(150, 180, 8):
        c.solid(c.rect(0, y, 320, y + 1), ROCK[0])
    darken(c, vignette(c, 1.3))
    return c


@bg("manor_hall")
def _():
    manor_hall(True).save(f"{OUT}/bg/manor_hall.png")


@bg("manor_dark")
def _():
    manor_hall(False).save(f"{OUT}/bg/manor_dark.png")


@bg("small_hall")
def _():
    c = Canvas(320, 180)
    L = np.clip(light(c, 260, 120, 190) + light(c, 150, 100, 150) * 0.6, 0, 1)
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.75 + noise2(320, 180, 3, 93) * 0.2, 0, 1), LITSTONE)
    c.paint(c.rect(240, 80, 300, 150), 0.3, ROCK)
    c.solid(c.rect(248, 100, 292, 150), (8, 4, 4))
    fire_shape(c, 270, 148, 40, 38, 9)
    frame_portrait(c, 40, 36, 24, 34, REDSTONE, 7)
    # long table
    c.paint(c.rect(40, 122, 230, 130), 0.4 + 0 * L, WOOD)
    c.solid(c.rect(40, 120, 230, 122), R("#d8d0c4")[0])  # cloth
    c.solid(c.rect(50, 130, 54, 154) | c.rect(216, 130, 220, 154), WOOD[1])
    rng = random.Random(94)
    foods = [R("#7a4a22")[0], R("#9a2a20")[0], R("#d8b060")[0], R("#c03828")[0], R("#e0d070")[0], R("#6a3a1a")[0]]
    for x in range(48, 226, 9):
        col = rng.choice(foods)
        h = rng.randint(2, 5)
        c.solid(c.ellipse(x + 3, 119 - h / 2, 4, h / 2 + 0.5), col)
        c.px(x + 4, 118 - h, WARM[9])
    for x in range(60, 226, 30):  # candles & glasses
        c.solid(c.rect(x, 104, x + 1, 118), R("#e8dcc0")[0])
        c.px(x, 103, WARM[10])
        halo(c, x, 103, 18, WARM[8], 0.4)
    c.paint(c.yy >= 150, np.clip(0.1 + L * 0.5, 0, 1), ROCK + [REDSTONE[3]])
    darken(c, vignette(c, 1.3))
    c.save(f"{OUT}/bg/small_hall.png")


@bg("stairs_wide")
def _():
    W = 1100
    c = Canvas(W, 180)
    n = noise2(W, 180, 3, 95, 2)
    L = np.zeros((180, W))
    for x in range(60, W, 140):
        L = np.maximum(L, light(c, x, 70, 70, 1.4))
    c.paint(c.rect(0, 0, W, 180), np.clip(L * 0.7 + n * 0.25, 0, 1), LITSTONE)
    # curving stone of the tower: vertical ribs
    for x in range(0, W, 46):
        c.paint(c.rect(x, 0, x + 4, 180), 0.25, ROCK)
    for i, x in enumerate(range(90, W, 140)):
        frame_portrait(c, x, 46, 20, 30, REDSTONE, 200 + i)
    for x in range(60, W, 140):
        c.solid(c.rect(x, 74, x + 2, 84), R("#e8dcc0")[0])
        c.px(x, 73, WARM[10])
        c.px(x + 1, 72, WARM[9])
    # spiral steps, seen edge-on
    for x in range(0, W, 10):
        y = 150 + (2 if (x // 10) % 2 else 0)
        c.paint(c.rect(x, 150, x + 10, 180), np.clip(0.2 + L[150, min(x, W - 1)] * 0.4, 0, 1), ROCK + [REDSTONE[3]])
        c.solid(c.rect(x, 150, x + 10, 151), REDSTONE[4])
        c.solid(c.rect(x, 150, x + 1, 180), ROCK[0])
    darken(c, np.clip(1 - c.yy / 40.0, 0, 1) * 0.8)
    c.save(f"{OUT}/bg/stairs_wide.png")


@bg("red_room")
def _():
    c = Canvas(320, 180)
    L = np.clip(light(c, 10, 120, 150) + light(c, 310, 120, 150) + light(c, 170, 70, 120) * 0.5, 0, 1)
    n = noise2(320, 180, 3, 96, 2)
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.65 + n * 0.25, 0, 1), REDSTONE + [WARM[6], WARM[7]])
    for y in range(0, 150, 10):  # block courses
        c.solid(c.rect(0, y, 320, y + 1) & (bayer(180, 320) > 0.3), REDSTONE[1])
    c.paint(c.rect(0, 14, 320, 22), 0.2, WOOD)  # beam
    c.solid(c.ellipse(170, 24, 4, 3) & ~c.ellipse(170, 24, 2, 1.5), (40, 34, 36))  # iron ring
    # great bed on the left, hung with red
    c.paint(c.rect(26, 110, 120, 140), 0.5, BLOOD)
    c.paint(c.rect(22, 50, 30, 148) | c.rect(116, 50, 124, 148), 0.3, WOOD)
    c.paint(c.rect(22, 44, 124, 54), 0.7, BLOOD)
    c.paint(c.rect(30, 54, 42, 110), np.clip(0.3 + ((c.xx // 3) % 2) * 0.2, 0, 1), BLOOD)
    c.paint(c.rect(104, 54, 116, 110), np.clip(0.3 + ((c.xx // 3) % 2) * 0.2, 0, 1), BLOOD)
    c.paint(c.rect(30, 104, 116, 114), 0.75, BLOOD)
    # the portrait: red armour, crown, woman in black beside him
    px, py, pw, ph = 140, 40, 42, 40
    c.paint(c.rect(px - 3, py - 3, px + pw + 3, py + ph + 3), 0.8, GOLD)
    c.paint(c.rect(px, py, px + pw, py + ph), np.clip(0.2 + (c.yy - py) / 80, 0, 1), REDSTONE)
    for i in range(pw):
        for j in range(random.Random(i).randint(2, 9)):
            c.px(px + i, py + ph - 1 - j, WARM[random.Random(i * 7 + j).choice([4, 5, 6])])
    c.paint(c.poly([(px + 10, py + ph - 4), (px + 13, py + 18), (px + 21, py + 18), (px + 24, py + ph - 4)]), 0.6, BLOOD)
    c.solid(c.ellipse(px + 17, py + 13, 4, 4), (14, 8, 8))  # burned face
    c.solid(c.rect(px + 14, py + 7, px + 21, py + 9), GOLD[4])  # crown
    c.solid(c.poly([(px + 27, py + ph - 4), (px + 29, py + 18), (px + 34, py + 18), (px + 36, py + ph - 4)]), (16, 12, 20))
    c.solid(c.ellipse(px + 31, py + 14, 3, 3.5), R("#e8dcd8")[0])
    c.px(px + 32, py + 14, (255, 40, 40))
    # fire baskets in the corners
    for x in (10, 306):
        c.solid(c.rect(x - 1, 122, x + 2, 150), (24, 18, 18))
        c.paint(c.rect(x - 7, 114, x + 8, 122), 0.4, ROCK)
        fire_shape(c, x, 114, 14, 22, x)
    # rug
    c.paint(c.yy >= 150, np.clip(0.2 + L * 0.5, 0, 1), REDSTONE)
    c.paint(c.ellipse(190, 162, 80, 9), 0.6, BLOOD)
    darken(c, vignette(c, 1.4))
    c.save(f"{OUT}/bg/red_room.png")


@bg("courtyard")
def _():
    c = Canvas(320, 180)
    c.paint(c.rect(0, 0, 320, 180), np.clip(c.yy / 200.0 + 0.1, 0, 1), ASH)
    wall = c.rect(0, 30, 320, 140)
    n = noise2(320, 180, 3, 97, 2)
    c.paint(wall, np.clip(0.15 + n * 0.4, 0, 1), ROCK + [REDSTONE[3]])
    for x in range(20, 320, 40):
        window_glow(c, x, 60, x + 6, 74, WARM, ROCK[0], cross=False)
    c.paint(c.rect(0, 20, 320, 30), 0.2, ROCK)
    for x in range(0, 320, 12):
        c.paint(c.rect(x, 14, x + 7, 20), 0.2, ROCK)
    c.paint(c.yy >= 140, np.clip(0.6 - (c.yy - 140) / 90 + (noise2(320, 180, 6, 98) - 0.5) * 0.5, 0, 1), SNOW)
    rng = random.Random(99)
    for _ in range(40):  # trampled marks
        x, y = rng.randrange(320), rng.randrange(146, 178)
        c.solid(c.rect(x, y, x + 3, y + 1), SNOW[2])
    c.save(f"{OUT}/bg/courtyard.png")


@bg("manor_bath")
def _():
    c = Canvas(320, 180)
    L = np.clip(light(c, 160, 150, 170) * 0.7, 0, 1)
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.6 + noise2(320, 180, 3, 101, 2) * 0.25, 0, 1), REDSTONE)
    for x in range(24, 320, 44):  # coal niches
        c.solid(c.rect(x, 70, x + 14, 84), (10, 3, 3))
        for k in range(14):
            c.px(x + k, 83, WARM[7 + (k % 3)])
            c.px(x + k, 82, WARM[6 + (k % 2)])
        halo(c, x + 7, 80, 40, WARM[6], 0.5)
    c.paint(c.yy >= 130, 0.35, REDSTONE)
    pool = c.ellipse(160, 150, 120, 18)
    c.paint(pool, np.clip(0.3 + (c.yy - 132) / 60.0, 0, 1), R("#1a0608", "#2e0a0e", "#4a1418", "#6a2020"))
    c.solid(pool & (c.yy < 136) & (bayer(180, 320) > 0.5), WARM[5])
    stone_blocks(c, c.rect(0, 0, 320, 130), 30, 14, 109, mortar=REDSTONE[0], chip=REDSTONE[1], lit=True)
    # columns between the niches
    for x in range(2, 320, 44):
        c.paint(c.rect(x, 20, x + 10, 130), np.clip(0.25 + (c.xx - x) / 14, 0, 1), REDSTONE)
        c.paint(c.rect(x - 2, 18, x + 12, 22) | c.rect(x - 2, 126, x + 12, 130), 0.55, REDSTONE)
    # tiles around the pool, in a border pattern
    for y in range(130, 180, 6):
        c.solid(c.rect(0, y, 320, y + 1) & ~c.ellipse(160, 150, 121, 19), REDSTONE[0])
        for x in range((y // 6 % 2) * 6, 320, 12):
            c.solid(c.rect(x, y, x + 1, y + 6) & ~c.ellipse(160, 150, 121, 19), REDSTONE[0])
    rim = c.ellipse(160, 150, 124, 21) & ~c.ellipse(160, 150, 120, 18)
    c.paint(rim, np.clip(0.5 + (150 - c.yy) / 30, 0, 1), REDSTONE)
    # the water: reflections of the coals, slow rings
    pool = c.ellipse(160, 150, 120, 18)
    for x in range(24, 320, 44):
        for k in range(0, 14, 2):
            c.px(x + k, 138 + (k % 4) // 2, WARM[6])
            c.px(x + k + 1, 142, WARM[4])
    for rr in (10, 18, 26):
        ring = c.ellipse(176, 152, rr, rr / 5) & ~c.ellipse(176, 152, rr - 1, rr / 5 - 0.6)
        c.solid(ring & pool & (bayer(180, 320) > 0.45), R("#6a2020")[0])
    # a folded towel and a jar of oil on the rim
    c.paint(c.rect(258, 132, 274, 137), np.clip((c.yy - 132) / 6, 0, 1), R("#c8bcb0", "#a89a8c", "#7a6c60"))
    c.paint(c.ellipse(284, 132, 3, 4), 0.5, R("#4a1a10", "#7a3a1a", "#a8602a"))
    c.px(284, 127, GOLD[3])
    darken(c, vignette(c, 1.4))
    c.save(f"{OUT}/bg/manor_bath.png")


@bg("guardroom")
def _():
    c = Canvas(320, 180)
    L = np.clip(light(c, 150, 100, 170) * 0.8, 0, 1)
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.6 + noise2(320, 180, 3, 102, 2) * 0.25, 0, 1), ROCK + [R("#3a2e2a")[0], R("#55413a")[0]])
    for y in range(0, 150, 9):
        c.solid(c.rect(0, y, 320, y + 1) & (bayer(180, 320) > 0.4), ROCK[0])
    # saber on the wall
    c.solid(c.line_mask([(210, 60), (250, 50)], 1), R("#a8aab4")[0])
    c.solid(c.rect(206, 58, 212, 64), GOLD[3])
    # door
    c.paint(c.rect(20, 70, 50, 150), 0.3, WOOD)
    # a soldier's cot, the blanket folded square at its foot
    c.paint(c.rect(256, 126, 318, 132), 0.5, WOOD)
    c.solid(c.rect(258, 132, 260, 150) | c.rect(314, 132, 316, 150), WOOD[1])
    c.paint(c.rect(258, 120, 316, 126), 0.45, R("#3a3a34", "#55554c", "#6e6e64"))
    c.paint(c.rect(260, 116, 272, 121), 0.6, R("#8a8a84", "#aaa8a0"))  # pillow
    c.paint(c.rect(296, 113, 314, 120), np.clip(0.3 + (c.yy - 113) / 14, 0, 1), R("#2a3226", "#3c4636", "#566248"))
    for y in (115, 117):
        c.solid(c.rect(296, y, 314, y + 1), hx("#202618"))  # the folds, sharp enough to cut
    # card table
    c.paint(c.rect(110, 124, 200, 130), 0.5, WOOD)
    c.solid(c.rect(116, 130, 118, 152) | c.rect(192, 130, 194, 152), WOOD[1])
    for x in (130, 150, 172):
        c.solid(c.rect(x, 122, x + 4, 124), R("#e0d8c8")[0])
    # a dented tin flask
    c.paint(c.rect(158, 115, 165, 124), np.clip((c.xx - 158) / 7, 0, 1), R("#4a4c54", "#7a7c86", "#a8aab4"))
    c.solid(c.rect(160, 113, 163, 115), hx("#3a3a40"))
    c.px(162, 119, hx("#3a3c44")); c.px(163, 120, hx("#3a3c44"))  # the dent
    c.solid(c.rect(150, 40, 151, 70), (20, 16, 16))
    c.solid(c.rect(147, 70, 154, 76), WARM[9])
    c.paint(c.yy >= 150, np.clip(0.15 + L * 0.5, 0, 1), ROCK + [R("#3a2e2a")[0]])
    stone_blocks(c, c.rect(0, 0, 320, 150) & ~c.rect(20, 70, 50, 150), 22, 9, 105, mortar=ROCK[0], chip=ROCK[1], lit=True)
    # the door: planks, iron bands, a ring, the latch left up
    planks(c, c.rect(20, 70, 50, 150), 6, 106, gap=WOOD[0], grain=WOOD[1])
    for by in (82, 130):
        c.solid(c.rect(20, by, 50, by + 2), hx("#26242a"))
    c.solid(c.ellipse(45, 112, 2, 2) & ~c.ellipse(45, 112, 1, 1), hx("#5a5a64"))
    c.solid(c.rect(18, 68, 52, 70) | c.rect(18, 70, 20, 150) | c.rect(50, 70, 52, 150), ROCK[4])
    # a rifle rack with one empty peg
    c.paint(c.rect(70, 70, 100, 73), 0.5, WOOD)
    for k, rx in enumerate((74, 82, 90)):
        if k == 2:
            c.solid(c.rect(rx, 73, rx + 2, 76), WOOD[2])
            continue
        c.solid(c.line_mask([(rx, 73), (rx + 1, 112)]), hx("#2a1e14"))
        c.px(rx, 72, hx("#7a7a84"))
    # a map pinned up, a coat on a hook
    c.paint(c.rect(178, 80, 196, 94), np.clip(0.2 + (c.xx - 178) / 60, 0, 1), R("#4a4230", "#6a5e44", "#8a7c5a"))
    c.solid(c.line_mask([(181, 85), (186, 89), (193, 86)]), hx("#3a2a1a"))
    c.px(190, 87, hx("#8a1a1a")); c.px(178, 80, hx("#8a8a94")); c.px(195, 80, hx("#8a8a94"))
    c.solid(c.rect(230, 70, 232, 72), hx("#5a5a64"))
    coat = c.poly([(228, 72), (234, 72), (238, 76), (239, 106), (236, 108), (226, 108), (223, 106), (224, 76)])
    c.paint(coat, np.clip(0.2 + (c.xx - 222) / 30, 0, 1), R("#1e221a", "#2a2e26", "#3c4236"))
    c.solid(c.line_mask([(231, 74), (231, 106)]), hx("#141810"))  # the front opening
    c.solid(c.rect(226, 90, 237, 91), hx("#3a2a1c"))  # belt
    for y in (80, 86, 96): c.px(232, y, GOLD[2])  # buttons
    candle(c, 186, 124, 5)
    cobweb(c, 0, 0, 14, ROCK[5])
    darken(c, vignette(c, 1.4))
    c.save(f"{OUT}/bg/guardroom.png")


def cellar(lit=True):
    c = Canvas(320, 180)
    n = noise2(320, 180, 6, 103, 3)
    L = light(c, 250, 90, 160) * (0.6 if lit else 0.15)
    ice = R("#04060a", "#0a1018", "#121c28", "#1c2c3c", "#2a4054", "#40607a", "#6a8ca8")
    c.paint(c.rect(0, 0, 320, 180), np.clip(n * 0.4 + L * 0.6, 0, 1), ice)
    # wards
    if lit:
        rng = random.Random(104)
        for _ in range(14):
            x, y = rng.randrange(10, 300), rng.randrange(20, 120)
            for k in range(rng.randint(4, 9)):
                c.px(x + k, y + int(2 * math.sin(k)), REDSTONE[6])
    # cell: stone shelf + bars
    c.paint(c.rect(40, 124, 140, 132), 0.3, ROCK)
    for x in range(30, 170, 10):
        c.solid(c.rect(x, 30, x + 2, 152), R("#2a2a30")[0])
        c.px(x + 1, 40, R("#5a5a64")[0])
    c.solid(c.rect(28, 30, 172, 33) | c.rect(28, 100, 172, 102), R("#2a2a30")[0])
    # steps on the right
    for i in range(8):
        c.paint(c.rect(200 + i * 14, 150 - i * 12, 320, 152 - i * 12), 0.3 + L[100, 250] * 0.6, ROCK + [ice[4]])
    c.paint(c.yy >= 150, np.clip(0.2 + L * 0.5, 0, 1), ice)
    stone_blocks(c, c.rect(0, 0, 320, 150), 24, 12, 107, mortar=ice[0], chip=ice[1], lit=True)
    # frost creeping down from the ceiling, damp running out of the joints
    rng = random.Random(108)
    for _ in range(18):
        x = rng.randrange(0, 320)
        drip_stain(c, x, 0, rng.randint(14, 40), ice[5] if lit else ice[3], rng.randrange(999))
    for x in range(0, 320):
        if rng.random() < 0.5:
            c.px(x, rng.randint(0, 3), ice[6])
    # in the cell: straw, a bucket, a chain bolted to the wall
    for _ in range(80):
        x, y = rng.randrange(40, 160), rng.randrange(146, 152)
        c.px(x, y, R("#5a4a2a", "#7a6a3a", "#3a2e1a")[rng.randrange(3)])
    c.paint(c.rect(146, 140, 156, 151), np.clip((c.xx - 146) / 10, 0, 1), R("#1a1410", "#2e241a", "#463626"))
    c.solid(c.rect(146, 142, 156, 143) | c.rect(146, 147, 156, 148), hx("#3a3a40"))
    c.solid(c.line_mask([(60, 70), (64, 90), (70, 104), (78, 112)]), hx("#3a3a44"))
    c.solid(c.rect(58, 68, 62, 72), hx("#4a4a54"))
    # the bars: rust at the joints, light along one edge, the gate's lock
    for x in range(30, 170, 10):
        c.px(x, 101, REDSTONE[3]); c.px(x + 1, 32, REDSTONE[3])
        c.solid(c.rect(x + 1, 34, x + 2, 150) & (bayer(180, 320) > 0.6), hx("#4a4a54"))
    c.paint(c.rect(120, 64, 128, 74), 0.6, R("#2a2a30", "#4a4a54", "#6a6a74"))
    c.px(124, 70, hx("#0a0a0c"))
    # puddles on the floor holding the light
    for (px_, pw) in ((196, 18), (250, 26)):
        pud = c.ellipse(px_, 164, pw / 2, 2)
        c.solid(pud, ice[2])
        c.solid(pud & (c.yy == 163) & (bayer(180, 320) > 0.4), ice[5])
    # a torch bracket by the stairs
    c.solid(c.rect(232, 70, 236, 74), hx("#2a2a30"))
    c.solid(c.rect(233, 60, 235, 70), WOOD[2])
    if lit:
        fire_shape(c, 234, 60, 5, 7, 9)
        halo(c, 234, 58, 60, WARM[5], 0.5)
    cobweb(c, 0, 0, 16, ice[4]); cobweb(c, 319, 0, 12, ice[4], flip=True)
    darken(c, vignette(c, 1.6))
    return c


@bg("cellar")
def _():
    cellar(True).save(f"{OUT}/bg/cellar.png")


@bg("cellar_dark")
def _():
    cellar(False).save(f"{OUT}/bg/cellar_dark.png")


def city(c, horizon, burning):
    rng = random.Random(111)
    n = noise2(c.w, c.h, 2.5, 112, 2)
    # walls
    wall = c.rect(40, horizon - 10, 300, horizon + 4)
    c.paint(wall, np.clip(0.4 + n * 0.3, 0, 1), STONE_PALE if not burning else ROCK + [R("#4a4040")[0]])
    for x in range(40, 300, 6):
        c.solid(c.rect(x, horizon - 12, x + 3, horizon - 10), STONE_PALE[3] if not burning else ROCK[3])
    for x in range(48, 296, 4):
        h = rng.randint(6, 20)
        roof = c.rect(x, horizon - 10 - h, x + 4, horizon - 10)
        c.paint(roof, 0.3 + rng.random() * 0.4, STONE_PALE if not burning else ROCK + [REDSTONE[4]])
        if burning and rng.random() < 0.45:
            for k in range(rng.randint(2, 10)):
                c.px(x + rng.randint(0, 3), horizon - 10 - h - k, WARM[rng.choice([7, 8, 9, 10])])
    # towers & cathedral dome
    for tx in (60, 120, 236, 284):
        c.paint(c.rect(tx, horizon - 38, tx + 8, horizon - 10), 0.5, STONE_PALE if not burning else ROCK)
    dome = c.ellipse(178, horizon - 26, 18, 14) & (c.yy < horizon - 18)
    c.paint(dome, np.clip(0.4 + (c.xx - 170) / 60, 0, 1), STONE_PALE if not burning else WARM[4:9])
    c.paint(c.rect(160, horizon - 26, 196, horizon - 10), 0.5, STONE_PALE if not burning else ROCK)
    if burning:
        for sx in (80, 140, 178, 220, 266):  # smoke columns
            col = c.poly([(sx - 4, horizon - 20), (sx + 4, horizon - 20), (sx + 30, 0), (sx - 10, 0)])
            c.paint(col, np.clip(0.2 + noise2(c.w, c.h, 8, sx)[...] * 0.5, 0, 1), R("#0a0606", "#160e0e", "#241818", "#342424"))
    # river
    c.paint(c.poly([(0, horizon + 10), (320, horizon + 2), (320, horizon + 8), (0, horizon + 18)]), 0.5,
            R("#3a5a7a", "#5a7a9a", "#8aa8c0") if not burning else WARM[3:8])


@bg("hill_city")
def _():
    c = Canvas(320, 180)
    c.paint(c.rect(0, 0, 320, 180), np.clip(c.yy / 120.0, 0, 1), R("#2a3450", "#4a5070", "#7a7088", "#b08a8a", "#d8a890", "#e8c8a8"))
    c.paint(c.yy > 100, np.clip(0.2 + (c.yy - 100) / 80, 0, 1), R("#4a5a4a", "#5a6a50", "#6a7a58"))
    city(c, 112, False)
    hill = c.poly([(0, 150), (60, 140), (140, 144), (220, 152), (320, 160), (320, 180), (0, 180)])
    c.paint(hill, np.clip(0.3 + noise2(320, 180, 4, 113) * 0.4, 0, 1), R("#1a2418", "#243020", "#2e3c28", "#3a4a30"))
    c.save(f"{OUT}/bg/hill_city.png")


@bg("hill_burn")
def _():
    c = Canvas(320, 180)
    c.paint(c.rect(0, 0, 320, 180), np.clip(c.yy / 115.0 + (noise2(320, 180, 30, 114) - 0.5) * 0.3, 0, 1), R("#0a0406", "#1a080a", "#3a0e0e", "#6a1a12", "#a83a1c", "#e0702a"))
    c.paint(c.yy > 100, np.clip(0.2 + (c.yy - 100) / 80, 0, 1), R("#1a0a08", "#2a1410", "#3a1c14"))
    city(c, 112, True)
    halo(c, 178, 100, 160, WARM[7], 0.4)
    hill = c.poly([(0, 150), (60, 140), (140, 144), (220, 152), (320, 160), (320, 180), (0, 180)])
    c.paint(hill, np.clip(0.2 + noise2(320, 180, 4, 115) * 0.3, 0, 1), R("#080404", "#140a08", "#24120c", "#3a1a10"))
    c.save(f"{OUT}/bg/hill_burn.png")


@bg("street_wide")
def _():
    W = 1400
    c = Canvas(W, 180)
    c.paint(c.rect(0, 0, W, 180), np.clip(c.yy / 140.0 + (noise2(W, 180, 30, 121) - 0.5) * 0.4, 0, 1), R("#0a0406", "#1e0a0a", "#3e1210", "#6e2014", "#a83c1c"))
    rng = random.Random(122)
    x = 0
    while x < W:
        w = rng.randint(30, 60)
        h = rng.randint(50, 100)
        house = c.rect(x, 150 - h, x + w - 2, 150)
        c.paint(house, np.clip(0.15 + noise2(W, 180, 3, x)[...] * 0.3, 0, 1), ROCK + [R("#3a2a24")[0]])
        roof = c.poly([(x - 2, 150 - h), (x + w / 2, 150 - h - 14), (x + w, 150 - h)])
        c.paint(roof, 0.2, ROCK)
        for wy in range(150 - h + 8, 140, 14):
            for wx in range(x + 5, x + w - 8, 11):
                if rng.random() < 0.6:
                    c.paint(c.rect(wx, wy, wx + 5, wy + 7), 0.7 + rng.random() * 0.3, WARM)
                    halo(c, wx + 2, wy + 3, 14, WARM[8], 0.4)
        x += w
    c.paint(c.yy >= 150, np.clip(0.25 + ((c.xx // 6 + c.yy // 3) % 2) * 0.1 + (c.yy - 150) / 120, 0, 1), ROCK + [R("#3a2a24")[0], WARM[4]])
    c.save(f"{OUT}/bg/street_wide.png")


def throne_hall(mode="lit"):
    c = Canvas(320, 180)
    lit = mode == "lit"
    if lit:
        L = np.clip(light(c, 250, 110, 200) + light(c, 40, 120, 120) * 0.6, 0, 1)
        ramp = R("#0c0a0c", "#1c1618", "#2e2422", "#463430", "#664a3a", "#8a6448", "#b08458")
    else:
        L = light(c, 262, 112, 220, 1.2)
        ramp = R("#020306", "#06080e", "#0e121c", "#1c2230", "#3a4458", "#7884a0", "#c8d4ec")
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.7 + noise2(320, 180, 3, 131, 2) * 0.2, 0, 1), ramp)
    for x in (30, 90, 150, 210):  # pillars
        c.paint(c.rect(x, 10, x + 12, 150), np.clip(0.2 + L * 0.6 + (c.xx - x) / 40, 0, 1), ramp)
        c.paint(c.rect(x - 2, 10, x + 14, 16) | c.rect(x - 2, 144, x + 14, 150), 0.5, ramp)
    # dais & throne
    for i in range(4):
        c.paint(c.rect(232 - i * 6, 126 + i * 6, 300 + i * 4, 132 + i * 6), 0.4 + 0.1 * i, ramp)
    tr = GOLD if lit else WHITE
    dark = R("#120a04", "#24160a") if lit else R("#3a4458", "#7884a0")
    # the back: a crown of carved flames, tallest at the centre
    spires = [(250, 84), (254, 70), (258, 78), (261, 60), (264, 72), (266, 52), (268, 72), (271, 60), (274, 78), (278, 70), (282, 84)]
    back = c.poly([(250, 126)] + spires + [(282, 126)])
    shade = np.clip(0.25 + (c.xx - 250) / 46 + (126 - c.yy) / 160, 0, 1)
    c.paint(back, shade, tr)
    # a sunken panel, its edge caught by the light
    panel = c.poly([(256, 120), (256, 88), (262, 76), (266, 66), (270, 76), (276, 88), (276, 120)])
    c.paint(panel, np.clip(0.05 + (c.xx - 256) / 60, 0, 0.45), tr)
    c.solid(panel & ~np.roll(panel, 1, axis=1), tr[-1])
    # flame grooves carved down the panel
    for gx, top in ((260, 90), (266, 76), (272, 90)):
        for y in range(top, 118, 2):
            c.px(gx + (1 if (y // 4) % 2 else 0), y, dark[0])
    # the rune that waits in the grain (only shows once the light is wrong)
    for (x, y) in ((264, 100), (265, 99), (266, 100), (267, 101), (266, 102), (268, 99)):
        c.px(x, y, tr[1] if lit else WHITE[6])
    # seat and cushion
    c.paint(c.rect(246, 112, 286, 116), np.clip(0.55 + (c.xx - 246) / 90, 0, 1), tr)
    c.solid(c.rect(246, 112, 286, 113), tr[-1])
    cush = c.rect(252, 107, 280, 112)
    c.paint(cush, np.clip(0.2 + (c.xx - 252) / 40 + (112 - c.yy) / 12, 0, 1), R("#3a0808", "#6a1414", "#9a2420") if lit else WHITE)
    # arms that end in curled flames
    for ax, d in ((246, 1), (282, -1)):
        arm = c.poly([(ax, 116), (ax, 100), (ax + 2 * d, 94), (ax + 5 * d, 96), (ax + 4 * d, 102), (ax + 4 * d, 116)])
        c.paint(arm, np.clip(0.45 + (c.xx - ax) * d / 10, 0, 1), tr)
        c.px(ax + 3 * d, 95, tr[-1])
    # legs and plinth
    for lx in (248, 280):
        c.paint(c.rect(lx, 116, lx + 4, 126), 0.5, tr)
    c.paint(c.rect(252, 116, 280, 126), 0.12, dark)
    outline_mask = back | c.rect(246, 100, 290, 126)
    edge = outline_mask & ~(np.roll(outline_mask, 1, 0) & np.roll(outline_mask, -1, 0) & np.roll(outline_mask, 1, 1) & np.roll(outline_mask, -1, 1))
    c.solid(edge & (c.yy < 100) & back, dark[0])
    if mode == "bound":
        # two figures fused on the throne, bound in white
        fig = c.poly([(256, 124), (256, 92), (262, 84), (270, 84), (276, 92), (276, 124)])
        c.paint(fig, 0.2, R("#0a0a12", "#1a1a26", "#2a2a3a"))
        c.solid(c.ellipse(266, 86, 5, 5), (14, 14, 20))
        c.px(264, 86, (255, 40, 40))
        c.px(267, 86, (255, 40, 40))
        rng = random.Random(132)
        for _ in range(26):
            y = rng.randrange(84, 124)
            c.solid(c.rect(254, y, 279, y + 1) & (bayer(180, 320) > 0.4), WHITE[6])
        rng2 = random.Random(133)
        for _ in range(70):  # runes in the stones
            x, y = rng2.randrange(320), rng2.randrange(170)
            c.solid(c.rect(x, y, x + rng2.randint(2, 5), y + 1), WHITE[4])
    # carpet
    carpet = c.poly([(0, 172), (230, 146), (240, 150), (60, 180), (0, 180)])
    c.paint(carpet, np.clip(0.3 + L * 0.5, 0, 1), BLOOD if lit else R("#14060a", "#2a0a10", "#4a1018"))
    darken(c, vignette(c, 1.2))
    return c


@bg("throne_hall")
def _():
    throne_hall("lit").save(f"{OUT}/bg/throne_hall.png")


@bg("throne_bound")
def _():
    throne_hall("bound").save(f"{OUT}/bg/throne_bound.png")


@bg("hall_wide")
def _():
    W = 1100
    c = Canvas(W, 180)
    L = light(c, W - 30, 110, 700, 1.4)
    ramp = R("#020306", "#06080e", "#0e121c", "#1c2230", "#3a4458", "#7884a0", "#c8d4ec")
    c.paint(c.rect(0, 0, W, 180), np.clip(L * 0.8 + noise2(W, 180, 3, 141, 2) * 0.15, 0, 1), ramp)
    for x in range(40, W - 60, 90):
        c.paint(c.rect(x, 10, x + 12, 150), np.clip(0.1 + L * 0.7 + (c.xx - x) / 40, 0, 1), ramp)
    c.paint(c.rect(0, 150, W, 156), np.clip(0.2 + L * 0.6, 0, 1), R("#0a0406", "#1e0810", "#3a0e18"))
    c.paint(c.yy >= 156, np.clip(0.1 + L * 0.6, 0, 1), ramp)
    c.save(f"{OUT}/bg/hall_wide.png")


@bg("lirren")
def _():
    c = Canvas(320, 180)
    c.paint(c.rect(0, 0, 320, 180), np.clip(c.yy / 110.0, 0, 1), list(reversed(SKY_DAY)))
    rng = random.Random(151)
    for _ in range(5):  # clouds
        cx, cy = rng.randrange(320), rng.randrange(10, 50)
        c.solid(c.ellipse(cx, cy, rng.randint(14, 30), rng.randint(3, 6)), hx("#f4f8fc"))
    mt = ridge(320, 84, 10, 152, 1, sharp=True)
    c.paint(c.yy > mt[c.xx], 0.4, R("#6a86a8", "#7a96b4", "#9ab0c8"))
    hills = ridge(320, 104, 8, 153, 1.4)
    m = c.yy > hills[c.xx]
    c.paint(m, np.clip(0.3 + (c.yy - hills[c.xx]) / 90 + noise2(320, 180, 10, 154) * 0.3, 0, 1), list(reversed(GREEN)))
    # vineyard rows
    for y in range(116, 180, 4):
        c.solid(c.rect(0, y, 320, y + 1) & m & (bayer(180, 320) > 0.3), GREEN[1])
    # white stone town by the river
    for x in range(150, 240, 7):
        h = rng.randint(5, 12)
        c.solid(c.rect(x, 112 - h, x + 6, 112), hx("#f0ece0"))
        c.solid(c.poly([(x - 1, 112 - h), (x + 3, 108 - h), (x + 7, 112 - h)]), hx("#c86a48"))
    c.paint(c.poly([(0, 130), (320, 116), (320, 122), (0, 138)]), 0.7, R("#4a7ab0", "#6a9ad0", "#a8d0f0"))
    # orchard trees
    for x in range(10, 320, 26):
        y = 150 + rng.randint(-6, 10)
        c.solid(c.rect(x, y, x + 2, y + 8), WOOD[4])
        c.paint(c.ellipse(x + 1, y - 2, 7, 5), 0.6, GREEN)
        c.px(x + 3, y - 3, hx("#e85a5a"))
    c.save(f"{OUT}/bg/lirren.png")


@bg("ruin_city")
def _():
    c = Canvas(320, 180)
    c.paint(c.rect(0, 0, 320, 180), np.clip(c.yy / 150.0, 0, 1), ASH)
    rng = random.Random(161)
    for x in range(0, 320, 5):
        h = rng.randint(10, 60)
        jag = rng.randint(0, 6)
        c.paint(c.poly([(x, 150), (x, 150 - h), (x + 2, 150 - h - jag), (x + 5, 150 - h + 4), (x + 5, 150)]), 0.15 + rng.random() * 0.2, ROCK + [ASH[2]])
    # caved dome
    c.paint(c.ellipse(200, 96, 26, 22) & (c.yy < 96) & ~c.ellipse(206, 86, 14, 14), 0.3, ROCK + [ASH[3]])
    c.paint(c.yy >= 150, np.clip(0.2 + (noise2(320, 180, 5, 162) - 0.5) * 0.5, 0, 1), ROCK + [ASH[3]])
    c.save(f"{OUT}/bg/ruin_city.png")


@bg("crypt")
def _():
    c = Canvas(320, 180)
    L = light(c, 160, 70, 180, 1.2)
    c.paint(c.rect(0, 0, 320, 180), np.clip(L * 0.6 + noise2(320, 180, 3, 171, 2) * 0.25, 0, 1), ROCK + [STONE_PALE[1], STONE_PALE[2]])
    for i, x in enumerate((96, 146, 196)):
        c.paint(c.rect(x, 128, x + 32, 150), np.clip(0.3 + L * 0.6, 0, 1), STONE_PALE)
        c.solid(c.rect(x + 14, 132, x + 18, 146) | c.rect(x + 10, 136, x + 22, 139), STONE_PALE[1])
    c.paint(c.yy >= 150, np.clip(0.2 + L * 0.4, 0, 1), ROCK + [STONE_PALE[1]])
    c.solid(c.rect(159, 30, 161, 60), (30, 26, 26))
    c.solid(c.rect(157, 60, 163, 64), WARM[8])
    stone_blocks(c, c.rect(0, 0, 320, 150), 26, 13, 172, mortar=ROCK[0], chip=ROCK[1], lit=True)
    # squat pillars holding the low ceiling
    for px_ in (4, 300):
        c.paint(c.rect(px_, 10, px_ + 16, 150), np.clip(0.2 + (c.xx - px_) / 24 + L * 0.3, 0, 1), ROCK + [STONE_PALE[1], STONE_PALE[2]])
        c.paint(c.rect(px_ - 2, 10, px_ + 18, 15), 0.6, ROCK + [STONE_PALE[1], STONE_PALE[2]])
    # burial niches in the walls, a skull or an urn in some
    rng = random.Random(173)
    for row, ny in enumerate((52, 88)):
        for nx in range(14, 320, 34):
            if 90 < nx < 230 and row == 1:
                continue
            c.solid(c.rect(nx, ny, nx + 20, ny + 12), (6, 5, 8))
            c.solid(c.rect(nx, ny + 12, nx + 20, ny + 13), STONE_PALE[1])
            r = rng.random()
            if r < 0.4:
                c.paint(c.ellipse(nx + 10, ny + 8, 3, 3), 0.6, STONE_PALE)
                c.px(nx + 9, ny + 8, (6, 5, 8)); c.px(nx + 11, ny + 8, (6, 5, 8))
            elif r < 0.7:
                c.paint(c.poly([(nx + 6, ny + 12), (nx + 7, ny + 4), (nx + 13, ny + 4), (nx + 14, ny + 12)]), 0.4, R("#2a2420", "#4a3e34", "#6a5a4a"))
    # the slabs: carved names worn away, candles left on them
    for i, x in enumerate((96, 146, 196)):
        for k in range(4):
            c.solid(c.rect(x + 4 + k * 6, 141, x + 8 + k * 6, 142), STONE_PALE[1])
        c.solid(c.rect(x, 128, x + 32, 129), STONE_PALE[4])
        candle(c, x + 27, 128, 3 + i)
    # flagstones
    for y in range(152, 180, 7):
        c.solid(c.rect(0, y, 320, y + 1), ROCK[1])
        for x in range((y // 7 % 2) * 14, 320, 28):
            c.solid(c.rect(x, y, x + 1, y + 7), ROCK[1])
    cobweb(c, 0, 0, 20, STONE_PALE[1]); cobweb(c, 319, 0, 18, STONE_PALE[1], flip=True)
    darken(c, vignette(c, 1.6))
    c.save(f"{OUT}/bg/crypt.png")


@bg("sealed")
def _():
    c = Canvas(320, 180)
    L = light(c, 160, 100, 230, 0.9)
    c.paint(c.rect(0, 0, 320, 180), np.clip(0.25 + L * 0.8, 0, 1), WHITE)
    rng = random.Random(181)
    for y in range(0, 180, 12):
        off = 0 if (y // 12) % 2 else 10
        for x in range(off, 320, 20):
            c.solid(c.rect(x, y, x + 1, y + 12) | c.rect(x, y, x + 20, y + 1), WHITE[2])
            if rng.random() < 0.5:
                for k in range(rng.randint(3, 8)):
                    c.px(x + 4 + k, y + 5 + (k % 3) - 1, WHITE[6])
    # throne like a pearl
    c.paint(c.ellipse(160, 108, 24, 30), np.clip(0.6 + L * 0.4, 0, 1), WHITE)
    fig = c.poly([(152, 130), (152, 98), (158, 90), (166, 90), (170, 98), (170, 130)])
    c.paint(fig, 0.3, R("#5a6278", "#7884a0", "#9aa4bc"))
    c.solid(c.ellipse(161, 92, 5, 5), hx("#6a7088"))
    c.px(159, 93, (255, 40, 40))
    c.save(f"{OUT}/bg/sealed.png")


@bg("chest")
def _():
    c = Canvas(320, 180)
    c.paint(c.rect(0, 0, 320, 180), np.clip(light(c, 260, 60, 260) * 0.6, 0, 1), WARM[:6])
    torso = c.poly([(70, 180), (82, 60), (120, 30), (200, 30), (238, 60), (250, 180)])
    t = np.clip(0.25 + (c.xx - 70) / 260 + light(c, 240, 60, 200) * 0.3, 0, 1)
    c.paint(torso, t, R("#2a140e", "#4a2618", "#6e3e28", "#94583a", "#b8754e", "#d49470", "#e8b090"))
    # collarbones, sternum shadow
    c.solid(c.line_mask([(110, 52), (155, 62)], 1) | c.line_mask([(210, 52), (165, 62)], 1), hx("#7a4630"))
    c.solid(c.rect(159, 66, 161, 140) & (bayer(180, 320) > 0.5), hx("#8a5238"))
    c.solid(c.line_mask([(100, 110), (150, 118)], 1) | c.line_mask([(220, 110), (170, 118)], 1), hx("#8a5238"))
    darken(c, vignette(c, 1.4))
    c.save(f"{OUT}/bg/chest.png")


@bg("black")
def _():
    Canvas(320, 180, hx("#000000")).save(f"{OUT}/bg/black.png")


@bg("white")
def _():
    Canvas(320, 180, hx("#f2f6ff")).save(f"{OUT}/bg/white.png")


# ================================================================== CGs
# Full-screen illustrations for the moments the story turns on. Drawn as
# lit silhouettes: a soft-volume shading from each shape's own outline,
# a key light, and a rim, all dithered.

from PIL import ImageFilter


def vol(c, mask, ramp, light_dir=(-0.6, -0.8), base=0.18, gain=0.75, blur=4.0, extra=None, rim=None, rim_dir=None, rim_w=0.6):
    """Shade a silhouette as if it had volume, lit from light_dir (x, y; screen space)."""
    # the softness scales with the shape, so big forms read as round, not flat
    blur = max(blur, math.sqrt(max(mask.sum(), 1)) / 5.0)
    m = Image.fromarray((mask * 255).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(blur))
    b = np.array(m, dtype=float) / 255.0
    gy, gx = np.gradient(b)
    nx, ny = -gx, -gy
    ln = np.sqrt(nx * nx + ny * ny) + 1e-6
    lx, ly = light_dir
    ll = np.sqrt(lx * lx + ly * ly)
    lam = np.clip((nx * lx + ny * ly) / (ln * ll), 0, 1) * np.clip(ln * blur * 4, 0, 1)
    t = base + gain * (0.45 * b + 0.75 * lam)
    if extra is not None:
        t = t + extra
    c.paint(mask, np.clip(t, 0, 1), ramp)
    if rim is not None:
        rx, ry = rim_dir or light_dir
        rl = np.sqrt(rx * rx + ry * ry)
        facing = (nx * rx + ny * ry) / (ln * rl)
        edge = mask & ~np.roll(mask, (int(round(-ry / rl)), int(round(-rx / rl))), axis=(0, 1))
        inner = mask.copy()
        for dy, dx in ((-2, 0), (2, 0), (0, -2), (0, 2), (-1, -1), (1, 1), (-1, 1), (1, -1)):
            inner &= np.roll(mask, (dy, dx), axis=(0, 1))
        edge2 = mask & ~inner & (facing > rim_w)
        c.solid((edge & (facing > 0.1)) | (edge2 & (bayer(c.h, c.w) > 0.45)), rim)
    return b


def snow_streaks(c, n, seed, ang=(-2.2, 1.0), cols=(SNOW[5], SNOW[6], SNOW[7]), ln=(3, 9)):
    rng = random.Random(seed)
    for _ in range(n):
        x, y = rng.randrange(c.w), rng.randrange(c.h)
        L = rng.randint(*ln)
        col = rng.choice(cols)
        for k in range(L):
            c.px(int(x + ang[0] * k / 2.4), int(y + ang[1] * k / 2.4), col)


def hair_strands(c, root, n, length, ang, wave, seed, ramp, width=3, spread=0.5, curl=0.0):
    """Long flowing hair as many thin wavy strands (dark ramp with sheen)."""
    rng = random.Random(seed)
    mask = np.zeros((c.h, c.w), bool)
    sheen = np.zeros((c.h, c.w), bool)
    for i in range(n):
        a = ang + rng.uniform(-spread, spread)
        x, y = root[0] + rng.uniform(-width, width), root[1] + rng.uniform(-width, width)
        L = length * rng.uniform(0.65, 1.0)
        ph = rng.uniform(0, 6.3)
        for k in range(int(L)):
            aa = a + math.sin(k * wave + ph) * 0.35 + curl * k / L
            x += math.cos(aa)
            y += math.sin(aa)
            xi, yi = int(x), int(y)
            th = max(1, int(3 * (1 - k / L)) + 1)
            for d in range(th):
                if 0 <= xi < c.w and 0 <= yi + d < c.h:
                    mask[yi + d, xi] = True
            if k % 9 == (i % 9) and 0 <= xi < c.w and 0 <= yi < c.h:
                sheen[yi, xi] = True
    c.solid(mask, ramp[0])
    c.solid(mask & (bayer(c.h, c.w) > 0.8), ramp[1])
    c.solid(sheen & mask, ramp[2])
    return mask


@bg("cg_storm")
def _():
    # Chapter One: following her into the white. Wide, for a slow pan.
    c = Canvas(480, 180)
    sky = noise2(480, 180, 60, 7)
    c.paint(c.rect(0, 0, 480, 180), np.clip(0.18 + 0.35 * (c.yy / 180) + sky * 0.25, 0, 1), NIGHT[2:9])
    hz = ridge(480, 118, 6, 3, 0.7)
    far = c.yy > hz[c.xx]
    c.paint(far, np.clip(0.35 + noise2(480, 180, 20, 9) * 0.3 + (c.yy - 118) / 140, 0, 1), SNOW)
    near = c.yy > ridge(480, 150, 8, 5, 1.2)[c.xx]
    c.paint(near, np.clip(0.55 + noise2(480, 180, 14, 4) * 0.35 + light(c, 330, 40, 300) * 0.2, 0, 1), SNOW)
    # the two soldiers, small, far behind her
    for fx, fh in ((96, 15), (120, 14)):
        f = c.poly([(fx - 3, 150), (fx - 2, 150 - fh + 4), (fx + 2, 150 - fh + 4), (fx + 3, 150)]) | c.ellipse(fx, 150 - fh + 3, 2, 2)
        c.solid(f, NIGHT[3])
    # her: hooded, coat whipping, a step ahead of everything
    cx, top, base = 330, 34, 168
    coat = c.poly([(cx - 22, top + 30), (cx - 12, top + 14), (cx + 10, top + 12), (cx + 20, top + 30), (cx + 26, base - 20),
                   (cx + 30, base), (cx - 8, base - 4), (cx - 50, base - 10), (cx - 70, base - 26), (cx - 44, base - 40), (cx - 28, top + 62)])
    hood = c.ellipse(cx - 2, top + 14, 15, 16) | c.poly([(cx - 17, top + 14), (cx - 4, top - 6), (cx + 13, top + 10)])
    body = coat | hood
    vol(c, body, R("#05060b", "#0b0d16", "#141826", "#1f2638", "#2e3850", "#46536e"), light_dir=(0.8, -0.6), base=0.05, gain=0.55, blur=5,
        rim=hx("#9eaabd"), rim_dir=(1, -0.4))
    # hair streaming out of the hood with the wind, to the left
    hair_strands(c, (cx - 12, top + 22), 46, 150, math.pi + 0.08, 0.06, 11, (hx("#07060c"), hx("#15121f"), hx("#3a3550")), width=4, spread=0.22)
    # the sliver of a cheek, and one red eye looking back at you
    cheek = c.poly([(cx - 12, top + 12), (cx - 8, top + 10), (cx - 7, top + 22), (cx - 11, top + 24)])
    c.paint(cheek, np.clip(0.35 + (c.xx - (cx - 12)) / 10, 0, 1), R("#4a4e60", "#8a8ea0", "#c8c4cc", "#f1e6e1"))
    c.solid(c.rect(cx - 10, top + 15, cx - 7, top + 16), hx("#ff2a2a"))
    c.px(cx - 9, top + 15, hx("#ffb0a0"))
    halo(c, cx - 9, top + 15, 18, hx("#ff3a2a"), 0.35)
    snow_streaks(c, 900, 21)
    snow_streaks(c, 140, 22, cols=(SNOW[7], WHITE[6]), ln=(8, 16))
    darken(c, vignette(c, 1.3))
    c.save(f"{OUT}/bg/cg_storm.png")


@bg("cg_bath")
def _():
    # Chapter Four: over the rim of the copper tub.
    c = Canvas(320, 180)
    wall = np.clip(0.12 + light(c, 70, 70, 140) * 0.55 + light(c, 262, 70, 120) * 0.45 + noise2(320, 180, 8, 3) * 0.08, 0, 1)
    c.paint(c.rect(0, 0, 320, 180), wall, LITWOOD)
    for x in range(8, 320, 22):
        c.solid(c.rect(x, 0, x + 1, 120), LITWOOD[1])
    window_glow(c, 18, 14, 46, 50, col=R("#2c364b", "#3e4a61", "#56637c", "#76839b"), frame=LITWOOD[0])
    for (x, y) in ((66, 84), (74, 80), (258, 82)):
        c.solid(c.rect(x, y, x + 3, y + 14), hx("#e8dcc8"))
        c.solid(c.rect(x + 1, y - 4, x + 2, y), WARM[10])
        c.px(x + 1, y - 5, WARM[9])
    # the tub: a great curve of copper across the lower frame
    tub = c.ellipse(170, 230, 210, 110) & (c.yy > 118)
    c.paint(tub, np.clip(0.2 + light(c, 70, 100, 200) * 0.45 + light(c, 260, 110, 150) * 0.4 + 0.15 * np.sin(c.xx / 9.0) ** 2, 0, 1), COPPER)
    rim = c.ellipse(170, 230, 210, 110) & ~c.ellipse(170, 232, 206, 106) & (c.yy > 116)
    c.solid(rim, COPPER[5])
    water = c.ellipse(170, 236, 204, 112) & (c.yy > 121) & (c.yy < 128)
    c.paint(water, 0.5, R("#3a1a0e", "#5c2a14", "#7a3c1c"))
    # her: head tipped back on the rim, shoulders above the water
    sh = c.poly([(120, 128), (128, 112), (150, 104), (196, 104), (218, 112), (226, 128)])
    head = c.ellipse(170, 86, 17, 20)
    neck = c.poly([(160, 100), (180, 100), (183, 110), (157, 110)])
    skin = sh | neck
    vol(c, skin, R("#3a2420", "#6a4440", "#9a7068", "#c8a49a", "#e8cfc6", "#f6ebe6"), light_dir=(-0.8, -0.4), base=0.2, gain=0.65, blur=5,
        rim=hx("#ffd8b0"), rim_dir=(-1, -0.2))
    # black wet hair: over the head and down over the rim, nearly to the floor
    hmask = c.ellipse(170, 84, 19, 21) | c.poly([(150, 90), (190, 90), (196, 118), (144, 118)])
    c.solid(hmask, hx("#07060c"))
    hair_strands(c, (196, 112), 40, 90, 1.25, 0.09, 31, (hx("#07060c"), hx("#15121f"), hx("#5a4060")), width=5, spread=0.18)
    hair_strands(c, (150, 104), 18, 40, 2.2, 0.1, 32, (hx("#07060c"), hx("#15121f"), hx("#5a4060")), width=4, spread=0.25)
    # a sliver of face turned toward us: a cheekbone and one half-closed red eye
    face = c.poly([(152, 80), (158, 72), (163, 74), (162, 96), (156, 98), (152, 92)])
    c.paint(face, np.clip(0.4 + (c.xx - 152) / 16, 0, 1), R("#6a4440", "#c8a49a", "#f6ebe6"))
    c.solid(c.rect(155, 82, 160, 83), hx("#120a0c"))
    c.solid(c.rect(156, 83, 159, 84), hx("#ff2a2a"))
    c.solid(c.rect(156, 92, 159, 93), hx("#9a3a44"))
    # an arm laid along the rim, toward the candle
    arm = c.poly([(214, 112), (250, 118), (292, 120), (300, 124), (290, 127), (248, 124), (212, 122)])
    vol(c, arm, R("#3a2420", "#6a4440", "#9a7068", "#c8a49a", "#e8cfc6", "#f6ebe6"), light_dir=(0.5, -1), base=0.25, gain=0.6, blur=2,
        rim=hx("#ffe0b8"), rim_dir=(0.2, -1))
    halo(c, 260, 90, 80, WARM[9], 0.35)
    halo(c, 72, 88, 90, WARM[9], 0.3)
    # steam
    st = noise2(320, 180, 26, 41) * np.clip(1 - c.yy / 170, 0, 1)
    th = bayer(180, 320)
    m = (st > 0.52) & (st - 0.52 > th * 0.4)
    a = c.a[..., :3].astype(int)
    a[m] = (a[m] * 0.6 + np.array([236, 214, 200]) * 0.4).astype(int)
    c.a[..., :3] = a.astype(np.uint8)
    darken(c, vignette(c, 1.2))
    c.save(f"{OUT}/bg/cg_bath.png")


@bg("chest")
def _():
    # Chapter Seven: her finger, his chest, the first line of ink.
    # The marks (scripts/marks.gd) are drawn over this, out from (176, 98).
    c = Canvas(320, 180)
    c.paint(c.rect(0, 0, 320, 180), np.clip(light(c, 280, 40, 300) * 0.55 + noise2(320, 180, 30, 5) * 0.1, 0, 1), R("#050304", "#120606", "#220a0a", "#3a1210", "#5a1c14"))
    torso = (c.poly([(84, 180), (78, 104), (88, 70), (112, 52), (150, 40), (202, 40), (240, 52), (264, 70), (274, 104), (268, 180)])
             | c.ellipse(96, 82, 26, 30) | c.ellipse(256, 82, 26, 30))
    neck = c.poly([(158, 0), (194, 0), (198, 26), (216, 44), (136, 44), (154, 26)])
    skin_r = R("#1a0c08", "#2e160e", "#4a2618", "#6e3e28", "#94583a", "#b8754e", "#d49470", "#e8b090")
    b = vol(c, torso | neck, skin_r, light_dir=(0.9, -0.3), base=0.05, gain=0.85, blur=9, rim=hx("#ffc890"), rim_dir=(1, -0.3),
            extra=(c.xx - 176) / 420 + light(c, 300, 60, 260) * 0.25 - np.clip((c.yy - 120) / 200, 0, 0.3))
    # the pectorals: two soft swells, shadowed beneath
    for px_ in (136, 216):
        under = c.ellipse(px_, 104, 40, 22) & ~c.ellipse(px_, 98, 40, 22) & torso
        darken(c, under * 0.55)
    # muscle and bone: collarbones, the line between the pectorals, ribs in shadow
    for pts in ([(112, 52), (170, 62)], [(240, 52), (182, 62)]):
        c.solid(c.line_mask(pts, 2) & (bayer(180, 320) > 0.3), hx("#6e3e28"))
    c.solid(c.line_mask([(176, 66), (176, 150)], 1) & (bayer(180, 320) > 0.45), hx("#6e3e28"))
    for pts in ([(96, 118), (160, 128)], [(256, 118), (192, 128)]):
        c.solid(c.line_mask(pts, 1), hx("#6e3e28"))
    darken(c, np.clip((180 - c.xx) / 260, 0, 1) * (torso | neck) * 0.6)
    # her hand, from the left: pale, long, a dark sleeve; one fingertip on his heart
    sleeve = c.poly([(0, 150), (0, 112), (62, 108), (98, 116), (100, 140), (60, 160)])
    vol(c, sleeve, R("#120408", "#240810", "#3a0c18", "#5a1424", "#7a1e30"), light_dir=(0.6, -1), base=0.15, gain=0.5, blur=4, rim=hx("#a8364a"))
    hand = c.poly([(96, 114), (124, 104), (150, 98), (172, 97), (174, 100), (150, 104), (144, 110), (124, 122), (100, 138)])
    fingers = c.poly([(140, 106), (160, 108), (162, 111), (140, 112)]) | c.poly([(136, 112), (152, 118), (152, 121), (134, 118)])
    pale = R("#4a4e60", "#8a8ea0", "#c8c0c4", "#e8dede", "#f6f0ee")
    vol(c, hand | fingers, pale, light_dir=(0.8, -0.8), base=0.25, gain=0.6, blur=2, rim=hx("#fff4f0"), rim_dir=(0.6, -1))
    c.solid(c.rect(172, 97, 176, 100), hx("#140a10"))  # a black nail, on the mark's first point
    halo(c, 176, 98, 30, hx("#ff3a2a"), 0.2)
    darken(c, vignette(c, 1.2))
    c.save(f"{OUT}/bg/chest.png")


def throne_pair(mode):
    """The two of them on the throne. mode: 'bind' (the white light takes them)
    or 'stay' (long after: still, close, his hand on the back of her neck)."""
    c = Canvas(320, 180)
    bright = mode == "bind"
    L = light(c, 160, 80, 260, 0.8)
    c.paint(c.rect(0, 0, 320, 180), np.clip((0.3 if bright else 0.12) + L * (0.75 if bright else 0.45), 0, 1), WHITE if bright else R("#0a0c12", "#161a26", "#2a3040", "#46506a", "#7884a0", "#aab4cc"))
    # walls of runed stone at the edges (the sealed room)
    for y in range(0, 180, 12):
        off = 0 if (y // 12) % 2 else 10
        for x in range(off, 320, 20):
            if abs(x - 160) > 70:
                c.solid(c.rect(x, y, x + 1, y + 12) | c.rect(x, y, x + 20, y + 1), WHITE[2] if bright else hx("#1f2433"))
    def profile(cx, cy, face, k=1.0):
        # a head in profile, facing +1 (right) or -1 (left): skull, brow, nose, lips, chin, jaw, neck
        pts = [(-9, -12), (-2, -15), (5, -13), (8, -8), (8, -4), (11, 1), (8, 2), (9, 5), (8, 7), (9, 9), (7, 12), (2, 13), (0, 16),
               (1, 24), (-7, 24), (-7, 14), (-10, 6), (-11, -4)]
        return c.poly([(cx + x * face * k, cy + y * k) for x, y in pts])

    ink = R("#050409", "#0c0a12", "#16121f", "#241e30")
    rimc = WHITE[6] if bright else hx("#b8c4dc")
    # the throne, in profile at the right: a tall back and the seat
    throne = c.poly([(212, 180), (212, 16), (224, 4), (236, 16), (236, 180)]) | c.rect(150, 128, 236, 138) | c.rect(150, 138, 158, 180)
    vol(c, throne, WHITE[1:6] if bright else R("#141826", "#232a3c", "#3a4460", "#5a6688"), light_dir=(-1, -0.4), base=0.25, gain=0.5)
    # him: seated, facing left, his back to the throne
    him = (profile(186, 52, -1, 1.15)
           | c.poly([(170, 78), (204, 74), (212, 92), (210, 128), (150, 128), (148, 140), (206, 142), (210, 126)])
           | c.poly([(150, 128), (110, 126), (106, 140), (150, 142)])
           | c.poly([(110, 128), (122, 128), (126, 180), (112, 180)]))
    vol(c, him, ink, light_dir=(-0.8, -0.6), base=0.05, gain=0.45, rim=rimc, rim_dir=(-1, -0.3))
    # her: on his lap, facing him, close enough to share a breath
    her = (profile(160, 60, 1, 1.05)
           | c.poly([(146, 82), (170, 80), (172, 100), (168, 124), (176, 128), (140, 130), (140, 100)])
           | c.poly([(150, 124), (176, 124), (184, 134), (138, 136)]))
    vol(c, her, ink, light_dir=(-0.8, -0.6), base=0.05, gain=0.45, rim=rimc, rim_dir=(-1, -0.3))
    # her hair, down her back to the floor (in the binding, flaring)
    hair_strands(c, (148, 56), 40, 120 if bright else 110, 1.75 if not bright else 2.6, 0.07, 77,
                 (hx("#050409"), hx("#100c18"), hx("#3a3550") if not bright else WHITE[4]), width=6, spread=0.12 if not bright else 0.5)
    # eyes: his on her; hers red, open in the binding, lowered after
    c.px(177, 50, hx("#ff3a1a"))
    c.px(168, 57 if bright else 58, hx("#ff2a2a") if bright else hx("#7a1212"))
    # his arm around her: shoulder, forearm, the hand on the back of her neck
    arm = c.poly([(176, 82), (184, 92), (160, 104), (146, 96), (142, 80), (150, 76), (154, 92)])
    vol(c, arm, ink, light_dir=(-0.8, -0.6), base=0.08, gain=0.45, rim=rimc, rim_dir=(-1, -0.3))
    hand = c.ellipse(149, 74, 6, 5)
    vol(c, hand, R("#2e160e", "#4a2618", "#6e3e28", "#94583a"), light_dir=(-1, -0.5), base=0.2, gain=0.5, blur=1.5)
    # his marks, burning red along the arm, over the hand, up his throat
    rng = random.Random(5 if bright else 6)
    pts = [(145, 72), (150, 78), (148, 90), (156, 100), (166, 98), (178, 88), (184, 70), (182, 62)]
    for _ in range(170):
        i = rng.randrange(len(pts) - 1)
        f = rng.random()
        x = int(pts[i][0] + (pts[i + 1][0] - pts[i][0]) * f + rng.randint(-2, 2))
        y = int(pts[i][1] + (pts[i + 1][1] - pts[i][1]) * f + rng.randint(-2, 2))
        if 0 <= x < 320 and 0 <= y < 180 and c.a[y, x, 3]:
            c.px(x, y, hx("#ff3a1a") if rng.random() < 0.6 else hx("#ffb070"))
    if bright:
        # the runes, a white binding spiralling round them
        for k in range(5):
            for i in range(260):
                a = i / 260 * math.pi * 2 + k * 1.3
                r = 60 + k * 8 + 6 * math.sin(i / 7.0)
                x, y = 168 + math.cos(a) * r, 100 + math.sin(a) * r * 0.42 - k * 10
                if i % 4 != 0:
                    c.px(int(x), int(y), WHITE[6] if i % 9 else hx("#b8d0ff"))
        halo(c, 160, 110, 120, WHITE[6], 0.5)
    else:
        halo(c, 165, 100, 46, hx("#ff6a3a"), 0.25)
        halo(c, 160, 70, 140, WHITE[4], 0.18)
    darken(c, vignette(c, 1.1 if bright else 1.5))
    return c


@bg("cg_bind")
def _():
    throne_pair("bind").save(f"{OUT}/bg/cg_bind.png")


@bg("cg_stay")
def _():
    throne_pair("stay").save(f"{OUT}/bg/cg_stay.png")


# ================================================================ SPRITES
OUTLINE = hx("#0a0810")
SPRITES = {}

PAL = {
    "pale": (hx("#f1e6e1"), hx("#c7b0ab")),
    "warm": (hx("#e6b292"), hx("#b07a5c")),
    "ruddy": (hx("#e0a080"), hx("#a8664c")),
    "old": (hx("#d2b4a0"), hx("#987a6a")),
    "iron": (hx("#3a3236"), hx("#221c20")),
}
HAIR = {
    "black": (hx("#120f1c"), hx("#2c2540")),
    "brown": (hx("#4e3220"), hx("#6e4a2e")),
    "graybrown": (hx("#5a5048"), hx("#7a7068")),
    "white": (hx("#b8b4b0"), hx("#e0dcd8")),
    "chestnut": (hx("#6a3a1e"), hx("#8e5430")),
    "bald": (None, None),
}


SPR_W, SPR_H = 28, 48


def outline(c, col=OUTLINE):
    op = c.opaque()
    edge = np.zeros_like(op)
    edge[1:, :] |= op[:-1, :]
    edge[:-1, :] |= op[1:, :]
    edge[:, 1:] |= op[:, :-1]
    edge[:, :-1] |= op[:, 1:]
    edge &= ~op
    c.solid(edge, col)


def leg(c, hip, foot, col, w=2):
    (x0, y0), (x1, y1) = hip, foot
    steps = max(abs(y1 - y0), 1)
    for i in range(steps + 1):
        x = round(x0 + (x1 - x0) * i / steps)
        y = round(y0 + (y1 - y0) * i / steps)
        for k in range(w):
            c.px(x + k, y, col)


def shades(col):
    """hl, base, shade, deep for one colour."""
    col = np.array(col, dtype=float)
    hl = np.clip(col * 1.22 + 14, 0, 255)
    sh = col * 0.68
    dp = col * 0.42
    return [tuple(int(v) for v in x) for x in (hl, col, sh, dp)]


def shade_part(c, mask, col, back=2, front=True, top=True, bottom=1, flip=False):
    """Fill a body part, lit from the front and above: a dark band on the
    back edge, a highlight on the front and top edges."""
    if not mask.any():
        return
    hl, base, sh, dp = shades(col)
    c.solid(mask, base)

    def shift(m, dx, dy):
        o = np.zeros_like(m)
        h, w = m.shape
        ys = slice(max(dy, 0), h + min(dy, 0)); yd = slice(max(-dy, 0), h + min(-dy, 0))
        xs = slice(max(dx, 0), w + min(dx, 0)); xd = slice(max(-dx, 0), w + min(-dx, 0))
        o[ys, xs] = m[yd, xd]
        return o

    bx = 1 if flip else -1  # the back is to the left when facing right
    if back:
        c.solid(mask & ~shift(mask, -bx * 1, 0), sh)
        if back > 1 and sum(base) < 330:  # light cloth stays clean; dark cloth gets a dithered fold
            inner = mask & ~shift(mask, -bx * back, 0) & shift(mask, -bx, 0)
            c.solid(inner & ((c.xx + c.yy) % 2 == 0), sh)
    if bottom:
        c.solid(mask & ~shift(mask, 0, -1), dp if bottom > 1 else sh)
    if front:
        c.solid(mask & ~shift(mask, bx, 0) & shift(mask, 0, 1), hl)
    if top:
        c.solid(mask & ~shift(mask, 0, 1) & shift(mask, -bx, 0), hl)


def dilate(m):
    o = m.copy()
    o[1:, :] |= m[:-1, :]; o[:-1, :] |= m[1:, :]
    o[:, 1:] |= m[:, :-1]; o[:, :-1] |= m[:, 1:]
    return o


def ring(c, m):
    """Dark line between a part and whatever is already drawn behind it."""
    c.solid(dilate(m) & ~m & c.opaque(), OUTLINE)


def limb(c, pts, w):
    return c.line_mask(pts, width=w) | c.ellipse(pts[-1][0], pts[-1][1], w / 2 - 0.2, w / 2 - 0.2)


def person(spec, frame):
    c = Canvas(SPR_W, SPR_H)
    pose = spec.get("pose", "walk")
    skin, skin_sh = PAL[spec.get("skin", "warm")]
    hair, hair_hl = HAIR[spec.get("hair", "brown")]
    top = hx(spec["top"][0])
    bot = hx(spec.get("legs", "#2a2630"))
    boots = hx(spec.get("boots", "#1a1416"))
    build = spec.get("build", "normal")
    style = spec.get("style", "coat")
    walk = pose == "walk"
    # body sizes
    sx0, sx1 = {"slim": (10, 18), "normal": (9, 19), "broad": (8, 20)}[build]
    oy = 0
    if walk and frame in (1, 3):
        oy = -1          # the passing frames rise a little
    if pose == "sit":
        oy = 6
    if pose == "kneel":
        oy = 9
    if pose == "hang":
        oy = -1
    hip = 29 + oy
    sh_y = 15 + oy       # shoulder line
    cx = 14

    # ---------------------------------------------------------- legs
    def boot(x, y, col, back_leg=False):
        b = c.rect(x - 1, y - 2, x + 3, y + 1) | c.rect(x - 1, y - 3, x + 2, y - 2)
        shade_part(c, b, col if not back_leg else tuple(int(v * 0.75) for v in col), back=1)

    if walk or pose == "hang":
        if pose == "hang":
            feet = ((12, 46), (15, 46))
            knees = ((12, 38), (15, 38))
        else:
            feet = {0: ((9, 46), (19, 46)), 1: ((13, 46), (15, 44)),
                    2: ((19, 46), (9, 46)), 3: ((15, 44), (13, 46))}[frame]
            knees = {0: ((11, 38 + oy), (17, 37 + oy)), 1: ((13, 38 + oy), (16, 37 + oy)),
                     2: ((17, 37 + oy), (11, 38 + oy)), 3: ((16, 37 + oy), (13, 38 + oy))}[frame]
        for i, (k, f) in enumerate(zip(knees, feet)):
            back_leg = i == 0
            col = tuple(int(v * 0.72) for v in bot) if back_leg else bot
            shade_part(c, limb(c, [(cx - 1 + i * 2, hip), k, (f[0], f[1] - 2)], 3), col, back=1)
            boot(f[0], f[1], boots, back_leg)
    elif pose == "sit":
        thigh = limb(c, [(cx - 1, hip), (cx + 7, hip)], 4)
        shin = limb(c, [(cx + 7, hip), (cx + 8, 45)], 3)
        shade_part(c, thigh | shin, bot, back=1)
        boot(cx + 8, 47, boots)
    elif pose == "kneel":
        thigh = limb(c, [(cx - 1, hip), (cx + 5, 41)], 4)
        shin = limb(c, [(cx + 5, 43), (cx - 6, 45)], 3)
        shade_part(c, shin, tuple(int(v * 0.72) for v in bot), back=1)
        shade_part(c, thigh, bot, back=1)
        b = c.rect(2, 43, 7, 47)
        shade_part(c, b, boots, back=1)

    # ---------------------------------------------------------- arms
    arm_col = skin_sh if spec.get("bare_arms") else top
    if pose == "hang":
        hands = ((9, 2), (21, 2))
        elbows = ((7, 10 + oy), (23, 10 + oy))
    else:
        hands = {0: ((11, 30), (19, 29)), 1: ((14, 31), (16, 31)), 2: ((18, 29), (12, 30)), 3: ((15, 31), (15, 31))}[frame if walk else 1]
        elbows = {0: ((13, 24), (17, 24)), 1: ((14, 24), (16, 24)), 2: ((16, 24), (14, 24)), 3: ((15, 24), (15, 24))}[frame if walk else 1]
        hands = tuple((x, y + oy) for x, y in hands)
        elbows = tuple((x, y + oy) for x, y in elbows)
        if pose == "kneel":
            hands = ((15, 31 + oy - 2), (18, 30 + oy - 2))
            elbows = ((13, 24 + oy), (16, 24 + oy))
        if pose == "sit":
            hands = ((17, hip - 1), (19, hip - 2))
            elbows = ((13, 24 + oy), (16, 24 + oy))
    prop = spec.get("prop")
    if prop in ("bowl", "tray"):
        hands = ((17, 25 + oy), (21, 25 + oy))
        elbows = ((12, 24 + oy), (16, 25 + oy))
    if prop == "sword":
        hands = (hands[0], (20, 29 + oy))
        elbows = (elbows[0], (17, 24 + oy))
    shoulder = (cx + 1, sh_y + 2)
    if pose == "hang":
        shoulder = (cx - 3, sh_y + 1)
    back_arm = limb(c, [shoulder, elbows[0], hands[0]], 3)
    shade_part(c, back_arm, tuple(int(v * 0.72) for v in arm_col), back=1, top=False)
    c.solid(c.rect(hands[0][0] - 1, hands[0][1] - 1, hands[0][0] + 1, hands[0][1] + 1), skin_sh)

    # ---------------------------------------------------------- skirts and coats
    hem = {"coat": 40, "dress": 46, "gown": 47, "robe": 43, "shirt": 30, "livery": 38,
           "nightshirt": 42, "apron": 41, "blanket": 46}[style]
    if pose in ("sit", "kneel"):
        hem = min(hem, hip + 6)
    if pose == "hang":
        hem += oy
    sway = {0: 1, 1: 0, 2: -1, 3: 0}[frame] if walk else 0
    flare = {"dress": 0.2, "gown": 0.32, "coat": 0.25, "robe": 0.28, "blanket": 0.4}.get(style, 0.2)
    pts_l, pts_r = [], []
    for y in range(sh_y + 2, hem + 1):
        k = max(0.0, (y - hip + 3) * flare)
        s = sway if y > hip + 2 else 0
        pts_l.append((sx0 - k + s - (1 if y > hem - 2 and style in ("gown", "blanket") else 0), y))
        pts_r.append((sx1 + k + s, y))
    body = c.poly(pts_l + pts_r[::-1])
    # waist pinch for the slim figures
    if build == "slim" and style in ("dress", "gown", "robe"):
        body &= ~(c.rect(0, hip - 6, sx0 + 1, hip - 2) | c.rect(sx1, hip - 6, SPR_W, hip - 2))
    if style == "shirt":
        body &= c.rect(0, 0, SPR_W, hip + 1)
    shade_part(c, body, top, back=2, bottom=2)
    # folds that move with the walk
    if style in ("coat", "dress", "gown", "robe", "blanket", "nightshirt") and hem > hip + 4:
        _, _, fsh, _ = shades(top)
        for i, fx in enumerate((cx - 1 + sway, cx + 4 + sway)):
            for y in range(hip + 4 + i * 3, hem - 1):
                x = fx + (y - hip) // 6 * (1 if i else -1)
                if body[y, x] and body[y, x + 1]:
                    c.px(x, y, fsh)
    if style == "dress" and spec.get("slit", True) and hem > hip + 6:
        for y in range(hip + 3, hem):
            x = int(sx1 + (y - hip + 3) * flare) - 1 + (sway if y > hip + 2 else 0)
            c.px(x, y, tuple(int(v * 0.8) for v in skin_sh))
    if style == "coat":
        _, _, csh, cdp = shades(top)
        for y in range(sh_y + 3, hem):
            c.px(cx + 3 + (sway if y > hip + 2 else 0), y, cdp)  # the coat's front edge
    if style == "livery":
        for y in range(sh_y + 4, hip, 3):
            c.px(cx + 4, y, GOLD[4])
    if style == "apron":
        a = c.rect(cx, sh_y + 5, sx1 + 1, hem)
        shade_part(c, a & body, hx("#c8c0b0"), back=1)
    if spec.get("bare_shoulders"):
        bs = c.poly([(sx0 + 1, sh_y + 1), (sx1, sh_y + 1), (sx1 - 1, sh_y + 4), (sx0 + 2, sh_y + 3)])
        shade_part(c, bs & body, skin, back=1)
        for x in range(sx0 + 1, sx1):
            if body[sh_y + 4, x]:
                c.px(x, sh_y + 4, shades(top)[0])  # neckline
    if spec.get("open_shirt"):
        v = c.poly([(cx + 1, sh_y), (cx + 6, sh_y), (cx + 3, sh_y + 10)])
        shade_part(c, v & body, skin, back=1, top=False)
    if spec.get("belt"):
        c.solid(c.rect(sx0, hip - 2, sx1 + 2, hip) & body, hx(spec["belt"]))
        c.px(cx + 4, hip - 2, GOLD[3])
    if spec.get("fur"):
        fur = c.ellipse(cx, sh_y + 1, (sx1 - sx0) / 2 + 2, 3)
        shade_part(c, fur, hx("#4a3c38"), back=1)
        for x in range(sx0 - 1, sx1 + 3, 2):
            c.px(x, sh_y - 1 + (x % 3 == 0), hx("#8a7a70"))

    # rifle slung across the back
    if spec.get("rifle"):
        r = c.line_mask([(sx0 - 1, hip + 3), (cx + 3, sh_y - 4)], 1)
        c.solid(r, hx("#3a2a1c"))
        c.px(cx + 3, sh_y - 5, hx("#6a6a74")); c.px(cx + 4, sh_y - 6, hx("#8a8a94"))

    # ---------------------------------------------------------- neck & head
    neck = c.rect(cx - 1, sh_y - 3, cx + 3, sh_y + 1)
    shade_part(c, neck, skin_sh, back=1, top=False, bottom=0)
    hy = 8 + oy
    head = c.ellipse(15, hy, 4.3, 5.0) | c.poly([(15, hy), (19.5, hy), (19, hy + 4), (17, hy + 5.5), (14, hy + 4)])
    if pose == "hang":
        ring(c, head)
    shade_part(c, head, skin, back=2, bottom=1)
    c.px(20, hy + 1, skin)                       # nose
    c.px(19, hy + 2, skin_sh)
    c.px(18, hy + 4, skin_sh)                    # mouth
    c.px(13, hy + 1, skin_sh); c.px(13, hy + 2, skin_sh)  # ear
    eye = hx(spec.get("eye", "#2a1a1a"))
    c.px(17, hy, eye); c.px(18, hy, eye)
    c.px(18, hy - 1, hair if hair is not None else skin_sh)  # brow
    c.px(17, hy - 1, hair if hair is not None else skin_sh)
    if spec.get("eye_glow"):
        c.px(18, hy, hx("#ff8a5a"))
    if spec.get("stubble"):
        for p in ((15, 4), (16, 5), (17, 5), (18, 4), (14, 3), (16, 4)):
            c.px(p[0], hy + p[1], skin_sh)
    if spec.get("blush"):
        c.px(17, hy + 2, hx("#e07070")); c.px(18, hy + 2, hx("#e88080"))

    # ---------------------------------------------------------- hair
    hs = spec.get("hair_style", "short")
    t = frame
    if hair is not None:
        hdk = tuple(int(v * 0.6) for v in hair)
        cap = c.ellipse(15, hy - 1, 4.8, 4.2) & ~c.rect(16, hy - 1, 24, 30) | c.rect(11, hy - 2, 14, hy + 3)
        cap |= c.rect(16, hy - 5, 20, hy - 2) & c.ellipse(15, hy - 1, 5, 4.5)
        if hs in ("short", "long", "up", "white_long", "stream"):
            c.solid(cap, hair)
            for x in range(12, 19, 2):
                c.px(x, hy - 5 + (x == 12), hair_hl)
            c.px(11, hy + 1, hdk); c.px(11, hy + 2, hdk)
            c.px(19, hy - 2, hair)                     # fringe
        if hs == "long":
            sw = {0: 0, 1: -1, 2: 0, 3: 1}[t] if walk else 0
            back = c.poly([(10, hy - 2), (14, hy - 2), (14, hy + 4), (13, sh_y + 3), (12 + sw, sh_y + 13),
                           (8 + sw, sh_y + 13), (8, sh_y + 4), (9, hy + 3)])
            shade_part(c, back, hair, back=1)
            for y in range(hy + 2, sh_y + 12, 2):
                c.px(10 + (y % 4 == 0), y, hair_hl)
            c.solid(c.rect(18, hy - 3, 20, hy + 1) & c.ellipse(17, hy, 3, 5), hair)  # the front lock
        if hs == "white_long":
            back = c.poly([(10, hy - 2), (13, hy - 2), (13, sh_y + 4), (9, sh_y + 4), (9, hy + 3)])
            shade_part(c, back, hair, back=1)
            beard = c.poly([(15, hy + 3), (19.5, hy + 2), (19, hy + 7), (17, hy + 10), (15, hy + 8)])
            shade_part(c, beard, hair, back=1)
        if hs == "up":
            bun = c.ellipse(11, hy - 4, 2.6, 2.4)
            shade_part(c, bun, hair, back=1)
            c.px(12, hy - 7, hx("#5a5a64")); c.px(13, hy - 8, hx("#7a7a84"))  # the iron needle pin
        if hs in ("stream", "hood"):
            # hair whipped loose by the wind, streaming back
            for row, y in enumerate(range(hy - 2, hy + 12)):
                ln = 5 + ((row * 3 + t * 2) % 6)
                wav = int(round(math.sin(row * 0.8 + t * 1.6)))
                for x in range(11 - ln, 12):
                    yy = y + (wav if x < 7 else 0)
                    c.px(x, yy, hair if (x + row) % 4 else hair_hl)
        if hs == "hood":
            hood_col = top
            hood = c.ellipse(14.5, hy - 0.5, 5.3, 5.8) & ~(c.rect(16, hy - 2, 24, hy + 6) & c.ellipse(19, hy + 1, 4, 4.2))
            hood |= c.poly([(9, hy + 1), (13, hy + 2), (14, sh_y + 2), (9, sh_y + 3)])
            shade_part(c, hood, hood_col, back=2)
            for x in range(11, 19):
                c.px(x, hy - 6 + (abs(x - 15) > 2), hx("#d8e0ec"))  # snow crust
    if spec.get("scarf"):
        s = c.rect(cx - 2, hy + 3, cx + 6, sh_y + 1) & ~c.rect(cx + 4, hy + 3, cx + 7, hy + 4)
        shade_part(c, s, hx(spec["scarf"]), back=1)
        c.px(17, hy, eye); c.px(18, hy, eye)
    if spec.get("cap"):
        cp = c.ellipse(15, hy - 2, 5, 3.5) & c.rect(0, 0, SPR_W, hy - 1)
        cp |= c.rect(17, hy - 3, 22, hy - 1)
        shade_part(c, cp, hx(spec["cap"]), back=1)

    # ---------------------------------------------------------- front arm, hands, props
    front_arm = limb(c, [(cx + 3, sh_y + 1) if pose == "hang" else shoulder, elbows[1], hands[1]], 3)
    if pose == "hang":
        ring(c, front_arm)
    shade_part(c, front_arm, arm_col, back=1, top=True)
    hx0, hy0 = hands[1]
    c.solid(c.rect(hx0 - 1, hy0 - 1, hx0 + 1, hy0 + 1), skin)
    c.px(hx0 - 1, hy0, skin_sh); c.px(hx0, hy0 + 1, skin_sh)  # knuckles in shadow
    fh = hands[1]
    if spec.get("flame"):
        for (hx_, hy_) in (hands[1], hands[0]):
            for k in range(7):
                c.px(hx_ + (k % 2) - (k // 3) % 2, hy_ - k, WARM[10 - (k % 5)])
            c.px(hx_, hy_ + 2, WARM[8])
    if prop == "sword":
        blade = c.line_mask([(fh[0] + 1, fh[1] + 1), (fh[0] + 6, fh[1] + 14)], 1)
        c.solid(blade, hx("#ff6a2a"))
        c.px(fh[0] + 6, fh[1] + 14, hx("#ffd08a"))
        c.px(fh[0] - 1, fh[1] + 1, GOLD[3]); c.px(fh[0] + 2, fh[1], GOLD[3])
    if prop == "axe":
        c.solid(c.line_mask([(fh[0], fh[1] + 2), (fh[0] + 5, fh[1] - 11)], 1), WOOD[5])
        shade_part(c, c.poly([(fh[0] + 4, fh[1] - 14), (fh[0] + 9, fh[1] - 12), (fh[0] + 8, fh[1] - 7), (fh[0] + 5, fh[1] - 9)]), hx("#8a8a94"), back=1)
    if prop == "bowl":
        bw = c.ellipse(fh[0] - 2, fh[1] - 1, 4, 1.8) & c.rect(0, fh[1] - 2, SPR_W, SPR_H)
        shade_part(c, bw, hx("#22222a"), back=1)
        c.solid(c.rect(fh[0] - 5, fh[1] - 2, fh[0] + 2, fh[1] - 1), hx("#3a2040"))
    if prop == "tray":
        c.solid(c.rect(fh[0] - 6, fh[1] - 1, fh[0] + 3, fh[1] + 1), hx("#c8ccd4"))
        c.px(fh[0] - 3, fh[1] - 3, hx("#e0e4ec")); c.px(fh[0] - 3, fh[1] - 2, hx("#a0a4ac"))
    if pose == "hang":
        c.solid(c.rect(9, 0, 22, 1), hx("#4a4650"))  # the bar the chain holds
        for x, y in hands:
            c.solid(c.rect(x - 2, y, x + 2, y + 2), hx("#3a3a42"))  # manacles
            c.px(x - 1, y, hx("#6a6a74"))

    # ---------------------------------------------------------- marks, blood, snow
    if spec.get("marks"):
        rng = random.Random(7 + frame)
        glow = [hx("#ff3a1a"), hx("#ff7a2a"), hx("#c01810")]
        pts = [(16, sh_y - 2), (16, sh_y), (17, sh_y + 1), (16, sh_y + 3), (17, sh_y + 5), (16, sh_y + 7),
               (15, sh_y + 8), (17, sh_y + 10), (16, sh_y + 12)]
        if spec["marks"] >= 2:
            pts += [(18, hy + 3), (14, hy + 3), (15, hy + 4), (12, sh_y + 6), (19, sh_y + 9), (18, sh_y + 13),
                    (13, sh_y + 2), (11, sh_y + 4)]
        for x, y in pts:
            if 0 <= y < SPR_H and c.a[y, x, 3]:
                c.px(x, y, rng.choice(glow))
    if spec.get("blood"):
        rng = random.Random(spec["blood"])
        op = np.argwhere(c.opaque())
        for _ in range(int(spec.get("blood_n", 14) * 1.6)):
            y, x = op[rng.randrange(len(op))]
            if y > hy - 2:
                c.px(x, y, rng.choice(BLOOD[1:]))
    if spec.get("snowy"):
        # snow settles only on the upward-facing edges of shoulders and hood
        op = c.opaque()
        up = op & ~np.roll(op, 1, axis=0)
        rng = random.Random(3 + frame)
        for y, x in np.argwhere(up):
            if y > 2 and (sh_y - 2 <= y <= sh_y + 2 or y < hy - 3) and rng.random() < 0.6:
                c.px(x, y, hx("#e0e8f2") if rng.random() < 0.7 else hx("#b8c4d4"))
    outline(c)
    return c


def iron_servant(frame):
    c = Canvas(24, 52)
    iron, iron_sh = PAL["iron"]
    crack = hx("#ff4a1a")
    liv, liv_sh = hx("#6a1418"), hx("#44080e")
    sw = {0: 0, 1: 1, 2: 0, 3: -1}[frame]
    # long legs, bending wrong
    leg(c, (10, 30), (7 - sw, 40), iron_sh)
    leg(c, (7 - sw, 40), (9 - sw, 50), iron_sh)
    leg(c, (13, 30), (16 + sw, 40), iron)
    leg(c, (16 + sw, 40), (14 + sw, 50), iron)
    for y in range(12, 36):
        k = max(0, (y - 26) // 3)
        c.solid(c.rect(8 - k, y, 17 + k, y + 1), liv)
        c.solid(c.rect(8 - k, y, 10 - k, y + 1), liv_sh)
    for y in range(15, 30, 4):
        c.px(15, y, GOLD[4])
    # long arms with too many joints
    leg(c, (15, 13), (19, 22), iron, 2)
    leg(c, (19, 22), (17, 32), iron, 2)
    leg(c, (17, 32), (19, 38), iron, 2)
    c.solid(c.rect(11, 8, 14, 12), iron_sh)
    c.solid(c.rect(9, 1, 16, 9), iron)
    c.solid(c.rect(9, 1, 11, 9), iron_sh)
    c.px(14, 4, hx("#ff6a2a")); c.px(15, 4, hx("#ffb04a"))
    for p in ((12, 2), (10, 6), (13, 7), (20, 24), (18, 33), (8, 45), (15, 44)):
        c.px(*p, crack)
    outline(c)
    return c


def carriage(frame):
    c = Canvas(124, 50)
    lac = R("#060608", "#101016", "#1c1c26", "#30303e")
    body = c.poly([(56, 6), (118, 6), (122, 12), (122, 36), (54, 36), (52, 12)])
    c.paint(body, np.clip(0.2 + (c.yy - 6) / 60 + ((c.xx + c.yy) % 7 == 0) * 0.5, 0, 1), lac)
    c.solid(c.rect(56, 6, 118, 7), hx("#5a5a6a"))
    window_glow(c, 76, 12, 92, 24, WARM, GOLD[2], cross=False)
    # painted flames on the door
    c.solid(c.rect(96, 10, 112, 34), hx("#0c0c12"))
    for k in range(16):
        h = int(10 + 6 * math.sin(k * 0.9 + frame))
        for j in range(h):
            if k % 2 == 0:
                c.px(96 + k, 33 - j, WARM[6 + (j % 4)] if j > 3 else GOLD[3])
    c.solid(c.rect(108, 20, 110, 22), GOLD[4])
    for wx in (66, 110):  # wheels rimmed in red-gold
        rim = c.ellipse(wx, 40, 8, 8) & ~c.ellipse(wx, 40, 6, 6)
        c.solid(rim, hx("#c8642a"))
        sp = c.line_mask([(wx - 6, 40 + (frame % 2)), (wx + 6, 40 - (frame % 2))]) | c.line_mask([(wx, 34), (wx, 46)])
        c.solid(sp & c.ellipse(wx, 40, 6, 6), hx("#5a2a14"))
    # driver: no face
    c.solid(c.rect(48, 4, 54, 18), hx("#14121a"))
    c.solid(c.rect(47, 0, 55, 4), hx("#0c0a10"))
    c.solid(c.rect(46, 4, 56, 5), hx("#0c0a10"))
    c.solid(c.rect(42, 16, 56, 20), lac[2])
    # two (of six) black horses, ember eyes
    for hx0, shade in ((22, 1), (2, 2)):
        horse = c.poly([(hx0, 22), (hx0 + 4, 16), (hx0 + 24, 18), (hx0 + 28, 24), (hx0 + 26, 30), (hx0 + 2, 30)])
        c.solid(horse, lac[shade])
        neck = c.poly([(hx0 + 22, 20), (hx0 + 28, 8), (hx0 + 34, 8), (hx0 + 34, 12), (hx0 + 28, 22)])
        c.solid(neck, lac[shade])
        c.px(hx0 + 31, 9, hx("#ff4a1a"))
        for i, lx in enumerate((hx0 + 3, hx0 + 8, hx0 + 20, hx0 + 25)):
            off = (1 if (i + frame) % 2 else -1)
            leg(c, (lx, 29), (lx + off, 37), lac[shade], 2)
            c.solid(c.rect(lx + off, 37, lx + off + 3, 38), hx("#2a2a30"))
        c.solid(c.rect(hx0 + 20, 22, 52, 23), hx("#3a2a1c"))  # traces
    outline(c)
    return c


def vola_tub(frame):
    c = Canvas(64, 34)
    skin, sh = PAL["pale"]
    hair, hl = HAIR["black"]
    # hair poured over the rim, nearly to the floor, stirring a little
    sway = [0, 1, 0, -1][frame]
    strands = c.poly([(4, 8), (13, 6), (14, 12), (12 + sway, 33), (3 + sway, 33), (2, 18)])
    shade_part(c, strands, hair, back=1)
    for x in (5, 8, 11):
        for y in range(12, 33):
            if strands[y, min(x + (y > 22) * sway, 63)] and (y + x) % 5:
                c.px(x + (y > 22) * sway, y, hl)
    # head tipped back against the rim
    head = c.ellipse(15, 9, 4.6, 5.2)
    shade_part(c, head, skin, back=1)
    cap = c.ellipse(14, 7, 4.8, 4.2) & c.rect(0, 0, 15, 20) | c.rect(9, 3, 17, 6) & c.ellipse(14, 7, 5, 4.6)
    c.solid(cap, hair)
    c.px(18, 8, hx("#ff3030")); c.px(19, 8, hx("#a01818"))  # the red eye, half closed
    c.px(18, 7, hair)
    c.px(20, 10, skin); c.px(19, 12, sh)
    # throat, collarbones and bare shoulders above the waterline
    throat = c.poly([(15, 13), (19, 12), (21, 17), (16, 18)])
    shade_part(c, throat, sh, back=1, top=False)
    body = (c.ellipse(24, 22, 11, 4.5) | c.ellipse(31, 20, 4, 3)) & c.rect(0, 0, 64, 23)
    shade_part(c, body, skin, back=1, top=False)
    c.solid(body & (c.yy >= 21), sh)  # under the water's skin
    c.px(22, 18, sh); c.px(23, 18, sh); c.px(26, 18, sh)  # collarbone
    # one arm laid along the rim, wrist hanging loose over the edge
    arm = limb(c, [(33, 18), (41, 15), (49, 15)], 3)
    shade_part(c, arm, sh, back=1, top=False)
    c.solid(c.rect(49, 15, 52, 17), sh)
    for fx in (50, 51, 52):
        c.px(fx, 17, sh); c.px(fx, 18 + (fx == 51), sh)  # fingers hanging over the rim
    # the water closing over her: a dark band with a bright meniscus
    c.solid(c.rect(13, 22, 40, 24) & c.opaque(), sh)
    for x in range(13, 40, 3):
        c.px(x + frame % 3, 21, hx("#f8f0ec"))
    outline(c)
    return c


def chain(frame):
    c = Canvas(5, 100)
    for y in range(0, 100, 3):
        if (y // 3) % 2:
            c.solid(c.rect(1, y, 4, y + 3) & ~c.rect(2, y + 1, 3, y + 2), hx("#4a4650"))
        else:
            c.solid(c.rect(2, y, 3, y + 3), hx("#6a6670"))
    return c


def spec(top, **kw):
    d = dict(top=top)
    d.update(kw)
    return d


VOLA = dict(skin="pale", hair="black", build="slim", eye="#ff2a2a", eye_glow=True)
TOBIN = dict(skin="warm", hair="brown", build="normal", eye="#3a2414")
OILCLOTH = ("#3c4236", "#2a2e26")
SPEC = {
    "vola_coat": spec(("#1c1a26", "#12101a"), style="coat", hair_style="hood", legs="#1a1620", boots="#120e12", snowy=True, **VOLA),
    "vola_dress": spec(("#1e1220", "#120a14"), style="dress", hair_style="long", bare_arms=True, bare_shoulders=True, legs="#d0bcb6", boots="#16101a", **VOLA),
    "vola_fire": spec(("#1e1220", "#120a14"), style="dress", hair_style="stream", bare_arms=True, bare_shoulders=True, flame=True, legs="#d0bcb6", boots="#16101a", **VOLA),
    "vola_bloody": spec(("#1e1220", "#120a14"), style="dress", hair_style="long", bare_arms=True, bare_shoulders=True, blood=3, blood_n=26, legs="#d0bcb6", boots="#16101a", **VOLA),
    "vola_gown": spec(("#7a1420", "#520a14"), style="gown", hair_style="long", bare_arms=True, bare_shoulders=True, **VOLA),
    "vola_gown_bloody": spec(("#7a1420", "#520a14"), style="gown", hair_style="long", bare_arms=True, bare_shoulders=True, blood=5, blood_n=30, flame=True, **VOLA),
    "vola_velvet": spec(("#14101a", "#0a080e"), style="gown", hair_style="up", fur=True, **VOLA),
    "vola_robe": spec(("#8a1a22", "#5a0e16"), style="robe", hair_style="up", bare_arms=True, legs="#d0bcb6", boots="#d0bcb6", **VOLA),
    "vola_robe_down": spec(("#8a1a22", "#5a0e16"), style="robe", hair_style="long", bare_arms=True, legs="#d0bcb6", boots="#d0bcb6", **VOLA),
    "vola_rags": spec(("#1a1414", "#0e0a0a"), style="dress", hair_style="stream", bare_arms=True, bare_shoulders=True, blood=9, blood_n=40, legs="#a8948e", boots="#a8948e", **VOLA),
    "vola_sit": spec(("#14101a", "#0a080e"), style="gown", hair_style="long", pose="sit", bare_shoulders=True, **VOLA),
    "tobin_soldier": spec(OILCLOTH, style="coat", hair_style="short", scarf="#6a2a26", rifle=True, legs="#2a2c30", belt="#3a2a1c", snowy=True, **TOBIN),
    "tobin_coat": spec(OILCLOTH, style="coat", hair_style="short", rifle=True, legs="#2a2c30", belt="#3a2a1c", **TOBIN),
    "tobin_shirt": spec(("#c8bfae", "#9a9282"), style="shirt", hair_style="short", legs="#2a2c30", **TOBIN),
    "tobin_blush": spec(("#c8bfae", "#9a9282"), style="shirt", hair_style="short", legs="#2a2c30", blush=True, **TOBIN),
    "tobin_marked": spec(("#c8bfae", "#9a9282"), style="shirt", hair_style="short", open_shirt=True, marks=1, legs="#2a2c30", **TOBIN),
    "tobin_sit": spec(("#c8bfae", "#9a9282"), style="shirt", hair_style="short", open_shirt=True, marks=1, pose="sit", legs="#2a2c30", **TOBIN),
    "tobin_hang": spec(("#c8bfae", "#9a9282"), style="shirt", hair_style="short", pose="hang", bare_arms=True, open_shirt=True, marks=2, legs="#2a2c30", skin="warm", hair="brown", build="broad", eye="#140808"),
    "tobin_lord": dict(top=("#16121a", "#0c0a10"), style="coat", hair_style="short", open_shirt=True, marks=2, belt="#7a1420", legs="#1a141a", build="broad", skin="warm", hair="brown", eye="#ff3a1a", eye_glow=True),
    "tobin_war": dict(top=("#16121a", "#0c0a10"), style="coat", hair_style="short", open_shirt=True, marks=2, belt="#7a1420", legs="#1a141a", build="broad", skin="warm", hair="brown", eye="#ff3a1a", eye_glow=True, prop="sword", blood=11, blood_n=20),
    "tobin_kneel": dict(top=("#16121a", "#0c0a10"), style="coat", hair_style="short", open_shirt=True, marks=2, legs="#1a141a", build="broad", skin="warm", hair="brown", eye="#ff3a1a", pose="kneel"),
    "holt": spec(OILCLOTH, style="coat", hair_style="short", rifle=True, legs="#2a2c30", belt="#3a2a1c", build="broad", skin="ruddy", hair="graybrown", stubble=True, eye="#2a2420", snowy=True),
    "holt_in": spec(OILCLOTH, style="coat", hair_style="short", legs="#2a2c30", belt="#3a2a1c", build="broad", skin="ruddy", hair="graybrown", stubble=True, eye="#2a2420"),
    "holt_bowl": spec(OILCLOTH, style="coat", hair_style="short", legs="#2a2c30", belt="#3a2a1c", build="broad", skin="ruddy", hair="graybrown", stubble=True, eye="#2a2420", prop="bowl"),
    "holt_kneel": spec(OILCLOTH, style="coat", hair_style="short", legs="#2a2c30", build="broad", skin="ruddy", hair="graybrown", stubble=True, eye="#2a2420", pose="kneel"),
    "holt_hurt": spec(("#2e3228", "#1e2018"), style="coat", hair_style="short", legs="#2a2c30", build="broad", skin="ruddy", hair="graybrown", stubble=True, eye="#2a2420", pose="kneel", blood=13, blood_n=22),
    "soldier": spec(OILCLOTH, style="coat", hair_style="short", rifle=True, legs="#2a2c30", belt="#3a2a1c", skin="ruddy", hair="chestnut", cap="#2e3228"),
    "soldier_kneel": spec(OILCLOTH, style="coat", hair_style="short", legs="#2a2c30", skin="ruddy", hair="chestnut", pose="kneel"),
    "innkeeper": spec(("#6a4a3a", "#4a3226"), style="apron", hair_style="short", build="broad", skin="ruddy", hair="graybrown", legs="#2a2420"),
    "bett": spec(("#5a6a8a", "#3e4a64"), style="gown", hair_style="long", build="slim", skin="warm", hair="chestnut", blush=True),
    "girl": spec(("#6a5a3a", "#4a3e26"), style="gown", hair_style="long", build="slim", skin="warm", hair="brown"),
    "drover": spec(("#5a4a36", "#3e3224"), style="coat", hair_style="short", skin="ruddy", hair="graybrown", stubble=True, cap="#3a2e22"),
    "bandit": spec(("#4a3a2a", "#2e2418"), style="coat", hair_style="short", skin="ruddy", hair="black", stubble=True, prop="axe", fur=True),
    "favorite": spec(("#6a1418", "#44080e"), style="livery", hair_style="short", build="broad", skin="old", hair="white", eye="#4a4a4a", prop="tray", stubble=True),
    "king": spec(("#3a2a5a", "#241a3a"), style="robe", hair_style="short", skin="pale", hair="graybrown", legs="#d8d0c4", boots="#c8b8a8"),
    "king_kneel": spec(("#3a2a5a", "#241a3a"), style="robe", hair_style="short", skin="pale", hair="graybrown", pose="kneel"),
    "aldric": spec(("#5a5a60", "#3a3a40"), style="blanket", hair_style="white_long", skin="old", hair="white", eye="#3a5a7a"),
    "aldric_kneel": spec(("#5a5a60", "#3a3a40"), style="blanket", hair_style="white_long", skin="old", hair="white", eye="#3a5a7a", pose="kneel"),
}


def build_sheet(name, fn, frames=4):
    imgs = [fn(f) for f in range(frames)]
    w, h = imgs[0].w, imgs[0].h
    sheet = Canvas(w * frames, h)
    for i, im in enumerate(imgs):
        sheet.a[:, i * w:(i + 1) * w] = im.a
    sheet.save(f"{OUT}/sprites/{name}.png")


def make_sprites(only=None):
    for name, sp in SPEC.items():
        if only and name not in only:
            continue
        build_sheet(name, lambda f, sp=sp: person(sp, f))
    build_sheet("iron_servant", iron_servant)
    build_sheet("carriage", carriage)
    build_sheet("vola_tub", vola_tub)
    build_sheet("chain", chain)


# ============================================================== PORTRAITS
def hue_ramp(base, n=6, shadow="#2a0f24", light="#fff4dc"):
    """Shadow → highlight ramp; shadows lean purple-red, highlights warm."""
    b = np.array(base, float)
    s = np.array(hx(shadow), float)
    l = np.array(hx(light), float)
    out = []
    for i in range(n):
        t = i / (n - 1)
        if t < 0.62:
            k = t / 0.62
            col = s * (1 - k) ** 1.2 * 0.85 + b * (1 - (1 - k) ** 1.2 * 0.85)
            col = s + (b - s) * (0.25 + 0.75 * k)
        else:
            k = (t - 0.62) / 0.38
            col = b + (l - b) * 0.45 * k
        out.append(tuple(int(max(0, min(255, v))) for v in col))
    return out


LIGHT = np.array([0.62, -0.5, 0.6])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def sphere_shade(c, cx, cy, rx, ry, flat=0.0):
    nx = np.clip((c.xx - cx) / rx, -1, 1)
    ny = np.clip((c.yy - cy) / ry, -1, 1)
    nz = np.sqrt(np.clip(1 - nx ** 2 * 0.8 - ny ** 2 * 0.8, 0.05, 1))
    d = (nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]) / np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
    return np.clip(d * (1 - flat) + flat * 0.6, 0, 1)


def cel(c, mask, t, ramp, steps=None, seam=0.06):
    """Quantise a 0..1 light value into the ramp with a thin dithered seam
    between bands (no checkerboards over whole areas)."""
    n = len(ramp)
    v = np.clip(t, 0, 0.999) * n
    lo = np.floor(v)
    frac = v - lo
    b = bayer(c.h, c.w)
    up = (frac > 0.84) & (b > 0.5)
    idx = np.clip(lo + up, 0, n - 1).astype(int)
    for i in range(n):
        m = mask & (idx == i)
        c.solid(m, ramp[i])


def portrait(p):
    c = Canvas(48, 48)
    skin_base = PAL[p.get("skin", "warm")][0]
    SK = hue_ramp(skin_base, 6)
    hair, hair_hl = HAIR[p.get("hair", "brown")]
    HR = None
    if hair:
        HR = [tuple(int(v * k) for v in hair) for k in (0.45, 0.7, 1.0)] + [hair_hl, tuple(min(255, int(v * 1.35 + 18)) for v in hair_hl)]
    cl = hx(p["cloth"][0])
    CL = hue_ramp(cl, 5, shadow="#06040a", light="#d8d0c8")
    lash = hx("#120a10")
    hs = p.get("hair_style", "short")
    cx, cy = 25, 21
    head_sh = sphere_shade(c, cx + 1, cy - 1, 11, 13)

    # -------------------------------------------------- hair behind the head
    if hair and hs in ("long", "long_wet"):
        back = c.poly([(13, 10), (20, 3), (31, 3), (38, 9), (40, 22), (41, 36), (44, 48), (5, 48), (8, 36), (10, 22)])
        t = sphere_shade(c, 24, 18, 18, 26) * 0.8
        cel(c, back, t, HR[:4])
        for sx in (9, 12, 39, 41):  # strand lines down the length
            for y in range(24, 48):
                x = sx + int(1.5 * math.sin(y * 0.35 + sx))
                if back[y, x]:
                    c.px(x, y, HR[0])
    if hs == "hood":
        hood = c.poly([(5, 48), (7, 22), (12, 8), (24, 1), (36, 6), (43, 18), (45, 48)])
        cel(c, hood, sphere_shade(c, 26, 18, 22, 28) * 0.7, CL)
        inner = c.poly([(13, 46), (13, 18), (18, 9), (26, 6), (34, 10), (39, 20), (39, 46)])
        c.solid(inner, hx("#06050a"))
        for x in range(10, 42):
            y = 3 + int(abs(x - 25) ** 1.25 / 4)
            if hood[min(y, 47), x]:
                c.px(x, y, hx("#e8eef6"));
                if x % 3:
                    c.px(x, y + 1, hx("#b8c4d4"))

    # -------------------------------------------------- shoulders and clothes
    shoulders = c.poly([(1, 48), (4, 41), (14, 36), (34, 36), (44, 41), (47, 48)])
    if p.get("bare"):
        cel(c, shoulders, np.clip(0.25 + (c.xx - 4) / 50 + (48 - c.yy) / 60, 0, 1), SK[1:5])
        # collarbones and the hollow of the throat
        for (x0, y0, x1, y1) in ((14, 40, 21, 41), (29, 41, 36, 40)):
            c.solid(c.line_mask([(x0, y0), (x1, y1)]), SK[1])
        c.px(25, 40, SK[0]); c.px(24, 39, SK[1])
        dress = c.poly([(2, 48), (6, 45), (20, 46), (25, 48)]) | c.poly([(25, 48), (31, 46), (42, 45), (46, 48)])
        cel(c, dress, np.clip((c.xx - 2) / 46, 0, 1), CL[:4])
        c.solid(c.line_mask([(33, 37), (35, 46)]), CL[1])  # a strap
        c.solid(c.line_mask([(34, 37), (36, 46)]), CL[3])
    else:
        cel(c, shoulders, np.clip(0.2 + (c.xx - 4) / 46, 0, 1), CL[:4])
        for fx in (11, 37):  # folds at the shoulder seam
            c.solid(c.line_mask([(fx, 42), (fx + (2 if fx > 25 else -2), 48)]), CL[0])
        if p.get("collar"):
            col = c.poly([(18, 36), (25, 43), (32, 36), (29, 36), (25, 40), (21, 36)])
            cel(c, col, np.clip((c.xx - 18) / 14, 0, 1), hue_ramp(hx(p["collar"]), 4))
        else:
            c.solid(c.poly([(19, 36), (25, 41), (31, 36)]), CL[0])
    if p.get("open_shirt"):
        v = c.poly([(19, 36), (25, 48), (31, 36)])
        cel(c, v, np.clip(0.3 + (c.xx - 19) / 16, 0, 1), SK[1:5])
        c.solid(c.line_mask([(25, 41), (25, 47)]), SK[1])
    if p.get("fur"):
        fur = c.poly([(1, 48), (3, 40), (13, 35), (37, 35), (45, 40), (47, 48)]) & (c.yy > 35) & (c.yy < 44)
        rng = random.Random(4)
        FR = R("#1e1816", "#3a302c", "#5a4c46", "#8a7a70")
        for y, x in np.argwhere(fur):
            c.px(x, y, FR[min(3, int((x / 48) * 3 + rng.random() * 1.6))])

    # -------------------------------------------------- neck
    neck = c.poly([(19, 26), (31, 26), (31, 38), (25, 40), (19, 38)])
    cel(c, neck, np.clip(0.35 + (c.xx - 19) / 30, 0, 1), SK[1:4])

    # -------------------------------------------------- face
    jaw = p.get("jaw", "soft")
    pts = {
        "soft": [(15, 15), (19, 8), (26, 6), (33, 9), (36, 16), (36, 24), (35, 29), (31, 34), (26, 36), (21, 34), (17, 29), (15, 23)],
        "square": [(14, 15), (18, 8), (26, 6), (34, 9), (37, 16), (37, 26), (35, 31), (30, 35), (23, 36), (19, 33), (16, 29), (14, 23)],
        "narrow": [(16, 15), (19, 8), (26, 6), (33, 9), (36, 16), (35, 24), (33, 30), (29, 34), (25, 35), (21, 33), (17, 28), (16, 22)],
    }[jaw]
    face = c.poly(pts)
    t = head_sh.copy()
    t -= np.clip((c.yy - 31) / 12, 0, 0.15) * (c.xx < 23)  # the underside of the jaw turns away
    cel(c, face, np.clip(t, 0, 1), SK[1:])
    # cheekbone plane and the shadow beside the nose
    cheek = c.ellipse(30, 25, 3, 2) & face
    c.solid(cheek & (bayer(48, 48) > 0.55), SK[4])
    # ear
    ear = c.ellipse(16, 22, 2, 3.5)
    cel(c, ear, np.full((48, 48), 0.35), SK[1:4])
    c.px(16, 22, SK[1]); c.px(16, 23, SK[1])

    # -------------------------------------------------- eyes
    ey = 20
    eyes = p.get("eyes", "open")
    iris = hx(p.get("iris", "#3a2414"))
    iris_dk = tuple(int(v * 0.45) for v in iris)
    white = hx("#efe6e0")
    for k, (ex, w) in enumerate(((20, 5), (29, 4))):
        far = k == 1
        # socket shade above the eye
        c.solid(c.rect(ex + 1, ey - 2, ex + w - 1, ey - 1) & face & (bayer(48, 48) > 0.6), SK[2])
        if eyes == "closed":
            c.solid(c.rect(ex, ey + 1, ex + w, ey + 2), lash)
            c.px(ex, ey, lash)
            continue
        if eyes in ("lowered", "half"):
            c.solid(c.rect(ex, ey, ex + w, ey + 1), lash)  # heavy lid
            c.solid(c.rect(ex + 1, ey + 1, ex + w - 1, ey + 2), white)
            ix = ex + w - 3 + (0 if eyes == "half" else -1)
            c.solid(c.rect(ix, ey + 1, ix + 2, ey + 2), iris)
            if eyes == "lowered":
                c.solid(c.rect(ex, ey + 2, ex + w, ey + 3), SK[2])
            c.px(ex - 1 if not far else ex + w, ey, lash)
        else:
            top = ey - (1 if eyes == "wide" else 0)
            c.solid(c.rect(ex, top - 1, ex + w, top), lash)
            c.px(ex - 1 if not far else ex + w, top - 1, lash)  # the outer flick
            c.solid(c.rect(ex, top, ex + w, ey + 2), white)
            ix = ex + w - 3 + (1 if far else 0)
            c.solid(c.rect(ix, ey, ix + 2, ey + 2), iris)
            c.px(ix + 1, ey + 1, iris_dk)
            c.px(ix, ey, hx("#ffffff") if not p.get("glow") else hx("#ffd0b0"))
            c.solid(c.rect(ex, ey + 2, ex + w, ey + 3) & face, SK[2])  # lower lid
        if p.get("glow"):
            c.px(ex + w - 1, ey + 1, hx("#ff6a4a"))
    # -------------------------------------------------- brows
    if hair:
        bc = hair if hair != HAIR["white"][0] else hx("#9a9692")
        bc_dk = tuple(int(v * 0.6) for v in bc)
        brow = p.get("brow", "flat")
        # (near brow, far brow) as point lists from the outer end to the inner end
        shapes = {
            "flat": ([(19, 16), (24, 16)], [(29, 16), (33, 16)]),
            "arched": ([(19, 17), (21, 15), (24, 16)], [(29, 16), (31, 15), (33, 16)]),
            "hard": ([(19, 16), (22, 16), (24, 17)], [(29, 17), (31, 16), (33, 16)]),
            "worried": ([(19, 17), (22, 16), (24, 15)], [(29, 15), (31, 16), (33, 17)]),
            "raised": ([(19, 15), (21, 14), (24, 15)], [(29, 15), (31, 14), (33, 15)]),
        }[brow]
        # brows sit between hair and skin in tone, so they read without shouting
        mix = tuple(int(a * 0.7 + b_ * 0.3) for a, b_ in zip(bc, SK[1]))
        for pts_ in shapes:
            c.solid(c.line_mask(pts_), mix)
            c.px(pts_[-1][0] - 1, pts_[-1][1], bc_dk if brow in ("hard", "worried") else mix)

    # -------------------------------------------------- nose
    c.solid(c.line_mask([(33, 20), (34, 25)]), SK[2])
    c.solid(c.rect(34, 25, 36, 27), SK[3])
    c.px(36, 26, SK[3]); c.px(35, 25, SK[5])  # the tip catching light
    c.px(33, 27, SK[0]); c.px(34, 27, SK[1])  # nostril
    c.solid(c.rect(30, 28, 34, 29) & face, SK[2])  # shadow under the nose

    # -------------------------------------------------- mouth
    lip = hx(p.get("lip", "#a8584e"))
    LP = hue_ramp(lip, 4)
    m = p.get("mouth", "flat")
    my = 30          # two pixels under the nose, well clear of the chin
    mx0, mx1 = 26, 31  # turned three-quarters: the mouth sits toward the nose side
    dark = hx("#2a080c")
    teeth = hx("#ece2d8")
    def lips(y_top, y_bot):
        # a soft upper lip (shadowed) over a fuller, lit lower lip
        c.solid(c.rect(mx0, y_bot, mx1 - 1, y_bot + 1), LP[2])
        c.px(mx0 + 2, y_bot, LP[3])
    if m == "flat":
        c.solid(c.rect(mx0, my, mx1, my + 1), LP[1])
        c.px(mx0 - 1, my, SK[2]); c.px(mx1, my, SK[2])          # corners fade into the skin
        lips(my, my + 1)
    elif m == "smirk":
        c.solid(c.rect(mx0, my, mx1 - 1, my + 1), LP[1])
        c.px(mx1 - 1, my - 1, LP[1]); c.px(mx1, my - 1, SK[2])   # one corner lifts
        lips(my, my + 1)
    elif m == "smile":
        c.solid(c.rect(mx0 + 1, my, mx1 - 1, my + 1), LP[1])
        c.px(mx0, my - 1, LP[1]); c.px(mx1 - 1, my - 1, LP[1])
        c.px(mx0 - 1, my - 1, SK[2]); c.px(mx1, my - 2, SK[2])
        lips(my, my + 1)
    elif m == "laugh":
        c.solid(c.rect(mx0, my - 1, mx1, my + 2), dark)
        c.solid(c.rect(mx0, my - 1, mx1, my), teeth)
        c.px(mx0 - 1, my - 2, LP[1]); c.px(mx1, my - 2, LP[1])
        c.solid(c.rect(mx0, my + 2, mx1, my + 3), LP[2])
    elif m == "frown":
        c.solid(c.rect(mx0 + 1, my, mx1 - 1, my + 1), LP[1])
        c.px(mx0, my + 1, LP[1]); c.px(mx1 - 1, my + 1, LP[1])
        c.px(mx0 + 2, my + 2, SK[2])
    elif m == "open":
        c.solid(c.rect(mx0 + 1, my - 1, mx1 - 1, my + 2), dark)
        c.solid(c.rect(mx0 + 1, my - 1, mx1 - 1, my), LP[1])
        c.px(mx0 + 2, my, teeth)
        c.solid(c.rect(mx0 + 1, my + 2, mx1 - 1, my + 3), LP[2])
    elif m == "parted":
        c.solid(c.rect(mx0, my - 1, mx1, my), LP[1])
        c.solid(c.rect(mx0 + 1, my, mx1 - 1, my + 1), dark)
        c.solid(c.rect(mx0, my + 1, mx1, my + 2), LP[2]); c.px(mx0 + 2, my + 1, LP[3])
    elif m == "grit":
        c.solid(c.rect(mx0, my - 1, mx1, my + 2), LP[0])
        c.solid(c.rect(mx0, my, mx1, my + 1), teeth)
        for x in (mx0 + 1, mx0 + 3):
            c.px(x, my, hx("#a89a90"))
    if p.get("red_lips"):
        for y in range(my - 1, my + 3):
            for x in range(24, 33):
                if tuple(c.a[y, x, :3]) in (LP[1], LP[2]):
                    c.px(x, y, hx("#b8202a"))
    # chin highlight
    c.px(28, 34, SK[4]); c.px(29, 34, SK[4])

    # -------------------------------------------------- front hair
    if hair:
        if hs in ("long", "long_wet", "hood", "up"):
            # a centre part, the hair falling in two curtains
            crown = c.poly([(14, 16), (15, 9), (20, 4), (26, 3), (32, 5), (37, 10), (38, 16), (35, 12), (30, 9), (26, 8), (22, 10), (18, 14), (17, 22), (15, 26)])
            t = sphere_shade(c, 27, 6, 14, 10)
            cel(c, crown, t, HR)
            # a sheen arc across the crown
            for x in range(18, 34):
                y = 6 + int(((x - 26) / 8) ** 2 * 2.5)
                if crown[y, x] and x % 3:
                    c.px(x, y, HR[4] if 22 < x < 31 else HR[3])
            c.solid(c.line_mask([(26, 4), (24, 9)]), HR[0])  # the part
            if hs != "up":
                lock = c.poly([(34, 10), (38, 15), (39, 26), (38, 36), (36, 42), (35, 30), (36, 20)])
                cel(c, lock, np.clip(0.3 + (c.xx - 34) / 8, 0, 1), HR[:4])
                lock2 = c.poly([(16, 14), (15, 24), (14, 34), (12, 40), (12, 28), (13, 18)])
                cel(c, lock2, np.full((48, 48), 0.25), HR[:3])
            if hs == "up":
                bun = c.ellipse(18, 6, 7, 5)
                cel(c, bun, sphere_shade(c, 20, 4, 7, 5), HR)
                c.solid(c.line_mask([(10, 1), (27, 9)]), hx("#6a6a74"))  # the iron needle
                c.px(27, 9, hx("#9a9aa4"))
        elif hs == "short":
            cap = c.poly([(13, 20), (13, 11), (18, 5), (25, 3), (32, 4), (37, 9), (38, 14), (35, 12), (33, 15), (31, 11), (28, 14), (26, 11), (23, 14), (20, 12), (18, 16), (17, 23), (15, 25)])
            cel(c, cap, sphere_shade(c, 28, 6, 13, 10), HR)
            for x0 in (20, 25, 30, 34):  # tousled locks
                c.solid(c.line_mask([(x0, 5), (x0 + 2, 10)]) & cap, HR[1])
                c.px(x0 + 1, 6, HR[4])
            c.solid(c.rect(15, 18, 17, 26) & face, HR[1])  # sideburn
        elif hs == "receding":
            cap = c.poly([(13, 22), (14, 12), (19, 7), (23, 7), (19, 12), (17, 24)])
            cel(c, cap, np.full((48, 48), 0.5), HR)
            c.solid(c.line_mask([(23, 9), (30, 8)]) & face, SK[4])  # shine on the scalp
        elif hs == "white_long":
            cap = c.poly([(12, 34), (12, 12), (18, 5), (26, 4), (33, 6), (37, 11), (30, 9), (23, 10), (18, 15), (16, 36)])
            cel(c, cap, sphere_shade(c, 26, 8, 14, 18), HR)
            beard = c.poly([(19, 29), (24, 34), (31, 33), (35, 27), (35, 36), (31, 43), (25, 46), (20, 41)])
            cel(c, beard, np.clip(0.3 + (c.xx - 19) / 22, 0, 1), HR)
            for x in range(21, 34, 2):
                c.solid(c.line_mask([(x, 35), (x - 1, 43)]) & beard, HR[1])
            c.solid(c.line_mask([(25, 31), (31, 31)]), HR[2])  # moustache

    # -------------------------------------------------- details
    if p.get("stubble"):
        b = bayer(48, 48)
        zone = face & (c.yy > 27) & ~(c.rect(24, 30, 33, 33))
        c.solid(zone & (b > 0.55), SK[2])
    if p.get("wrinkles"):
        for seg in (((19, 24), (22, 25)), ((31, 24), (33, 25)), ((22, 12), (28, 12)), ((23, 14), (27, 14)), ((33, 28), (34, 31))):
            c.solid(c.line_mask(list(seg)) & face, SK[2])
    if p.get("blush"):
        c.solid((c.ellipse(31, 25, 2.5, 1.2) | c.ellipse(21, 25, 2, 1.1)) & face, hx("#e8857a"))
    if p.get("marks"):
        rng = random.Random(p.get("mark_seed", 3))
        glow = [hx("#ff3a1a"), hx("#ff7a2a"), hx("#c41a10")]
        paths = [[(22, 47), (21, 44), (23, 41), (21, 38)], [(28, 47), (29, 44), (27, 41), (28, 38)]]
        if p["marks"] >= 2:
            paths += [[(21, 38), (22, 34), (19, 30)], [(28, 38), (30, 35)],
                      [(18, 30), (17, 26), (18, 22), (17, 18)], [(34, 33), (36, 29), (35, 26)], [(10, 48), (12, 42), (16, 40)]]
        for path in paths:
            for (a, b) in zip(path, path[1:]):
                m_ = c.line_mask([a, b]) & c.opaque()
                c.solid(m_, rng.choice(glow))
            x, y = path[-1]
            c.px(x, y, hx("#ffd08a"))  # each line ends in a bright ember
    if p.get("blood"):
        rng = random.Random(p["blood"])
        op = np.argwhere(face | c.rect(0, 37, 48, 48))
        for _ in range(p.get("blood_n", 18)):
            y, x = op[rng.randrange(len(op))]
            c.px(x, y, rng.choice(BLOOD[1:]))
            if rng.random() < 0.5 and y < 47:
                c.px(x, y + 1, BLOOD[1])  # a drip
    if p.get("burn"):
        burn = c.ellipse(19, 23, 4.5, 7) & face
        cel(c, burn, np.clip(bayer(48, 48) * 0.8 + 0.1, 0, 1), R("#5a2018", "#8a3a2c", "#b85a46", "#d88068"))
        c.solid(c.rect(20, ey - 1, 25, ey + 2), hx("#3a1410"))  # the eye swollen shut
        c.solid(c.rect(20, ey, 25, ey + 1), hx("#1a0806"))
    if p.get("tears"):
        for x, y0 in ((24, 23), (33, 22)):
            c.solid(c.rect(x, y0, x + 1, y0 + 6), hx("#9cc0e4"))
            c.px(x, y0 + 1, hx("#e8f4ff"))
    outline(c)
    return c


VP = dict(skin="pale", hair="black", iris="#ff1e1e", glow=True, jaw="narrow", lip="#9a3a44", hair_style="long", cloth=("#1e1220", "#120a14"), bare=True)
TP = dict(skin="warm", hair="brown", iris="#4a2a14", jaw="soft", hair_style="short", cloth=("#c8bfae", "#9a9282"))
TL = dict(TP, iris="#ff3a1a", glow=True, jaw="square", marks=2, cloth=("#16121a", "#0c0a10"), open_shirt=True)
HP = dict(skin="ruddy", hair="graybrown", iris="#3a3028", jaw="square", hair_style="short", stubble=True, cloth=("#3c4236", "#2a2e26"), wrinkles=True)
PORTRAITS = {
    "vola": dict(VP, mouth="smirk", brow="arched"),
    "vola_hood": dict(VP, mouth="flat", hair_style="hood", bare=False, cloth=("#1c1a26", "#12101a")),
    "vola_smile": dict(VP, mouth="smile", eyes="half", brow="arched"),
    "vola_laugh": dict(VP, mouth="laugh", eyes="half", brow="arched"),
    "vola_cold": dict(VP, mouth="flat", brow="hard"),
    "vola_pout": dict(VP, mouth="frown", brow="worried", eyes="half"),
    "vola_wild": dict(VP, mouth="open", brow="hard", blood=21, blood_n=28, red_lips=True),
    "vola_soft": dict(VP, mouth="flat", eyes="lowered", brow="worried"),
    "vola_furious": dict(VP, mouth="open", brow="hard", blood=23, blood_n=10),
    "vola_bloody": dict(VP, mouth="smirk", eyes="half", brow="arched", blood=25, blood_n=24),
    "vola_hungry": dict(VP, mouth="parted", eyes="half", brow="arched", red_lips=True),
    "vola_cruel": dict(VP, mouth="smirk", eyes="half", brow="hard"),
    "vola_velvet": dict(VP, mouth="smirk", hair_style="up", fur=True, bare=False, cloth=("#14101a", "#0a080e")),
    "tobin": dict(TP, mouth="flat", brow="worried"),
    "tobin_blush": dict(TP, mouth="open", brow="worried", blush=True),
    "tobin_scared": dict(TP, mouth="open", brow="worried", eyes="open"),
    "tobin_smile": dict(TP, mouth="smile", brow="flat"),
    "tobin_cry": dict(TP, mouth="frown", brow="worried", tears=True, marks=1, open_shirt=True),
    "tobin_longing": dict(TP, mouth="parted", eyes="lowered", brow="worried", blush=True),
    "tobin_fear": dict(TP, mouth="open", eyes="wide", brow="raised"),
    "tobin_marked": dict(TP, mouth="flat", brow="flat", marks=1, open_shirt=True, jaw="square"),
    "tobin_lord": dict(TL, mouth="smirk", brow="hard"),
    "tobin_lord_cold": dict(TL, mouth="flat", brow="hard"),
    "tobin_war": dict(TL, mouth="flat", brow="hard", blood=31, blood_n=26),
    "tobin_break": dict(TL, mouth="open", brow="worried", blood=31, blood_n=26, tears=True),
    "holt": dict(HP, mouth="flat", brow="flat"),
    "holt_worried": dict(HP, mouth="frown", brow="worried"),
    "holt_grim": dict(HP, mouth="grit", brow="hard"),
    "holt_soft": dict(HP, mouth="smile", eyes="lowered", brow="worried"),
    "holt_hurt": dict(HP, mouth="flat", brow="worried", burn=True, blood=41, blood_n=20),
    "aldric": dict(skin="old", hair="white", iris="#3a6a8a", jaw="square", hair_style="white_long", wrinkles=True, cloth=("#5a5a60", "#3a3a40"), mouth="flat", brow="flat"),
    "king": dict(skin="pale", hair="graybrown", iris="#4a5a6a", jaw="soft", hair_style="receding", cloth=("#3a2a5a", "#241a3a"), collar="#d8d0c4", mouth="frown", brow="worried"),
    "innkeeper": dict(skin="ruddy", hair="graybrown", iris="#3a2a20", jaw="square", hair_style="receding", cloth=("#6a4a3a", "#4a3226"), collar="#c8c0b0", mouth="open", brow="worried", stubble=True),
    "bett": dict(skin="warm", hair="chestnut", iris="#4a3a20", jaw="soft", hair_style="long", cloth=("#5a6a8a", "#3e4a64"), mouth="smile", blush=True, brow="flat"),
    "pell": dict(skin="ruddy", hair="chestnut", iris="#3a3a2a", jaw="narrow", hair_style="short", cloth=("#3c4236", "#2a2e26"), mouth="smirk", brow="flat"),
    "favorite": dict(skin="old", hair="white", iris="#6a6a6a", jaw="square", hair_style="short", cloth=("#6a1418", "#44080e"), mouth="flat", brow="flat", wrinkles=True, marks=1, mark_seed=9),
    "steward": None,
}


def steward_portrait():
    c = Canvas(48, 48)
    iron = R("#0e0a0c", "#1e181c", "#2e2628", "#3e3436")
    c.paint(c.poly([(2, 48), (8, 38), (40, 38), (46, 48)]), 0.4, R("#2a0608", "#44080e", "#6a1418"))
    c.paint(c.poly([(17, 38), (15, 10), (22, 2), (30, 2), (35, 10), (33, 38)]), np.clip((c.xx - 14) / 24, 0, 1), iron)
    for p in ((20, 8), (21, 9), (22, 10), (29, 26), (30, 27), (24, 32), (25, 33), (18, 20)):
        c.px(*p, hx("#ff4a1a"))
    for ex in (21, 29):
        c.solid(c.rect(ex, 16, ex + 3, 18), hx("#ff6a2a"))
        c.px(ex + 1, 16, hx("#ffd08a"))
    outline(c)
    return c


def make_portraits():
    for name, p in PORTRAITS.items():
        if p is None:
            continue
        portrait(p).save(f"{OUT}/portraits/{name}.png")
    steward_portrait().save(f"{OUT}/portraits/steward.png")


# ===================================================================== FX
def make_fx():
    c = Canvas(64, 64)
    d = np.sqrt((c.xx - 31.5) ** 2 + (c.yy - 31.5) ** 2) / 32.0
    a = np.clip(1 - d, 0, 1) ** 1.5
    steps = np.floor(a * 6 + bayer(64, 64) * 0.999) / 6.0  # banded, dithered
    c.a[..., :3] = 255
    c.a[..., 3] = (np.clip(steps, 0, 1) * 255).astype(np.uint8)
    c.save(f"{OUT}/fx/glow.png")
    p = Canvas(2, 2, (255, 255, 255))
    p.save(f"{OUT}/fx/px.png")
    q = Canvas(1, 1, (255, 255, 255))
    q.save(f"{OUT}/fx/dot.png")
    s = Canvas(8, 8)
    d = np.sqrt((s.xx - 3.5) ** 2 + (s.yy - 3.5) ** 2)
    m = d < 3.6
    s.a[m, :3] = 255
    s.a[m, 3] = np.where(bayer(8, 8)[m] > 0.35, 255, 0)
    s.save(f"{OUT}/fx/puff.png")
    # vignette overlay for the whole screen
    v = Canvas(320, 180)
    vv = vignette(v, 1.0) * 0.8
    v.a[..., 3] = np.where(vv > bayer(180, 320), 255, 0).astype(np.uint8)
    v.save(f"{OUT}/fx/vignette.png")
    # a soft dithered shadow under each character's feet
    sh = Canvas(24, 6)
    d = ((sh.xx - 11.5) / 12.0) ** 2 + ((sh.yy - 2.5) / 3.0) ** 2
    a = np.clip(1 - d, 0, 1)
    sh.a[..., 3] = np.where(a * 0.9 > bayer(6, 24), 150, 0).astype(np.uint8)
    sh.save(f"{OUT}/fx/shadow.png")


def main(argv):
    os.makedirs(OUT, exist_ok=True)
    if len(argv) >= 2 and argv[0] == "bg":
        for n in argv[1:]:
            BG[n]()
        return
    if argv and argv[0] == "sprites":
        make_sprites(argv[1:] or None)
        return
    if argv and argv[0] == "portraits":
        make_portraits()
        return
    for n, fn in BG.items():
        fn()
    make_sprites()
    make_portraits()
    make_fx()
    print("generated", len(BG), "backgrounds,", len(SPEC) + 3, "sprite sheets,", len(PORTRAITS), "portraits")


if __name__ == "__main__":
    main(sys.argv[1:])

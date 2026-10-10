#!/usr/bin/env python3
"""Membuat semua ikon aplikasi Bangkit dari geometri assets/bangkit.svg.

Jalankan dari akar proyek:  python3 tool/icons/generate_icons.py   (butuh Pillow)

Sumber gambar: lambang di assets/bangkit.svg (cincin tahan putus-putus, tombol hitam
dengan bayangan keras, fajar, dan buku terbuka). Tulisan "BANGKIT" dan "HADIST · STREAK"
di SVG sengaja TIDAK dipakai di ikon: tidak terbaca di ukuran kecil, dan desain memakai
istilah "hari berturut-turut", bukan "streak".

Keluaran:
  Android  res/mipmap-*/ic_launcher.png            ikon biasa (latar krem penuh)
           res/drawable-*/ic_launcher_foreground.png   lapisan depan ikon adaptif (transparan)
           res/drawable-*/ic_launcher_monochrome.png   ikon bertema Android 13+
           res/drawable-*/ic_stat_bangkit.png          ikon kecil notifikasi (putih)
  iOS      ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png   (tanpa alpha)
  Merek    design/brand/icon_1024.png, play_store_512.png
"""
import json
import math
import os
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))

# Warna (design/tokens.json)
INK = (23, 21, 21, 255)
ACCENT = (196, 154, 108, 255)
CREAM = (246, 241, 232, 255)
DIVIDER = (214, 206, 194, 255)
PAPER = (239, 233, 222, 255)
WHITE = (255, 255, 255, 255)
CLEAR = (0, 0, 0, 0)

# Geometri dari assets/bangkit.svg (viewBox 512). Pusat lambang = pusat cincin.
CX, CY = 248, 226
RING_R, RING_W, DASH, GAP = 136, 10, 14, 18
BTN_R, SHADOW_DY = 114, 8
RING_OUTER = RING_R + RING_W / 2 + 0.0  # 141
RAYS = [((248, 140), (248, 154)), ((184, 166), (195, 177)), ((312, 166), (301, 177)),
        ((158, 226), (172, 226)), ((338, 226), (324, 226))]
SUN_C, SUN_R = (248, 224), 40
PAGE_L = [('M', (248, 244)), ('C', (220, 232), (186, 234), (172, 242)), ('L', (172, 268)),
          ('C', (188, 260), (220, 258), (248, 270))]
PAGE_R = [('M', (248, 244)), ('C', (276, 232), (310, 234), (324, 242)), ('L', (324, 268)),
          ('C', (308, 260), (276, 258), (248, 270))]
SPINE = ((248, 244), (248, 272))


def bezier(p0, p1, p2, p3, n=24):
    pts = []
    for i in range(1, n + 1):
        t = i / n
        u = 1 - t
        pts.append((u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0],
                    u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1]))
    return pts


def path_points(cmds):
    pts, cur = [], None
    for c in cmds:
        if c[0] == 'M':
            cur = c[1]
            pts.append(cur)
        elif c[0] == 'L':
            cur = c[1]
            pts.append(cur)
        else:
            pts += bezier(cur, c[1], c[2], c[3])
            cur = c[3]
    return pts


class Canvas:
    """Kanvas supersampled: gambar dalam satuan desain, hasil diperkecil halus."""

    def __init__(self, size, scale, bg, ss=4):
        self.size, self.s, self.ss = size, scale, ss
        self.img = Image.new('RGBA', (size * ss, size * ss), bg)
        self.d = ImageDraw.Draw(self.img)

    def p(self, x, y):
        k = self.ss
        return ((self.size / 2 + (x - CX) * self.s) * k, (self.size / 2 + (y - CY) * self.s) * k)

    def pts(self, points):
        return [self.p(x, y) for x, y in points]

    def circle(self, cx, cy, r, fill):
        (x0, y0), (x1, y1) = self.p(cx - r, cy - r), self.p(cx + r, cy + r)
        self.d.ellipse([x0, y0, x1, y1], fill=fill)

    def line(self, a, b, w, fill):
        """Garis bertepi persegi (stroke-linecap: square)."""
        dx, dy = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dy)
        ux, uy = dx / L, dy / L
        h = w / 2
        a2 = (a[0] - ux * h, a[1] - uy * h)
        b2 = (b[0] + ux * h, b[1] + uy * h)
        nx, ny = -uy * h, ux * h
        quad = [(a2[0] + nx, a2[1] + ny), (b2[0] + nx, b2[1] + ny),
                (b2[0] - nx, b2[1] - ny), (a2[0] - nx, a2[1] - ny)]
        self.d.polygon(self.pts(quad), fill=fill)

    def ring(self, fill):
        """Cincin putus-putus: dash 14, jeda 18, ujung persegi, mulai jam 3 searah jarum jam."""
        circ = 2 * math.pi * RING_R
        d = 0.0
        while d < circ:
            a0 = (d - RING_W / 2) / RING_R
            a1 = (d + DASH + RING_W / 2) / RING_R
            outer, inner = RING_R + RING_W / 2, RING_R - RING_W / 2
            steps = 10
            arc_o = [(CX + outer * math.cos(a0 + (a1 - a0) * i / steps),
                      CY + outer * math.sin(a0 + (a1 - a0) * i / steps)) for i in range(steps + 1)]
            arc_i = [(CX + inner * math.cos(a1 - (a1 - a0) * i / steps),
                      CY + inner * math.sin(a1 - (a1 - a0) * i / steps)) for i in range(steps + 1)]
            self.d.polygon(self.pts(arc_o + arc_i), fill=fill)
            d += DASH + GAP

    def sun(self, fill):
        pts = [(SUN_C[0] + SUN_R * math.cos(math.pi * i / 40),
                SUN_C[1] - SUN_R * math.sin(math.pi * i / 40)) for i in range(41)]
        self.d.polygon(self.pts(pts), fill=fill)

    def page(self, cmds, fill, stroke, stroke_w):
        pts = path_points(cmds)
        if fill is not None:
            self.d.polygon(self.pts(pts), fill=fill)
        if stroke is not None:
            self.d.line(self.pts(pts + [pts[0]]), fill=stroke, width=int(stroke_w * self.s * self.ss),
                        joint='curve')

    def result(self):
        return self.img.resize((self.size, self.size), Image.LANCZOS)


def draw_color(size, frac, bg, ring=True):
    """Lambang berwarna. [frac] = diameter cincin / ukuran kanvas."""
    outer = RING_OUTER if ring else BTN_R + 1
    s = frac * size / (2 * outer)
    c = Canvas(size, s, bg, ss=4 if size >= 96 else 8)
    if ring:
        c.ring(ACCENT)
    c.circle(CX, CY + SHADOW_DY, BTN_R, DIVIDER)      # bayangan keras tombol
    c.circle(CX, CY, BTN_R + 1, INK)                   # tombol tahan
    for a, b in RAYS:
        c.line(a, b, 6, ACCENT)
    c.sun(ACCENT)
    c.page(PAGE_L, PAPER, INK, 3)
    c.page(PAGE_R, PAPER, INK, 3)
    c.line(SPINE[0], SPINE[1], 3, INK)
    return c.result()


def draw_mono(size, frac, ring=True):
    """Siluet satu warna (alpha): tombol padat, fajar dan buku dilubangi, cincin tetap ada."""
    outer = RING_OUTER if ring else BTN_R + 1
    s = frac * size / (2 * outer)
    c = Canvas(size, s, CLEAR, ss=4 if size >= 96 else 8)
    if ring:
        c.ring(WHITE)
    c.circle(CX, CY, BTN_R + 1, WHITE)
    for a, b in RAYS:
        c.line(a, b, 6, CLEAR)
    c.sun(CLEAR)
    c.page(PAGE_L, CLEAR, None, 0)
    c.page(PAGE_R, CLEAR, None, 0)
    c.line(SPINE[0], SPINE[1], 3, WHITE)
    return c.result()


def save(img, path, rgb=False):
    path = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if rgb:  # iOS/Play: tanpa alpha
        img = img.convert('RGB')
    img.save(path, optimize=True)


def main():
    res = 'android/app/src/main/res'
    legacy = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
    layer = {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432}
    stat = {'mdpi': 24, 'hdpi': 36, 'xhdpi': 48, 'xxhdpi': 72, 'xxxhdpi': 96}

    for dpi, px in legacy.items():
        save(draw_color(px, 0.78, CREAM), f'{res}/mipmap-{dpi}/ic_launcher.png')
    for dpi, px in layer.items():
        # Zona aman ikon adaptif = lingkaran 66/108 (61%); cincin 60% agar tidak terpotong topeng.
        save(draw_color(px, 0.60, CLEAR), f'{res}/drawable-{dpi}/ic_launcher_foreground.png')
        save(draw_mono(px, 0.60), f'{res}/drawable-{dpi}/ic_launcher_monochrome.png')
    for dpi, px in stat.items():
        save(draw_mono(px, 0.90, ring=False), f'{res}/drawable-{dpi}/ic_stat_bangkit.png')

    # iOS
    iconset = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    with open(os.path.join(ROOT, iconset, 'Contents.json')) as f:
        images = json.load(f)['images']
    for im in images:
        w = float(im['size'].split('x')[0])
        px = round(w * int(im['scale'].rstrip('x')))
        save(draw_color(px, 0.74, CREAM), f"{iconset}/{im['filename']}", rgb=True)

    # Merek: master dan ikon Play Store
    save(draw_color(1024, 0.74, CREAM), 'design/brand/icon_1024.png', rgb=True)
    save(draw_color(512, 0.74, CREAM), 'design/brand/play_store_512.png', rgb=True)
    print('Selesai.')


if __name__ == '__main__':
    main()

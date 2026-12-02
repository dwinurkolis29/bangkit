#!/usr/bin/env python3
"""Feature graphic Play Store 1024x500. Jalankan dari akar proyek: python3 play-store/tools/feature_graphic.py
Butuh Pillow. Warna dari design/tokens.json. Font: Courier New Bold bawaan macOS (Courier Prime belum dipaketkan)."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H, SS = 1024, 500, 2
INK, SCREEN, ACCENT, SOFT = (23, 21, 21), (246, 241, 232), (196, 154, 108), (74, 69, 66)
FONT = '/System/Library/Fonts/Supplemental/Courier New Bold.ttf'
SHOT = 'play-store/screenshots/04-beranda-selesai.png'
OUT = 'play-store/feature-graphic-1024x500.png'

img = Image.new('RGB', (W * SS, H * SS), SCREEN)
d = ImageDraw.Draw(img)
f = lambda s: ImageFont.truetype(FONT, s * SS)

# garis buku di kiri bawah (kesan kertas bergaris)
for y in range(60, H, 36):
    d.line([(0, y * SS), (560 * SS, y * SS)], fill=(220, 212, 200), width=SS)

d.text((64 * SS, 120 * SS), 'BANGKIT', font=f(78), fill=INK)
d.text((66 * SS, 224 * SS), 'Tahan satu tombol.\nBaca 3 hadist.', font=f(30), fill=SOFT, spacing=10 * SS)
x0, y0, cf = 66 * SS, 372 * SS, f(20)
for label in ['Hari berturut-turut', 'Tanpa iklan']:
    pw = d.textlength(label, font=cf) + 36 * SS
    d.rectangle([x0, y0, x0 + pw, y0 + 46 * SS], outline=INK, width=int(1.5 * SS))
    d.text((x0 + 18 * SS, y0 + 10 * SS), label, font=cf, fill=INK)
    x0 += pw + 14 * SS
d.rectangle([66 * SS, 340 * SS, 206 * SS, 346 * SS], fill=ACCENT)

# ponsel di kanan
s = Image.open(SHOT).convert('RGB')
s = s.crop((0, 0, s.width, int(s.width * 1.78)))  # potong bagian bawah kosong agar ponsel utuh
pw = 218 * SS
s = s.resize((pw, int(pw * s.height / s.width)), Image.LANCZOS)
b = 10 * SS
frame = Image.new('RGBA', (s.width + 2 * b, s.height + 2 * b), (0, 0, 0, 0))
ImageDraw.Draw(frame).rectangle([0, 0, frame.width - 1, frame.height - 1], fill=INK + (255,))
frame.paste(s, (b, b))
px, py = 708 * SS, 36 * SS
shadow = Image.new('RGBA', (frame.width + 60 * SS, frame.height + 60 * SS), (0, 0, 0, 0))
ImageDraw.Draw(shadow).rectangle([30 * SS, 38 * SS, 30 * SS + frame.width, 38 * SS + frame.height], fill=(0, 0, 0, 70))
shadow = shadow.filter(ImageFilter.GaussianBlur(10 * SS))
img.paste(shadow, (px - 30 * SS, py - 30 * SS), shadow)
img.paste(frame, (px, py), frame)
img.resize((W, H), Image.LANCZOS).convert('RGB').save(OUT)

#!/usr/bin/env python3
"""İzleme odası ekranları: bölgelerin oyundaki görüntüleri (kam_01..12.png) -> varliklar/tesis_kamera.png (6x2, her biri 256x144). Kullanım: tesis_kamera.py <klasör>"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
AD = ['YEŞİLKÖY'] if len(sys.argv) > 2 else ['SESSİZ VADİ - KAMP', 'SESSİZ VADİ - ŞEHİR', 'KORKUTELİ', 'PANEMATİKOS', 'FABRİKA', 'KURT DERESİ', 'SİSLİ KORU', 'KARANLIK KORU', 'ÇAMLIBEL', 'HAPİSHANE', 'KURTBELİ', 'BURGAZ']
F = '../varliklar/font/Rubik.ttf'
def f(n): q = ImageFont.truetype(F, n); q.set_variation_by_axes([700]); return q
TEK = len(sys.argv) > 2; W = Image.new('RGB', (256, 144) if TEK else (1536, 288))
for i, ad in enumerate(AD):
    im = Image.open('%s/kam_%02d.png' % (sys.argv[1], 13 if TEK else i + 1)).convert('RGB').resize((256, 144), Image.LANCZOS); a = np.asarray(im).astype(float); m = a.mean(); a *= min(1.9, 105 / max(m, 1)); g = a @ [.3, .59, .11]
    a = a * .72 + (g[..., None] * [.84, 1.0, .92]) * .34; a[::3] *= .86; yy, xx = np.mgrid[0:144, 0:256]; a *= (1.06 - .42 * (((xx - 128) / 128) ** 2 + ((yy - 72) / 72) ** 2) / 2)[..., None]
    im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im); d.fontmode = '1'
    d.rectangle([0, 0, 255, 17], fill=(8, 14, 12)); d.text((6, 1), 'KAM %02d' % (13 if TEK else i + 1), font=f(12), fill=(140, 240, 170)); d.text((250, 1), ad, font=f(12), fill=(235, 240, 225), anchor='ra')
    d.ellipse([8, 128, 16, 136], fill=(240, 60, 40)); d.text((20, 124), 'KAYIT', font=f(11), fill=(240, 240, 230)); d.rectangle([0, 0, 255, 143], outline=(10, 12, 13), width=3); W.paste(im, (i % 6 * 256, i // 6 * 144))
W.save('../varliklar/arayuz/kam13.png' if TEK else '../varliklar/tesis_kamera.png')

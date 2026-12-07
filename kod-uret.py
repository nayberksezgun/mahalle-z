#!/usr/bin/env python3
"""Mahalle Z erişim kodu üretici.
Kullanım:
  python kod-uret.py 5          -> 5 yeni kod ekler (eskileri korur)
  python kod-uret.py sil KOD    -> bir kodu iptal eder
  python kod-uret.py ayarla A B -> tüm kodları verilenlerle değiştirir
  python kod-uret.py liste      -> kodları gösterir
Açık kodlar kodlar-gizli.txt dosyasında kalır (git'e girmez, kimseye gösterme).
kodlar.js yalnız özet (hash) içerir; commit edilip yüklenir.
"""
import sys, re, secrets, os
HERE = os.path.dirname(os.path.abspath(__file__))
JS = os.path.join(HERE, 'kodlar.js')
TXT = os.path.join(HERE, 'kodlar-gizli.txt')
ALF = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'
SALT = 'mz-z-kod:'

def imul(a, b): return ((a & 0xffffffff) * (b & 0xffffffff)) & 0xffffffff
def cyrb53(s, seed=0):
    h1 = (0xdeadbeef ^ seed) & 0xffffffff; h2 = (0x41c6ce57 ^ seed) & 0xffffffff
    for ch in s:
        c = ord(ch)
        h1 = imul(h1 ^ c, 2654435761); h2 = imul(h2 ^ c, 1597334677)
    h1 = imul(h1 ^ (h1 >> 16), 2246822507); h1 ^= imul(h2 ^ (h2 >> 13), 3266489909)
    h2 = imul(h2 ^ (h2 >> 16), 2246822507); h2 ^= imul(h1 ^ (h1 >> 13), 3266489909)
    h1 &= 0xffffffff; h2 &= 0xffffffff
    return 4294967296 * (2097151 & h2) + h1
def b36(n):
    d = '0123456789abcdefghijklmnopqrstuvwxyz'; r = ''
    while n: n, m = divmod(n, 36); r = d[m] + r
    return r or '0'
def hh(code):
    c = SALT + code.strip().upper()
    return b36(cyrb53(c, 0)) + b36(cyrb53(c, 7))

def read_codes():
    if not os.path.exists(TXT): return []
    return [l.strip() for l in open(TXT, encoding='utf-8') if l.strip()]
def write_all(codes):
    open(TXT, 'w', encoding='utf-8').write('\n'.join(codes) + ('\n' if codes else ''))
    hs = ','.join('"%s"' % hh(c) for c in codes)
    open(JS, 'w', encoding='utf-8').write(
        '// Erişim kodları (yalnız özet/hash tutulur). Kod eklemek için: python kod-uret.py <adet>\nwindow.KODLAR=[%s];\n' % hs)

a = sys.argv[1:] or ['liste']
codes = read_codes()
if a[0] == 'liste':
    print('\n'.join(codes) or '(kod yok)')
elif a[0] == 'sil' and len(a) > 1:
    k = a[1].strip().upper()
    if k in codes: codes.remove(k); write_all(codes); print('silindi:', k)
    else: print('bulunamadı:', k)
elif a[0] == 'ayarla' and len(a) > 1:
    codes = [c.strip().upper() for c in a[1:]]; write_all(codes); print('\n'.join(codes))
elif re.fullmatch(r'\d+', a[0]):
    new = []
    for _ in range(int(a[0])):
        new.append(''.join(secrets.choice(ALF) for _ in range(6)))
    codes += new; write_all(codes); print('\n'.join(new))
else:
    print(__doc__)

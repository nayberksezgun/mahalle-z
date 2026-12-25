#!/usr/bin/env python3
"""Mahalle Z müzikleri (2. takım): Meta piyano, naylon gitar ve elektro bas örneklerinden (CC0) çalınır, dikişsiz döngü olarak yazılır.
Kullanım: muzik_uret.py <instruments klasörü> <çıktı klasörü> [ad,...]   (github.com/facebookincubator/meta-open-sound, systems/instruments)"""
import glob, os, re, subprocess, sys
import numpy as np
from scipy.signal import fftconvolve, butter, sosfilt
SR = 44100; INS, CIK = sys.argv[1], sys.argv[2]; YALNIZ = sys.argv[3].split(',') if len(sys.argv) > 3 else None
AD = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}; NOT = ['C', 'Cs', 'D', 'Ds', 'E', 'F', 'Fs', 'G', 'Gs', 'A', 'As', 'B']
def m(s):
    if isinstance(s, int): return s
    g = re.match(r'([A-G])([#b]?)(-?\d)', s); return AD[g[1]] + (g[2] == '#') - (g[2] == 'b') + 12 * (int(g[3]) + 1)
def hz(n): return 440 * 2 ** ((n - 69) / 12)
_c = {}
def orn(f):
    if f not in _c:
        x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-'], capture_output=True, check=True).stdout, '<f4').reshape(-1, 2).copy()
        e = np.abs(x).max(1); i = int(np.argmax(e > e.max() * .04)); x = x[max(0, i - 60):]; r = np.sqrt((x[:SR // 2] ** 2).mean()) + 1e-9; x *= .1 / r; x[:40] *= np.linspace(0, 1, 40)[:, None]; _c[f] = x
    return _c[f]
def akort(x, n):
    """Gitar örnekleri 10-35 sent pes: ölçüp düzeltir (özilinti ile)"""
    y = x[4000:4000 + 32768].mean(1); y = y * np.hanning(len(y)); S = np.abs(np.fft.rfft(y, 1 << 17)) ** 2; ac = np.fft.irfft(S); p = SR / hz(n); k = 6      # 6. dönem: ince çözünürlük
    a, b = int(p * k * .97), int(p * k * 1.03) + 1; i = a + int(np.argmax(ac[a:b])); q = ac[i - 1:i + 2]; i += .5 * (q[0] - q[2]) / (q[0] - 2 * q[1] + q[2]); oran = p * k / i      # ölçülen/istenen
    if abs(np.log2(oran)) * 1200 > 48: return x
    t = np.arange(0, len(x) - 2, 1 / oran); return np.stack([np.interp(t, np.arange(len(x)), x[:, c]) for c in (0, 1)], 1).astype('f4')
def ses(alet, n):
    k = (alet, n)
    if k not in _c:
        x = _ses(alet, n); _c[k] = akort(x, n) if alet == 'n' else np.tanh(x * 7) / 5 if alet == 'b' else x
    return _c[k]
def _ses(alet, n):
    a = NOT[n % 12] + str(n // 12 - 1)
    if alet.startswith('p'): return orn('%s/meta-piano/ogg/INSPiano_Vel0%s_%s_01.ogg' % (INS, alet[1], a))
    if alet == 'n':
        for t in (['LowE', 'A', 'D', 'G', 'B', 'HighE'] if n < 64 else ['HighE', 'B']):
            f = '%s/meta-nylon-guitar/ogg/INSGuitarNylon_String%s_Vel01Finger_%s_01.ogg' % (INS, t, a)
            L = [40, 45, 50, 55, 59, 64][['LowE', 'A', 'D', 'G', 'B', 'HighE'].index(t)]
            if os.path.exists(f) and (n - L <= 5 or t in ('HighE',)): return orn(f)
    if alet == 'b': return orn(sorted(glob.glob('%s/meta-electric-bass/ogg/INSBassElectric_String*_Finger_%s_01.ogg' % (INS, a)))[0])
    raise SystemExit('nota yok %s %s' % (alet, a))
def suz(x, tip, f, d=2): return sosfilt(butter(d, f, tip, fs=SR, output='sos'), x, axis=0)
class Parca:
    def __init__(s, ad, bpm, vurus, olcu, tohum):
        s.ad, s.b, s.v, s.n = ad, 60 / bpm, vurus, olcu; s.T = s.b * vurus * olcu; s.L = int(round(s.T * SR)); s.kuru = np.zeros((s.L + SR * 9, 2), 'f4'); s.yanki = np.zeros_like(s.kuru); s.r = np.random.default_rng(tohum)
    def t(s, olcu, vurus=0.): return (olcu * s.v + vurus) * s.b
    def koy(s, x, t, g, pan=0., y=.3):
        i = int(max(0, t) * SR); k = min(len(x), len(s.kuru) - i)
        if x.ndim == 1: x = np.stack([x, x], 1)
        q = x[:k] * g * np.array([min(1, 1 - pan), min(1, 1 + pan)]); s.kuru[i:i + k] += q; s.yanki[i:i + k] += q * y
    def cal(s, alet, n, olcu, vurus, sure, g=.5, pan=0., y=.3, bir=.5):
        """sure vuruş cinsinden; bir: bırakınca sönme süresi (sn)"""
        n = m(n); x = ses(alet, n); d = int(sure * s.b * SR); r = int(bir * SR); x = x[:d + r].copy()
        if len(x) > d: x[d:] *= (np.linspace(1, 0, len(x) - d) ** 2)[:, None]
        else: x[-400:] *= np.linspace(1, 0, min(400, len(x)))[:, None]
        s.koy(x, s.t(olcu, vurus) + s.r.normal(0, .007), g * (1 + s.r.normal(0, .06)), pan, y)
    def pad(s, notalar, olcu, vurus, sure, g=.06, atak=1.6, son=2.2, koyu=1.7, y=.6, h=9):
        d = sure * s.b + son; t = np.arange(int(d * SR)) / SR; o = np.zeros((len(t), 2))
        for n in notalar:
            f = hz(m(n))
            for c in range(2):
                for dt in (-.0021, .0016 + .0006 * c):
                    fz = 2 * np.pi * (f * (1 + dt + .0004 * c)) * t + .9 * np.sin(2 * np.pi * (.13 + .05 * c) * t + s.r.uniform(0, 6)); p = s.r.uniform(0, 6)
                    for k in range(1, h + 1):
                        if f * k < 7000: o[:, c] += np.sin(k * fz + p * k) / k ** koyu
        e = np.clip(t / atak, 0, 1) ** 1.4 * np.clip((d - t) / son, 0, 1) ** 1.3; s.koy(o * e[:, None], s.t(olcu, vurus), g / len(notalar) ** .6, 0, y)
    def gum(s, olcu, vurus, g=.5, f0=74, f1=40, sn=.55, y=.15):
        t = np.arange(int(sn * SR)) / SR; f = f1 + (f0 - f1) * np.exp(-t * 26); s.koy(np.tanh(2.6 * np.sin(2 * np.pi * np.cumsum(f) / SR) + .5) * .62 * np.exp(-t * 7) * np.clip(t / .004, 0, 1), s.t(olcu, vurus), g, 0, y)
    def hisir(s, olcu, vurus, sure, f0, f1, g=.05, y=.5, atak=.5):
        """bant geçiren gürültü kabarması"""
        k = int(sure * s.b * SR); x = s.r.normal(0, 1, (k, 2)); x = suz(suz(x, 'highpass', f0), 'lowpass', f1); u = np.arange(k) / k; e = np.where(u < atak, u / atak, (1 - u) / (1 - atak)) ** 1.6; s.koy(x * e[:, None], s.t(olcu, vurus), g, 0, y)
    def tik(s, olcu, vurus, g=.03, pan=0., f=5200):
        t = np.arange(int(.05 * SR)) / SR; x = suz(s.r.normal(0, 1, len(t)), 'highpass', f) * np.exp(-t * 130); s.koy(x, s.t(olcu, vurus), g, pan, .35)
    def bitir(s, rt=2.6, islak=.5, koyu=4200, lufs=-22.4):
        k = int(rt * 1.4 * SR); t = np.arange(k) / SR; ir = np.random.default_rng(3).normal(0, 1, (k, 2)) * np.exp(-6.9 * t / rt)[:, None] * np.clip(t / .025, 0, 1)[:, None]; ir = suz(suz(ir, 'lowpass', koyu), 'highpass', 180); ir /= np.sqrt((ir ** 2).sum(0))
        w = np.stack([fftconvolve(s.yanki[:, c], ir[:, c])[:len(s.kuru)] for c in range(2)], 1); x = s.kuru + w * islak; x = suz(x, 'highpass', 32)
        d = x[:s.L].copy(); q = x[s.L:]; d[:len(q)] += q[:s.L]      # kuyruk başa sarılır: dikişsiz döngü
        d = np.tanh(d / max(1e-9, np.abs(d).max()) * 1.15) / 1.15
        yol = '%s/%s.wav' % (CIK, s.ad); wav(yol, d * .5); e = subprocess.run(['ffmpeg', '-i', yol, '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True).stderr; l = float(re.findall(r'I:\s+(-?[\d.]+) LUFS', e)[-1])
        g = 10 ** ((lufs - l) / 20) * .5; tepe = np.abs(d).max() * g
        if tepe > .8: g *= .8 / tepe
        d = d * g; k = SR // 4; wav(yol, np.concatenate([d[-k:], d, d[:SR * 2 // 5]]))      # başa ve sona pay: mp3 boşluğu döngüde duyulmaz (ses.gd DONGU)
        c = '%s/%s.mp3' % (CIK, s.ad); subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', yol, '-c:a', 'libmp3lame', '-b:a', '64k', '-joint_stereo', '1', c], check=True)
        print('%-15s %.4f sn  %4d KB  tepe %.2f  ses %.1f' % (s.ad, s.L / SR, os.path.getsize(c) // 1024, tepe, l + 20 * np.log10(g / .5)))
def wav(yol, x): subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', yol], input=x.astype('<f4').tobytes(), check=True)
def ezgi(p, alet, L, g, pan=0., y=.45, kay=0, bir=.7):
    """L: (ölçü, 'A4:1.5 C5:.5 -:1 ...')"""
    for o, s in L:
        v = 0.
        for q in s.split():
            a, d = q.split(':'); d = float(d)
            if a != '-': p.cal(alet, m(a) + kay, o, v, d, g * (1.08 if v == 0 else 1), pan, y, bir)
            v += d
def arpej(p, alet, akor, dizi, o0, desen, adim, g, pan=0., y=.3, bir=.6, son=None):
    for i, a in enumerate(dizi):
        N = akor[a].split(); u = len(desen) * adim
        for j, k in enumerate(desen):
            if k is None: continue
            v = j * adim; p.cal(alet, N[min(k, len(N) - 1)], o0 + i, v, u - v if k == 0 else adim * 2.2, g * (1.25 if k == 0 else .8 + .1 * (j % 2 == 0)), pan, y, bir)

def sokak():      # gündüz 2: tek gitar, boş sokak
    p = Parca('mus_gunduz2', 70, 4, 20, 11); A = dict(Am='A2 E3 A3 C4 E4', F='F2 C3 F3 A3 C4', E='E2 B2 G#3 B3 D4', Dm='D3 A3 D4 F4 A4', G='G2 D3 G3 B3 D4', C='C3 G3 C4 E4 G4', Bb='F2 Bb3 D4 F4 Bb3')
    D = 'Am Am F E Am Dm E Am F G C Am Dm Am E E F E Am Am'.split(); arpej(p, 'n', A, D, 0, [0, 2, 3, 4, 3, 2, 3, 2], .5, .30, -.18)
    M = [(4, 'A4:1.5 C5:.5 B4:1 E4:1'), (5, 'D5:1.5 C5:.5 A4:2'), (6, 'B4:1 G#4:1 B4:.5 C5:.5 D5:1'), (7, 'C5:3 -:1'), (8, 'A4:1 C5:1 F5:1.5 E5:.5'), (9, 'D5:2 B4:1 D5:1'), (10, 'E5:1.5 D5:.5 C5:2'), (11, 'B4:1 A4:3'), (12, 'F4:1 A4:1 D5:2'), (13, 'C5:1 B4:1 A4:2'), (14, 'B4:1.5 C5:.5 B4:1 G#4:1'), (15, 'E4:4'), (18, 'A4:1.5 C5:.5 B4:1 E4:1'), (19, 'A4:3 -:1')]
    ezgi(p, 'n', M, .50, .22); ezgi(p, 'p1', [(8, 'A5:4'), (10, 'G5:4'), (12, 'F5:4'), (14, 'G#5:2 B5:2'), (17, 'E5:4')], .16, .3, .9)
    for o, n in ((8, ['A3', 'C4', 'F4']), (10, ['G3', 'C4', 'E4']), (12, ['A3', 'D4', 'F4']), (14, ['G#3', 'B3', 'E4'])): p.pad(n, o, 0, 7.5, .012)
    p.bitir(2.0, .42)
def uykusuz():    # gece 2: seyrek piyano
    p = Parca('mus_gece2', 56, 4, 16, 12)
    for o, n in ((0, 'E2 B2 G3'), (2, 'C2 G2 E3'), (4, 'A2 E3 C4'), (6, 'B2 F#3 A3'), (8, 'E2 B2 G3'), (10, 'C2 G2 F#3'), (12, 'A2 E3 B3'), (14, 'B2 F#3 D#4')): p.pad(n.split(), o, 0, 8, .034, 2.6, 3.2, 2.0); p.cal('p2', n.split()[0], o, 0, 7, .30, -.1, .6, 1.5)
    M = [(0, '-:2 B4:2'), (1, 'E5:1.5 D#5:.5 B4:2'), (2, '-:1 G4:1 E5:2'), (3, 'D5:1 C5:3'), (4, '-:1.5 C5:.5 B4:1 E4:1'), (5, 'A4:4'), (6, '-:1 F#4:1 C5:2'), (7, 'B4:4'), (8, 'E4:1.5 G4:.5 F#4:1 B3:1'), (9, 'A4:1.5 G4:.5 F#4:1 E4:1'), (10, '-:2 F#5:2'), (11, 'E5:1 B4:3'), (12, '-:1 E5:1 G5:2'), (13, 'F#5:1.5 E5:.5 B4:2'), (14, 'D#5:4'), (15, '-:2 B3:2')]
    ezgi(p, 'p2', M, .34, .12, 1.0, 0, 1.6); ezgi(p, 'p1', [(3, '-:3 B5:1'), (7, '-:2 C6:2'), (11, '-:3 F#6:1'), (15, 'A5:4')], .14, .4, 1.4, 0, 2.); p.hisir(5, 0, 12, 300, 900, .010); p.hisir(12, 0, 12, 250, 700, .010); p.bitir(3.8, .62, 3200)
def ates():       # kamp: akşam ve ateş başı
    p = Parca('mus_kamp', 92, 3, 32, 13); A = dict(C='C3 G3 C4 E4', Am='A2 E3 A3 C4', F='F2 C3 A3 C4', G='G2 D3 G3 B3', Em='E2 B2 G3 B3', Dm='D3 A3 D4 F4')
    D = 'C C Am Am F F G G C C Em Em F F G G Am Am F F C C G G F G Am Am Dm G C C'.split(); arpej(p, 'n', A, D, 0, [0, 1, 2, 3, 2, 1], .5, .28, -.2, .3)
    M = [(4, 'A4:2 C5:1'), (5, 'A4:3'), (6, 'B4:2 D5:1'), (7, 'B4:3'), (8, 'C5:2 E5:1'), (9, 'D5:1 C5:2'), (10, 'B4:2 G4:1'), (11, 'B4:3'), (12, 'A4:1 C5:1 F5:1'), (13, 'E5:2 C5:1'), (14, 'D5:3'), (15, '-:3'), (16, 'E5:2 D5:1'), (17, 'C5:2 A4:1'), (18, 'A4:1 C5:1 A4:1'), (19, 'F4:3'), (20, 'G4:1 C5:1 E5:1'), (21, 'E5:2 D5:1'), (22, 'D5:3'), (23, '-:3'), (24, 'C5:2 A4:1'), (25, 'B4:2 G4:1'), (26, 'A4:2 C5:1'), (27, 'E5:3'), (28, 'F5:1 E5:1 D5:1'), (29, 'B4:2 D5:1'), (30, 'C5:3'), (31, '-:3')]
    ezgi(p, 'p2', M, .36, .18, .6, 0, 1.0)
    for o, n in ((16, ['A3', 'C4', 'E4']), (18, ['A3', 'C4', 'F4']), (20, ['G3', 'C4', 'E4']), (22, ['G3', 'B3', 'D4']), (24, ['A3', 'C4', 'F4']), (26, ['A3', 'C4', 'E4']), (28, ['A3', 'D4', 'F4']), (30, ['G3', 'C4', 'E4'])): p.pad(n, o, 0, 6, .014)
    p.bitir(2.2, .42)
def nefes():      # Kurtbeli: sürünün içinden yürümek
    p = Parca('kurtbeli_muzik', 50, 4, 14, 14); p.pad(['D2', 'A2'], 0, 0, 56, .050, 3, 3, 1.3, .3, 14); p.pad(['D3'], 2, 0, 44, .016, 9, 9, 1.3, .5, 10)
    for o in range(14): p.gum(o, 0, .30, 96, 58, .4); p.gum(o, .42, .19, 90, 55, .4)
    for o, n in ((1, 'A3 Bb3'), (4, 'G#3 A3 D4'), (7, 'Eb4 D4 A3'), (10, 'A3 Bb3 E4')): p.pad(n.split(), o, 0, 9, .024, 4, 4, 1.8, .9)
    ezgi(p, 'p1', [(0, 'D2:4'), (2, '-:2 Eb2:2'), (3, 'D2:4'), (5, '-:1 G#5:3'), (6, 'A5:4'), (7, 'D2:4'), (8, '-:2 Eb2:2'), (9, 'C#2:4'), (10, '-:1 A5:1 G#5:2'), (12, 'D2:2 A2:2'), (13, 'Bb2:4')], .36, 0, 1.2, 0, 2.)
    for o in (2, 5, 8, 11): p.hisir(o, 0, 9, 500, 1600, .014, .9, .7)
    p.bitir(4.2, .7, 2600, -23.5)
def derin():      # su altı
    p = Parca('sualti_muzik', 54, 4, 16, 15)
    for o, n in ((0, 'F2 C3 A3 E4'), (2, 'G2 D3 B3 F4'), (4, 'E2 B2 G3 D4'), (6, 'A2 E3 B3 C4'), (8, 'F2 C3 A3 B3'), (10, 'G2 D3 A3 B3'), (12, 'A2 E3 G3 C4'), (14, 'A2 E3 A3 B3')): p.pad(n.split(), o, 0, 8, .046, 3, 4, 2.5, .8, 6)
    M = [(0, '-:1 E5:1 B5:2'), (1, '-:2 A5:2'), (2, '-:1 D5:1 F5:2'), (3, 'B4:4'), (4, '-:1 G5:1 F#5:2'), (5, '-:2 D5:2'), (6, 'A4:1.5 C5:.5 B4:1 E4:1'), (7, '-:4'), (8, '-:1 B5:1 C6:2'), (9, 'A5:4'), (10, '-:2 D6:2'), (11, 'B5:2 A5:2'), (12, 'A5:1.5 C6:.5 B5:1 E5:1'), (13, 'D6:1.5 C6:.5 A5:2'), (14, '-:2 E5:2'), (15, '-:4')]
    for k, (g, d) in enumerate(((.28, 0), (.13, .75), (.065, 1.5))): ezgi(p, 'p1', [(o, ('-:%g ' % d if d else '') + s) for o, s in M], g, (0, .45, -.45)[k], 1.5, 0, 2.2)
    for o in (0, 4, 8, 12): p.cal('p1', 'F1' if o in (0, 8) else ('E1' if o == 4 else 'A1'), o, 0, 12, .34, 0, .9, 2.)
    p.bitir(5.0, .8, 2400, -23)
def eksiyedi():   # Ana Merkez
    p = Parca('tesis_muzik', 88, 4, 24, 16); K = ['C2', None, 'C2', None, None, 'Eb2', None, 'Db2']; K2 = ['C2', None, 'C2', None, None, 'Gb2', 'F2', None]
    p.pad(['C2', 'G2', 'C3'], 0, 0, 96, .040, 2, 2, 1.4, .3, 12)
    for o in range(24):
        if 2 <= o < 22 and o not in (11,):
            for j, n in enumerate(K2 if o % 4 == 3 else K):
                if n: p.cal('b', n, o, j * .5, .42, .30, 0, .12, .09)
        for j in range(8):
            if o >= 6 and o not in (11, 12) and (j % 2 or o >= 14): p.tik(o, j * .5, .016 + .010 * (j == 5), .35 if j % 4 < 2 else -.35)
        if o >= 4 and o % 2 == 0: p.gum(o, 0, .22, 110, 62, .5)
    for o, n in ((4, 'G3 Ab3'), (8, 'Gb3 G3 C4'), (12, 'F3 Ab3 Db4'), (16, 'G3 Ab3 Eb4'), (20, 'Gb3 C4 Db4')): p.pad(n.split(), o, 0, 14, .020, 3, 4, 1.8, .9)
    ezgi(p, 'p3', [(4, '-:2.5 G5:.3'), (6, '-:2.5 Gb5:.3'), (8, '-:2.5 G5:.3 -:.7 Ab5:.3'), (10, '-:2.5 Gb5:.3'), (14, '-:2.5 G5:.3'), (16, '-:.5 C6:.3 -:1.7 G5:.3'), (18, '-:2.5 Gb5:.3'), (20, '-:.5 Db6:.3 -:1.7 G5:.3')], .15, .3, 1.6, 0, .25)
    ezgi(p, 'p2', [(11, 'C2:4'), (12, 'C4:1.5 Eb4:.5 D4:1 G3:1'), (13, 'F4:1.5 Eb4:.5 Db4:2'), (22, 'C2:8')], .34, -.1, 1., 0, 1.8); p.hisir(9, 0, 10, 700, 2400, .012, .8, .85); p.hisir(18, 0, 14, 700, 2400, .012, .8, .85); p.bitir(3.2, .5, 3600, -23)
def sonvapur():   # final gecesi
    p = Parca('burgaz_final', 84, 4, 24, 17); A = dict(Cm='C3 G3 C4 Eb4 G4', Ab='Ab2 Eb3 Ab3 C4 Eb4', Eb='Eb3 Bb3 Eb4 G4 Bb4', Bb='Bb2 F3 Bb3 D4 F4', Fm='F2 C3 Ab3 C4 F4', G='G2 D3 G3 B3 F4')
    D = 'Cm Ab Eb Bb Cm Ab Fm G Cm Ab Eb Bb Ab Bb Cm Cm Fm Ab Eb G Ab Bb Cm Cm'.split()
    for i, a in enumerate(D):
        N = A[a].split(); g = .20 + .10 * min(1, i / 12)
        for j, k in enumerate([1, 2, 3, 2, 4, 2, 3, 2]): p.cal('p2', N[k], i, j * .5, .9, g * (1.15 if j in (0, 4) else .85), .15, .4, .5)
        r = m(N[0]); r = r if r < 44 else r - 12
        for j in ((0, 3.5) if i < 8 else (0, 1.5, 2, 3.5)): p.cal('b', r, i, j, .45 if j else 1.3, .34, 0, .12, .15)
        if i >= 4:
            p.gum(i, 0, .24, 120, 64, .5); p.gum(i, 2.5, .16, 120, 64, .45)
            if i >= 8: p.gum(i, 3.5, .13, 150, 85, .3); p.gum(i, 3.75, .16, 150, 85, .3)
        if i % 4 == 3: p.hisir(i, 0, 4, 900, 4000, .012, .6, .92)
        p.pad([q for q in N[1:4]], i, 0, 3.6, .012 + .016 * min(1, i / 10), .5, .9, 1.55, .5, 11)
    M = [(8, 'C5:1.5 Eb5:.5 D5:1 G4:1'), (9, 'F5:1.5 Eb5:.5 C5:2'), (10, 'G5:1.5 F5:.5 Eb5:2'), (11, 'D5:4'), (12, 'C5:1 Eb5:1 Ab5:2'), (13, 'G5:1 F5:1 D5:2'), (14, 'Eb5:3 D5:1'), (15, 'C5:4'), (16, 'Ab4:1 C5:1 F5:2'), (17, 'Eb5:2 C5:2'), (18, 'G5:1.5 Ab5:.5 G5:2'), (19, 'F5:2 D5:2'), (20, 'C5:1.5 Eb5:.5 Ab5:2'), (21, 'Bb5:2 F5:2'), (22, 'G5:4')]
    ezgi(p, 'p3', M, .34, -.12, .5, 0, .9); ezgi(p, 'p2', M, .20, -.2, .5, -12, .9); p.bitir(2.6, .42, 4200, -21.8)
def yalicam():    # kapanış yazıları
    p = Parca('burgaz_kapanis', 64, 4, 20, 18); A = dict(A='A2 E3 A3 C#4', Eg='G#2 E3 B3 D4', Fm='F#2 C#3 A3 C#4', D='D2 A2 F#3 A3', E='E2 B2 G#3 B3', Cm='C#3 G#3 C#4 E4', d='D2 A2 F3 A3')
    D = 'A Eg Fm D A Eg D D Fm Cm D E A Eg D E D d A A'.split(); arpej(p, 'p2', A, D, 0, [0, 1, 2, 3, 2, 1, 2, 1], .5, .17, -.12, .4, .9)
    M = [(2, 'A4:1.5 C#5:.5 B4:1 E4:1'), (3, 'D5:1.5 C#5:.5 A4:2'), (4, 'C#5:1.5 E5:.5 D5:1 A4:1'), (5, 'B4:4'), (6, 'F#5:1.5 E5:.5 D5:2'), (7, 'A4:1 B4:1 C#5:2'), (8, 'A4:1 C#5:1 F#5:2'), (9, 'E5:2 G#4:2'), (10, 'F#5:1.5 E5:.5 D5:1 C#5:1'), (11, 'B4:4'), (12, 'A4:1.5 C#5:.5 B4:1 E4:1'), (13, 'D5:1.5 C#5:.5 B4:2'), (14, 'A5:2 F#5:2'), (15, 'E5:1.5 D5:.5 B4:2'), (16, 'F#5:2 E5:1 D5:1'), (17, 'F5:2 D5:2'), (18, 'C#5:4')]
    ezgi(p, 'p2', M, .42, .12, .6, 0, 1.2)
    for i, a in enumerate(D):
        if i >= 8: p.pad(A[a].split()[1:], i, 0, 3.6, .012, 1., 1.6)
    ezgi(p, 'n', [(18, '-:2 E4:1 A4:1'), (19, 'C#5:4')], .30, .25, .7); p.bitir(2.8, .5, 3800, -22.4)
os.makedirs(CIK, exist_ok=True)
for f in (sokak, uykusuz, ates, nefes, derin, eksiyedi, sonvapur, yalicam):
    if YALNIZ is None or f.__name__ in YALNIZ: f()

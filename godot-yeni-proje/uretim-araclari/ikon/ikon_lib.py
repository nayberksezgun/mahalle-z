"""Eşya ikonları için ortak çizim aracı (32x32, Mahalle Z stil kuralları).
Her parça bir maske + malzeme rampası + yuvarlaklıktır; ışık hep sol üstten gelir, tonlar palete oturur."""
import math, os, numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt
N = int(os.environ.get("IKON_N", 32))
H = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))
R = {k: [H(c) for c in v.split()] for k, v in {
 'ip': '#4e3824 #7f6140 #ad8a5a #d6b985', 'mavi': '#1d3350 #2d5680 #4a82ae #86b6d4', 'krem': '#7d776b #a9a292 #d0c8b4 #ece4d0',
 'metal': '#363a3f #585e65 #858c94 #bcc2c6', 'pas': '#46211a #733824 #a05634 #c98552', 'ahsap': '#3b281b #64462e #8d6b47 #b79468',
 'beton': '#46443f #6a6760 #928e85 #b8b3a8', 'zeytin': '#2c3221 #495233 #6a7548 #939e66', 'cam': '#2f4a46 #4f746c #7fa59a #c3dcd2',
 'zombi': '#36452b #55693f #7a8f55 #a3b478',
 'kirmizi': '#3a0e11 #6c1c1c #a03028 #cf6148', 'altin': '#4f3812 #8a641f #c79a32 #ecd070', 'turuncu': '#5e2a14 #98481d #cc7430 #eaa65a',
 'yaprak': '#22381c #3c602a #5f8c3a #92b858', 'et': '#561a1e #8f2f30 #c0504a #e49684', 'ten': '#6b432e #9c6a48 #cc9870 #ebc6a0',
 'kahve': '#2c1a12 #4d2f1e #744a2f #a0704a', 'siyah': '#1f1f23 #2f3036 #474a52 #6d727b', 'balik': '#2b3a4a #4c6478 #8199a8 #c6d3d6',
 'mor': '#2e2a48 #4c4672 #7a739e #b0aac8', 'camgobegi': '#1d4550 #2f6c78 #559aa2 #9accc8', 'bez': '#5b513f #8a7d62 #b5a684 #dacdac'}.items()}
OUT = H('#1f1a17'); LIT = H('#3b302a')
Y, X = np.mgrid[0:N, 0:N].astype(float); X += .5; Y += .5

# ---- maskeler
def P(*p):
    p = list(p[0]) if len(p) == 1 else list(p); m = np.zeros((N, N), bool); j = len(p) - 1
    for i in range(len(p)):
        (xi, yi), (xj, yj) = p[i], p[j]
        if yi != yj: m ^= ((yi > Y) != (yj > Y)) & (X < (xj - xi) * (Y - yi) / (yj - yi) + xi)
        j = i
    return m
def E(cx, cy, rx, ry, a=0):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); u = (X-cx)*c + (Y-cy)*s; v = -(X-cx)*s + (Y-cy)*c
    return (u/rx)**2 + (v/ry)**2 <= 1
def K(x0, y0, x1, y1, r0, r1=None):
    r1 = r0 if r1 is None else r1; dx, dy = x1-x0, y1-y0; t = np.clip(((X-x0)*dx+(Y-y0)*dy)/max(dx*dx+dy*dy, 1e-6), 0, 1)
    return np.hypot(X-x0-t*dx, Y-y0-t*dy) <= r0+(r1-r0)*t
def Q(x, y, w, h): return (X > x) & (X < x+w) & (Y > y) & (Y < y+h)
def D(cx, cy, w, h, a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); u = (X-cx)*c + (Y-cy)*s; v = -(X-cx)*s + (Y-cy)*c
    return (abs(u) <= w/2) & (abs(v) <= h/2)
def egri(pts, n=40):
    """Catmull-Rom noktaları"""
    p = [pts[0]] + list(pts) + [pts[-1]]; o = []
    for i in range(1, len(p)-2):
        a, b, c, d = map(np.array, (p[i-1], p[i], p[i+1], p[i+2]))
        for k in range(n):
            t = k/n; o.append(tuple(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3)))
    return o + [pts[-1]]
def S(pts, r, r1=None):
    """eğri boyunca şerit"""
    e = egri(pts); m = np.zeros((N, N), bool); r1 = r if r1 is None else r1
    for i, (x, y) in enumerate(e): m |= np.hypot(X-x, Y-y) <= r+(r1-r)*i/len(e)
    return m
def halka(cx, cy, r, ic, ry=None): return E(cx, cy, r, ry or r) & ~E(cx, cy, ic, (ry or r)*ic/r)

class Ikon:
    def __init__(s): s.c = np.zeros((N, N, 4), np.uint8)
    def par(s, m, ramp, r=3., kat=0., doku=None, cizgi=True, taban=1.55, gucu=1.9):
        """m maske, r yuvarlaklık yarıçapı (0 düz), kat ton kaydırma, doku(x,y,ton)->ton"""
        ramp = R[ramp] if isinstance(ramp, str) else ramp
        pd = np.pad(m, 2); d = edt(pd); g = np.gradient(np.minimum(d, max(r, .01)) if r else d*0); gy, gx = g[0][2:-2, 2:-2], g[1][2:-2, 2:-2]; d = d[2:-2, 2:-2]
        t = np.clip((d-.5)/r, 0, 1) if r else np.ones((N, N)); e = np.sqrt(np.clip(1-t*t, 0, 1)); L = np.maximum(np.hypot(gx, gy), 1e-6)
        nx, ny = -gx/L*e, -gy/L*e                      # yüzey yönü
        ton = taban + kat + gucu*(-.58*nx - .70*ny) * (1 if r else 0)
        if doku is not None: ton = doku(X, Y, ton)
        k = np.clip(np.floor(ton+.5), 0, 3).astype(int)
        if cizgi: s.cizgi(m)
        s.c[m] = np.concatenate([np.array(ramp, np.uint8)[k], np.full((N, N, 1), 255, np.uint8)], 2)[m]; return s
    def cizgi(s, m, renk=OUT):
        """parçayı alttakilerden ayıran 1 px çizgi"""
        p = np.pad(m, 1); q = (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]) & ~m
        s.c[q & (s.c[..., 3] > 0)] = (*renk, 255); return s
    def nok(s, renk, *pts):
        renk = s._r(renk)
        for x, y in pts:
            if 0 <= x < N and 0 <= y < N: s.c[y, x] = (*renk, 255)
        return s
    def _r(s, r): return H(r) if isinstance(r, str) and r[0] == '#' else (R[r[0]][r[1]] if not isinstance(r[0], int) else r)
    def yol(s, renk, *pts, ustune=False):
        for (a, b), (c, d) in zip(pts, pts[1:]):
            n = int(max(abs(c-a), abs(d-b), 1))
            for i in range(n+1):
                x, y = int(round(a+(c-a)*i/n)), int(round(b+(d-b)*i/n))
                if 0 <= x < N and 0 <= y < N and (not ustune or s.c[y, x, 3]): s.c[y, x] = (*s._r(renk), 255)
        return s
    def kes(s, m): s.c[m] = 0; return s
    def bas(s, o, dx=0, dy=0, cizgi=True):
        """başka ikonu üstüne bas"""
        q = np.zeros_like(s.c); x0, y0 = max(dx, 0), max(dy, 0); x1, y1 = min(N, N+dx), min(N, N+dy)
        q[y0:y1, x0:x1] = o.c[y0-dy:y1-dy, x0-dx:x1-dx]; m = q[..., 3] > 0
        if cizgi: s.cizgi(m)
        s.c[m] = q[m]; return s
    def bitir(s, golge=True):
        a = s.c[..., 3] > 0; p = np.pad(a, 1); c = s.c.copy()
        ust = p[2:, 1:-1] | p[1:-1, 2:]; alt = p[:-2, 1:-1] | p[1:-1, :-2]           # altında / sağında dolu = ışık tarafı
        q = (ust | alt) & ~a; c[q] = (*OUT, 255); c[q & ust & ~alt] = (*LIT, 255)
        if golge:
            ys, xs = np.where(c[..., 3] > 0); g = E((xs.min()+xs.max()+1)/2, min(ys.max()+.6, 30.4), max((xs.max()-xs.min())/2*.86, 3), 1.5) & (c[..., 3] == 0); c[g] = (*OUT, 112)
        s.c = c; return s
    def png(s, yol, kat=3): Image.fromarray(s.c).resize((N*kat, N*kat), 0).save(yol)

def damar(yon=(1, 0), ad=4., gu=.55, eg=0.):
    """ahşap damarı"""
    def f(x, y, t):
        u = x*yon[0]+y*yon[1]; v = -x*yon[1]+y*yon[0]
        return t + gu*np.where((np.floor(v*1.0)+np.floor(u/ad+np.floor(v)*.37)) % 3 < 1, -1, 0)
    return f
def leke(tohum=1, oran=.12, gu=-1.):
    rg = np.random.RandomState(tohum).rand(N, N)
    return lambda x, y, t: t+np.where(rg < oran, gu, 0)
def dizi(*f):
    def g(x, y, t):
        for q in f: t = q(x, y, t)
        return t
    return g
IK = {}
def ikon(*ad, golge=True):
    def w(f):
        for a in ad: IK[a] = (f, golge)
        return f
    return w
def uret(adlar, out='/tmp/ik'):
    os.makedirs(out, exist_ok=True); r = []
    for a in adlar:
        f, g = IK[a]; o = f(a) if f.__code__.co_argcount else f(); o.bitir(g); p = '%s/%s.png' % (out, a); o.png(p); r.append(p)
    return r

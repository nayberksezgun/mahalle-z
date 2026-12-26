"""Elde tutulan alet resimleri (varliklar/aletler/<ad>.png + spec.json): uç yukarıda, sap aşağıda, silahlarda kabza sağda. IKON_N=64 ile çalışır."""
import os, sys, json; os.environ['IKON_N'] = '64'
from ikon_lib import *
A = {}
def alet(ad, uz, z0, sapx):
    def w(f): A[ad] = (f, uz, z0, sapx); return f
    return w
dk = damar((0, 1), 7, .8)
def sar(s, x, y0, y1, r, ramp='bez'): s.par(K(x, y0, x, y1, r), ramp, r, .2, lambda x, y, t: t+np.where(np.floor(y+x*.4) % 3 < 1, -1, 0), cizgi=False)
@alet('sopa', .9, .1, 32)
def sopa():
    s = Ikon(); s.par(P(egri([(28, 6), (26.6, 14), (27.4, 28), (29, 42), (29.6, 58), (34.4, 58), (35, 42), (37, 28), (38, 14), (36, 6), (32, 4.6), (28, 6)])), 'ahsap', 5, .15, dizi(dk, leke(1, .05, -1))); s.par(E(32, 6, 3.6, 1.6), 'ip', 1, .5, cizgi=False); s.par(E(34.4, 20, 1.6, 2.2), 'kahve', 1, .2, cizgi=False); s.par(K(37, 24, 40.4, 21, 1), 'ahsap', 1, .3); sar(s, 32, 46, 57, 2.7); return s
@alet('yanginBalta', .84, .1, 34)
def yb():
    s = Ikon(); s.par(K(34, 5, 34, 58, 2.1), 'altin', 2.2, .1, dk); sar(s, 34, 47, 57, 2.7, 'siyah'); s.par(P(egri([(37, 8), (30, 8), (22, 4), (18, 8), (17, 14), (18.4, 20), (22, 24), (30, 17.6), (37, 18), (37, 8)], 12)), 'kirmizi', 3, .25, leke(2, .06, -1)); s.par(P(egri([(22, 4), (18, 8), (17, 14), (18.4, 20), (22, 24), (20.6, 14), (22, 4)], 12)), 'metal', 1.2, .8, cizgi=False)
    s.par(P((37, 9.6), (47, 13), (37, 16.4)), 'metal', 1.6, .2); s.nok(('metal', 2), (27, 9), (28, 12), (26, 15)); s.nok(('metal', 3), (34, 12), (34, 13)); return s
@alet('balyoz', .84, .1, 32)
def by():
    s = Ikon(); s.par(K(32, 6, 32, 58, 2.1), 'ahsap', 2.2, .2, dk); sar(s, 32, 46, 57, 2.7, 'kirmizi'); s.par(Q(20, 6, 24, 12), 'metal', 3, -.05, leke(3, .07, -1)); s.par(Q(18, 5, 4.4, 14), 'metal', 1.4, .5); s.par(Q(41.6, 5, 4.4, 14), 'metal', 1.4, 0); s.par(Q(29.4, 4.6, 5.2, 14.8), 'metal', 1.4, -.5); s.nok(('pas', 2), (25, 9), (26, 9), (38, 14), (39, 14), (39, 15), (24, 15)); return s
@alet('ocakBalyoz', 1.02, .16, 32)
def oby():
    s = Ikon(); s.par(K(32, 6, 32, 58, 2.4), 'siyah', 2.4, .35); sar(s, 32, 45, 57, 3, 'kahve'); s.par(E(32, 59, 3, 1.8), 'metal', 1.4, .3); s.par(Q(15, 4, 34, 17), 'metal', 3.4, -.25, leke(43, .07, -1)); s.par(Q(12.6, 3, 5, 19), 'metal', 1.6, .45); s.par(Q(46.4, 3, 5, 19), 'metal', 1.6, -.05); s.par(Q(29, 2.6, 6, 19.8), 'altin', 1.4, .1)
    s.par(S([(20, 12), (23, 9.6), (25, 13.6), (28, 11)], .7), 'kirmizi', .5, .9, cizgi=False); s.par(S([(36, 11), (39, 14), (41, 10), (44, 12.6)], .7), 'kirmizi', .5, .9, cizgi=False); s.nok(('altin', 3), (22, 10), (25, 13), (39, 13), (41, 10)); return s
@alet('cop', .88, .1, 32)
def cop():
    s = Ikon(); s.par(K(32, 7, 32, 57, 2.4), 'siyah', 2.4, .5); s.par(K(32, 5.4, 32, 7.4, 2.7), 'metal', 2.4, .3); sar(s, 32, 45, 56, 2.9, 'kahve'); s.par(Q(28, 41, 8, 3), 'altin', 1.6, .2); s.par(E(32, 58, 3.2, 1.8), 'altin', 1.6, .2); s.par(S([(35, 46), (38.4, 50), (37, 56), (33, 58)], .7), 'kahve', .7, .5); s.nok(('siyah', 3), (31, 14), (31, 15), (31, 16), (31, 24), (31, 25)); return s
@alet('corap', .62, .1, 32)
def corap():
    s = Ikon(); s.par(S([(32, 58), (32, 44), (32, 26)], 2, 2.6), 'bez', 2, .2, lambda x, y, t: t+np.where(np.floor(y+x*.5) % 4 < 1, -1, 0)); s.par(P(egri([(28, 27), (24, 18), (26, 9), (33, 6), (40, 10), (40, 19), (36, 27), (28, 27)])), 'bez', 6, .3, lambda x, y, t: t+np.where(np.floor(x+y) % 7 < 2, -.8, 0)); s.par(E(32, 28, 3.6, 2.4), 'kirmizi', 2, .4); s.par(E(35, 12, 2.6, 2.2), 'beton', 1.8, .4); s.nok(('kirmizi', 1), (38, 18), (39, 17)); return s
@alet('topuz', .72, .1, 32)
def topuz():
    s = Ikon(); s.par(K(32, 20, 32, 58, 2.1), 'ahsap', 2.2, .2, dk); sar(s, 32, 46, 57, 2.7); s.par(Q(23.6, 7, 16.8, 17), 'metal', 6, .1); s.par(Q(23.6, 11, 16.8, 9), 'kirmizi', 6, .2, cizgi=False); [s.par(E(x, 6, 2.8, 2.2), 'beton', 2, .5) for x in (27, 32, 37)]; s.par(Q(23, 22, 18, 2.4), 'ip', 1.2, .4); s.nok(('metal', 0), (28, 14), (35, 17), (31, 12)); return s
@alet('kiymik', .5, .1, 32)
def kiymik():
    s = Ikon(); s.par(P((28, 38), (27, 24), (29, 12), (35.6, 3), (36, 20), (35, 38)), 'metal', 2, .1, leke(6, .1, -1)); s.par(P((35.6, 3), (36, 20), (35, 38), (33, 38), (33.4, 18)), 'metal', 0, 1.2, cizgi=False); sar(s, 32, 39, 57, 3.6); s.par(S([(35, 52), (39, 54), (38, 59)], 1), 'bez', 1, .4); s.nok(('pas', 2), (30, 26), (30, 27), (31, 18), (32, 31), (31, 33)); return s
@alet('sapan', .42, .1, 32)
def sapan():
    s = Ikon(); s.par(K(32, 36, 32, 59, 3), 'ahsap', 3, .2, dk); s.par(S([(32, 38), (25, 30), (21, 12)], 2.9, 2.4), 'ahsap', 2.6, .3, dk); s.par(S([(32, 38), (39, 30), (43, 12)], 2.9, 2.4), 'ahsap', 2.6, 0, dk); sar(s, 32, 44, 57, 3.7); s.par(S([(21, 13), (26, 22), (31, 28)], 1), 'kirmizi', 1, .6); s.par(S([(43, 13), (38, 22), (33, 28)], 1), 'kirmizi', 1, .3); s.par(E(32, 28, 5, 3), 'kahve', 2, .5); s.par(E(32, 26.6, 3, 2.8), 'beton', 2.2, .4); return s
@alet('tirpan', 1.35, .35, 30)
def tirpan():
    s = Ikon(); s.par(S([(30, 60), (29, 42), (31, 24), (30, 6)], 1.6), 'ahsap', 1.6, .2, dk); s.par(K(30, 36, 35, 37, 1.1), 'ahsap', 1.1, .4); sar(s, 30, 50, 59, 2.1); s.par(P(egri([(28, 9), (32, 4), (40, 4), (50, 9), (57, 19), (48, 14), (39, 11), (31, 12), (28, 9)], 12)), 'metal', 1.8, .1, leke(7, .06, -1)); s.par(P(egri([(57, 19), (48, 14), (39, 11), (33, 11.6), (39, 9.6), (49, 12.4), (57, 19)], 12)), 'metal', 0, 1.1, cizgi=False); sar(s, 30, 6, 12, 2.3); s.nok(('pas', 2), (42, 6), (43, 7), (36, 6)); return s
@alet('ag', .6, .08, 32)
def ag():
    s = Ikon(); m = P(egri([(32, 6), (26, 18), (20, 36), (18, 52), (26, 58), (38, 58), (46, 52), (44, 36), (38, 18), (32, 6)], 12)); a = np.arctan2(X-32, Y-2); r = np.hypot(X-32, Y-2); g = m & ((np.abs(((a*11) % 1)-.5) > .30) | (np.abs(((r/6) % 1)-.5) > .32)); s.par(g, 'ip', 0, .4, cizgi=False); s.par(E(32, 7, 3.2, 2.6), 'ip', 2, .5); [s.par(E(x, y, 2.4, 2.2), 'siyah', 1.8, .8) for x, y in ((19, 53), (26, 58), (32, 59), (38, 58), (45, 53))]; s.c = s.c[::-1]; return s
@alet('satir', .55, .1, 30)
def satir():
    s = Ikon(); s.par(P((28, 38), (28, 6), (44, 6), (46, 9), (46, 36), (32, 38)), 'metal', 1.8, .1, leke(8, .05, -1)); s.par(P((41, 6), (44, 6), (46, 9), (46, 36), (42.4, 36.6)), 'metal', 0, 1.2, cizgi=False); s.kes(E(32, 10, 1.7, 1.7)); s.par(K(30, 41, 30, 58, 2.6), 'ahsap', 2.6, .2, dk); s.nok(('ip', 3), (30, 45), (30, 52)); s.nok(('kirmizi', 2), (44, 18), (43, 19), (44, 20), (42, 19), (43, 27)); return s
@alet('kalkan', .74, .37, 32)
def kalkan():
    s = Ikon(); s.par(E(32, 32, 28, 28), 'metal', 5, 0, leke(9, .04, -1)); s.par(halka(32, 32, 22, 20.6), 'metal', 0, -.7, cizgi=False); s.par(E(32, 32, 8, 8), 'kirmizi', 5, .3); s.par(E(32, 32, 3.4, 3.4), 'metal', 2.6, .6); [s.par(E(32+24.6*math.cos(a), 32+24.6*math.sin(a), 1.4, 1.4), 'metal', 1, .9, cizgi=False) for a in np.arange(.3, 6.2, 1.047)]
    s.yol(('metal', 0), (44, 16), (50, 24)); s.yol(('metal', 0), (46, 16), (52, 23)); s.yol(('metal', 0), (14, 38), (20, 46)); s.par(E(18, 45, 3, 2), 'pas', 0, .3, cizgi=False); s.nok(('kirmizi', 1), (18, 22), (19, 22), (19, 23), (20, 24), (17, 24)); return s
@alet('civiAtar', .72, .22, 34)
def dikis():
    """dikiş makinesi gövdesi: namlu yukarı, volan arkada, kabza sağda"""
    s = Ikon(); s.par(P((37, 36), (37, 43), (47, 49), (49, 42)), 'ahsap', 2.4, .3, damar((1, .3), 5, .8)); s.par(Q(34, 14, 4, 42), 'ahsap', 1.6, .3, dk)
    s.par(P(egri([(34, 54), (24, 54), (21, 50), (22, 42), (23, 30), (22, 20), (25, 15), (30, 15), (31, 20), (30, 32), (34, 36), (34, 54)], 12)), 'siyah', 4, .5); s.yol(('altin', 2), (25, 22), (26, 34), (25, 46)); s.yol(('altin', 2), (28, 46), (31, 50)); s.nok(('altin', 3), (27, 28), (24, 28), (25, 40))
    s.par(Q(25.6, 6, 4.4, 10), 'metal', 1.6, .4); s.par(P((25.6, 6.4), (27.8, 2), (30, 6.4)), 'metal', 0, .9); s.par(E(27, 56, 6.6, 4.4), 'metal', 2, .2); s.par(E(27, 56, 2.6, 1.8), 'siyah', 1, .4); s.par(K(20, 56, 16, 52, 1.2), 'ahsap', 1.2, .7); s.par(Q(17, 34, 5, 6), 'kirmizi', 2, .4); s.par(Q(16, 33, 7, 1.6) | Q(16, 39.6, 7, 1.6), 'ahsap', .8, .6); return s
@alet('alevAtar', .8, .16, 32)
def koruk():
    s = Ikon(); s.par(K(25, 46, 21, 59, 2), 'ahsap', 2, .4); s.par(K(39, 46, 43, 59, 2), 'ahsap', 2, .1); s.par(P(egri([(32, 50), (22, 45), (20, 34), (28, 20), (36, 20), (44, 34), (42, 45), (32, 50)], 12)), 'pas', 5, .1, lambda x, y, t: t+np.where(np.floor(y*.7) % 3 < 1, -1.2, .2))
    s.par(P(egri([(26, 47), (20, 44), (18.6, 34), (28, 19.6), (27, 33), (26, 47)], 12)), 'ahsap', 2, .6); s.par(P(egri([(38, 47), (44, 44), (45.4, 34), (36, 19.6), (37, 33), (38, 47)], 12)), 'ahsap', 2, 0); s.par(P((28.6, 20.6), (30, 8), (34, 8), (35.4, 20.6)), 'metal', 2, .2); s.par(Q(29, 5.4, 6, 3), 'pas', 1.4, .4); [s.nok(('altin', 3), p) for p in ((23, 32), (23, 40), (41, 32), (41, 40))]; s.nok(('turuncu', 3), (31, 4), (32, 4), (33, 4)); s.nok(('turuncu', 2), (32, 3)); return s
@alet('nester', .46, .1, 32)
def nester():
    s = Ikon(); s.par(K(32, 24, 32, 58, 2), 'metal', 2, .2); sar(s, 32, 42, 57, 2.9); s.par(P(egri([(30, 26), (28.6, 16), (31, 7), (36.4, 3), (36, 16), (34.6, 26), (30, 26)], 12)), 'metal', 1.6, .8); s.par(P((36.4, 3), (36, 16), (34.6, 26), (33.4, 24), (34, 12)), 'krem', 0, .6, cizgi=False); s.nok(('metal', 0), (32, 30), (32, 34), (32, 38)); return s
@alet('sungu', 1.5, .5, 32)
def sungu():
    s = Ikon(); s.par(P((29, 60), (38.6, 60), (37, 48), (34.4, 42), (34.4, 20), (30.4, 20), (30.4, 42)), 'ahsap', 2, .2, dk); s.par(K(31, 12, 31, 44, 1), 'siyah', 1, .7); s.par(Q(34, 42, 2.4, 4), 'siyah', 1, .4); s.par(P((29.6, 14), (31.4, 2), (33, 14)), 'metal', 1, .8); s.par(Q(29.4, 14, 5, 2), 'siyah', 1, .5); sar(s, 32.4, 27, 31, 2.7); return s
@alet('zipkin', 1.55, .62, 32)
def zipkin():
    """dalgıç zıpkını: üç çatal, kancalı uç, pirinç bilezik, ip sarılı kabza"""
    s = Ikon(); s.par(K(32, 20, 32, 61, 1.5), 'ahsap', 1.5, .2, dk); sar(s, 32, 36, 46, 2.1); s.par(E(32, 61, 1.9, 1.6), 'altin', 1.4, .4)
    s.par(P((31, 18), (31, 5), (32, 1.6), (33.2, 5), (33.2, 18)), 'metal', 1, .8)
    for k in (-1, 1):
        s.par(S([(32, 18), (32+k*4.6, 16), (32+k*4.8, 10), (32+k*4.6, 5)], 1), 'metal', 1, .5); s.par(P((32+k*3.2, 7), (32+k*4.8, 2.4), (32+k*5.8, 7)), 'metal', .8, .9)
    s.par(Q(29.4, 17, 5.4, 4), 'altin', 1.4, .4); s.nok(('pas', 2), (32, 12), (28, 13), (36, 9)); s.par(S([(34, 40), (37.6, 44), (36.6, 50)], .8), 'kirmizi', .8, .6); return s
def arbalet(tur):
    """gövde (yandan, kabza sağda) ve yay (üstten); ikisi aynı tuvalde, aynı satırlarda. tur 1 dal, 2 makaslı, 3 dişli"""
    g = Ikon()
    if tur == 3: g.par(Q(30, 11, 4.6, 30), 'metal', 2.2, .1, leke(11, .08, -1)); g.par(P((30, 38), (34.6, 38), (37, 46), (39.6, 60), (31, 60), (30, 44)), 'ahsap', 2.4, .2, dk); g.par(Q(29.4, 38, 6, 2.4), 'kirmizi', 1, .4)
    elif tur == 2: g.par(P((30, 12), (34, 12), (34.4, 38), (37, 46), (39.6, 60), (31, 60), (30, 44)), 'ahsap', 2.4, .2, dk); g.par(Q(30.4, 58, 9.4, 2.4), 'siyah', 1, .7)
    else: g.par(P((30, 12), (34, 12), (34.4, 40), (35.6, 60), (31, 60), (30, 44)), 'ahsap', 2.4, 0, dizi(damar((0, 1), 4, 1), leke(12, .06, -1))); g.par(Q(30.4, 48, 5.4, 11), 'bez', 2, .3, lambda x, y, t: t+np.where(np.floor(y) % 3 < 1, -1, 0))
    g.par(P((34, 36), (43, 40), (42, 44.4), (34.6, 41)), 'ahsap', 1.8, .1)
    if tur > 1: g.par(halka(38, 34, 3, 1.9), 'metal', .8, .1)
    if tur == 3:
        m = halka(37, 26, 4.4, 1.6)
        for a in range(0, 360, 60): m |= D(37+4.6*math.cos(math.radians(a)), 26+4.6*math.sin(math.radians(a)), 2.4, 2.2, a)
        g.par(m, 'altin', 1.6, .3)
    g.par(Q(29.4, 13, 5.6, 5), 'bez' if tur == 1 else 'ip' if tur == 2 else 'metal', 1.6, .4, lambda x, y, t: t+np.where(np.floor(y) % 2 < 1, -1, 0))
    g.par(Q(28, 9, 1.8, 25), 'ip', .8, .8); g.par(P((28.9, 4), (31.2, 9.6), (26.6, 9.6)), 'beton' if tur == 1 else 'metal', 1, .8); g.par(Q(27.6, 31, 2.6, 3.6), 'krem' if tur == 1 else 'kirmizi', 0, .7)
    y = Ikon(); r = {1: 'ip', 2: 'metal', 3: 'pas'}[tur]; e = {1: 13.6, 2: 14.6, 3: 15.6}[tur]
    for k in (-1, 1): y.par(S([(32, 14), (32+k*8, 15), (32+k*e, 20.6)], {1: 2, 2: 1.9, 3: 2.4}[tur], 1.2), r, 1.9, .4 if k < 0 else .1, damar((1, 0), 3, .6) if tur == 1 else None)
    for k in (-1, 1): y.yol(('krem', 2), (31 if k < 0 else 32, 34), (int(32+k*(e-.6)), 21)); y.yol(('krem', 1), (31 if k < 0 else 32, 35), (int(32+k*(e-.6)), 22))
    y.par(Q(29.6, 11.6, 4.8, 5.4), 'bez' if tur == 1 else 'ip' if tur == 2 else 'metal', 1.6, .4); return g, y
def yorgun(c):
    q = c[..., :3].astype(float); g = q.mean(2, keepdims=True); return np.concatenate([np.clip((g+(q-g)*.72)*.84, 0, 255).astype(np.uint8), c[..., 3:]], 2)
@alet('yaba', 1.6, .5, 32)
def yaba():
    s = Ikon(); s.par(K(32, 18, 32, 60, 1.1), 'ahsap', 1.2, .3, dk); s.par(K(26, 17, 38, 17, 1.1), 'metal', 1.2, .2)
    for x in (26, 32, 38): s.par(K(x, 17, x, 3, 1.05, .5), 'metal', 1, .5)
    s.par(K(32, 18, 32, 22, 1.7), 'pas', 1.4, .3); return s
@alet('nacak', .56, .1, 32)
def nacak():
    s = Ikon(); s.par(K(32, 6, 32, 58, 2.6), 'ahsap', 2.6, .3, dk); s.par(P(egri([(36, 6), (28, 7), (18, 3), (13, 9), (13, 19), (17, 25), (28, 19), (36, 20), (36, 6)], 12)), 'metal', 3, .15, leke(17, .06, -1)); s.par(S([(13.6, 8), (13, 14), (15, 22)], .9), 'metal', .8, 1, cizgi=False); sar(s, 32, 44, 56, 3, 'kirmizi'); return s
@alet('bola', .5, .05, 32)
def bola():
    s = Ikon(); s.par(S([(32, 58), (31, 40), (24, 22)], 1.6), 'ip', 1.4, .4); s.par(S([(32, 58), (33, 38), (40, 16)], 1.6), 'ip', 1.4, .4)
    for x, y, r in ((23, 16, 8), (41, 11, 7.6)): s.par(E(x, y, r, r), 'beton', r*.8, .3, leke(int(x), .1, -1)); s.par(S([(x-r*.8, y+1), (x, y-2), (x+r*.8, y+1)], 1.3), 'ip', 1.2, .4)
    s.par(E(32, 57, 3.4, 3), 'ip', 2.4, .6); return s
@alet('kanca', .5, .05, 32)
def kanca():
    s = Ikon(); s.par(halka(32, 44, 12, 7, 14), 'ip', 3, .4, lambda x, y, t: t+np.where(np.floor(x+y) % 4 < 1, -1, 0)); s.par(K(32, 31, 32, 12, 2.4), 'metal', 2.2, .3)
    for p in ([(32, 12), (42, 9), (45, 20)], [(32, 12), (22, 9), (19, 20)]): s.par(S(p, 2.2, 1), 'metal', 2, .5)
    s.par(E(32, 32, 3, 3), 'pas', 2, .3); return s
if __name__ == '__main__':
    D0 = '/home/claude/mahalle-z/godot-proje/varliklar/aletler/'; sp = json.load(open(D0+'spec.json'))
    for ad, (f, uz, z0, sx) in A.items():
        s = f(); c = s.c
        if ad == 'yanginBalta': c = c[:, ::-1]; sx = 64-sx
        q = c[..., :3].astype(float); g = q.mean(2, keepdims=True); rg = np.random.RandomState(5).uniform(.93, 1.05, (64, 64, 1)); c = np.concatenate([np.clip((g+(q-g)*.72)*.84*rg, 0, 255).astype(np.uint8), c[..., 3:]], 2)   # diğer aletler gibi yorgun renk
        ys, xs = np.where(c[..., 3] > 0); y0, y1, x0, x1 = ys.min(), ys.max()+1, xs.min(), xs.max()+1; Image.fromarray(c[y0:y1, x0:x1]).save(D0+ad+'.png'); sp[ad] = {'len': uz, 'z0': z0, 'gx': (sx-x0)/(x1-x0), 'w': int(x1-x0), 'h': int(y1-y0)}
    sp['kalkan']['don'] = .16
    sp['alevAtar']['yat'] = sp['sapan']['yat'] = 1      # yukarıdan bakınca yüzü görünsün
    for tur, ad0 in ((1, 'zipkinAtici'), (2, 'arbalet2'), (3, 'arbalet3')):
        g, y = (yorgun(q.c) for q in arbalet(tur)); ys = np.where((g[..., 3] > 0).any(1))[0]; y0, y1 = ys.min(), ys.max()+1; B = {}
        for ad, c in ((ad0, g), (ad0+'_yay', y)):
            xs = np.where((c[..., 3] > 0).any(0))[0]; x0, x1 = xs.min(), xs.max()+1; Image.fromarray(c[y0:y1, x0:x1]).save(D0+ad+'.png'); B[ad] = (x0, x1)
        b, v = B[ad0], B[ad0+'_yay']; sp[ad0] = {'len': .92, 'z0': .25, 'gx': float((33-b[0])/(b[1]-b[0])), 'yay': float((32-v[0])/(v[1]-v[0])), 'w': int(b[1]-b[0]), 'h': int(y1-y0)}
    # yere serilen ağ
    r = np.hypot(X-32, Y-32); a = np.arctan2(Y-32, X-32); q = Ikon(); rr = 28+1.6*np.sin(a*9)
    q.par((r < rr) & ((np.abs(((a*20/6.283) % 1)-.5) > .5-1.1/np.maximum(r, 5)*3.2/2) | (np.abs(((r/6.4) % 1)-.5) > .36)), 'ip', 0, .5, leke(13, .2, -1), cizgi=False)
    for t in np.arange(0, 6.2, 6.283/9): q.par(E(32+28.6*math.cos(t), 32+28.6*math.sin(t), 2.2, 2.2), 'siyah', 1.8, .8)
    Image.fromarray(q.c).save(D0+'ag_yer.png')
    json.dump(sp, open(D0+'spec.json', 'w'))

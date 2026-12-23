from ikon_lib import *
@ikon('sarjor')
def sarj():
    s = Ikon(); g = P((9, 9), (19, 7.4), (24, 26), (13.4, 28.6)); s.par(g, 'siyah', 2, .5); s.par(P((13.4, 28.6), (12.6, 26), (24, 23.4), (25.4, 26.4), (24, 28.4)), 'metal', 1.2, .2)
    for i in range(4): x, y = 14.6+i*1.1, 12.4+i*3.6; s.par(E(x, y, 1.7, 1.1), 'altin', .8, .8, cizgi=False)
    s.par(P((9, 9), (8.6, 7), (18.4, 5.4), (19, 7.6)), 'metal', 1, .6); s.par(K(11, 5.6, 19, 4.2, 1.8), 'altin', 1.6, .5); s.par(E(20, 4, 2.4, 1.7, -10), 'pas', 1.4, .7); s.yol(('metal', 3), (10, 12), (13, 24), ustune=True); return s
@ikon('kumas')
def kum():
    s = Ikon(); dk = lambda x, y, t: t+np.where((np.floor(x) % 6 < 1) | (np.floor(y+x*.12) % 5 < 1), .9, 0)
    for i, (y, r) in enumerate(((21, 'zeytin'), (15.4, 'pas'), (9.6, 'zeytin'))):
        s.par(P(egri([(5, y+1), (3.6, y+4), (5.4, y+7), (16, y+7.6), (27, y+6.4), (28, y+3), (26.6, y), (16, y+.4), (5, y+1)], 12)), r, 2.4, .3 if i != 1 else .2, None if i == 1 else dk)
        s.yol((r, 0), (9, int(y+4)), (26, int(y+3)), ustune=True)
    s.par(P((5, 10), (12, 5.6), (28, 7), (26.6, 11), (16, 12)), 'zeytin', 1.6, .8, dk)
    for x, y in ((5, 28), (7, 29), (10, 29)): s.nok(('zeytin', 3), (x, y))
    return s
@ikon('disli')
def dis():
    s = Ikon(); m = halka(16, 16, 10.4, 4.6)
    for a in range(0, 360, 45): m |= D(16+11*math.cos(math.radians(a)), 16+11*math.sin(math.radians(a)), 5.4, 5, a)
    s.par(m, 'altin', 2.4, .1, leke(51, .06, -1)); s.par(halka(16, 16, 7.6, 4.6), 'altin', 1.4, .5); [s.nok(('altin', 0), (int(16+6.6*math.cos(a)), int(16+6.6*math.sin(a)))) for a in (.8, 2.4, 3.9, 5.5)]; s.nok(('pas', 2), (22, 22), (23, 21), (9, 23), (10, 24), (24, 12)); return s
@ikon('mesale')
def mes():
    s = Ikon(); s.par(K(9, 28.6, 16, 14, 1.7, 2.1), 'ahsap', 1.8, .3, damar((.4, -.9), 5, .8)); s.par(K(15.4, 16.6, 17.4, 11.6, 3.5, 4), 'bez', 3, .2, lambda x, y, t: t+np.where(np.floor(x*.5-y) % 3 < 1, -1, 0)); s.nok(('kahve', 0), (15, 12), (18, 13), (19, 11))
    s.par(P(egri([(18, 13), (12.4, 11), (12, 6.6), (15, 4.6), (15.4, 1.4), (19.4, 0.8), (20, 4), (23.4, 6), (23, 10.6), (18, 13)])), 'turuncu', 2.4, .6); s.par(P(egri([(18, 12), (14.8, 9.6), (16, 6.4), (18.4, 4), (20, 7), (20.8, 10), (18, 12)])), 'altin', 2, 1, cizgi=False); s.nok(('krem', 3), (17, 9), (18, 9), (18, 10)); s.nok(('altin', 3), (9, 4), (26, 2), (25, 5)); return s

@ikon('levye')
def lev():
    s = Ikon(); s.par(S([(6, 27), (12, 20.6), (20, 12), (23, 8.4), (24, 5), (27, 4), (29.4, 6.4), (29, 10)], 1.8, 1.2), 'metal', 1.8, -.1); s.par(K(9, 23.8, 20.6, 11.4, 2), 'kirmizi', 2, .3, leke(52, .08, -1), cizgi=False); s.par(P((7.6, 23.6), (9.6, 26), (4.4, 30), (2.6, 28)), 'metal', 1, .5); s.nok('#1f1a17', (4, 28), (5, 27)); s.nok(('metal', 2), (12, 20), (16, 16), (17, 14)); return s

from silah import don, SAP
def ok(s, u0, u1, ramp='metal', tuy='kirmizi'):
    s.yol(('ip', 3), *[tuple(int(round(q)) for q in p) for p in don([(u0, 0), (u1-3, 0)])]); s.par(P(don([(u1-4, -2), (u1+1, 0), (u1-4, 2)])), ramp, 0, 1); 
    s.par(P(don([(u0, -1.8), (u0+3.4, -.6), (u0+3.4, .6), (u0, 1.8)])), tuy, 0, .8, cizgi=False)
def yay(s, r, u, bel, uc, kalin, doku=None):   # u: orta, uc: (geri, yan)
    for k in (-1, 1): s.par(S(don([(u, 0), (u-.6, k*uc[1]*.5), (u-uc[0], k*uc[1])]), kalin, kalin*.62), r, kalin, .35 if k < 0 else .1, doku)
def kiris(s, u, uc, ceki, renk=('krem', 3)):
    for k in (-1, 1): a, b = don([(u-uc[0], k*uc[1]), (ceki, 0)]); s.yol(renk, tuple(int(round(q-.5)) for q in a), tuple(int(round(q-.5)) for q in b))
@ikon('zipkin')
def arbalet_oku():
    s = Ikon()
    for d in (-6.4, 0, 6.4):
        a = don([(2+abs(d)*.3, d), (26, d)]); s.par(K(*a[0], *a[1], 1), 'ahsap', 1, .7); s.par(P(don([(25, d-2.6), (31.4, d), (25, d+2.6), (26, d)])), 'metal', 1, .7); s.par(P(don([(1, d-2.8), (7, d-1), (7, d+1), (1, d+2.8), (3, d)])), 'kirmizi', 0, .7)
    return s

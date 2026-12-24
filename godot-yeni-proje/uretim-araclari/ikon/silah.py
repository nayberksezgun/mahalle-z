from ikon_lib import *
SAP = dizi(damar((.7, -.7), 6, .7))
def sapla(s, x0, y0, x1, y1, r=1.7, ramp='ahsap', sargi='bez'):
    s.par(K(x0, y0, x1, y1, r), ramp, r, .3, SAP); L = math.hypot(x1-x0, y1-y0); ux, uy = (x1-x0)/L, (y1-y0)/L
    if sargi: s.par(K(x0+ux, y0+uy, x0+ux*6, y0+uy*6, r+.5), sargi, r, .3, lambda x, y, t: t+np.where(np.floor(x*ux+y*uy) % 3 < 1, -1, 0), cizgi=False)
def don(m45):   # (u: sap boyunca, v: dik) -> ekran; sap sol alttan sağ üste
    c = .7071; return [(4.5+u*c+v*c, 27.5-u*c+v*c) for u, v in m45]
@ikon('el')
def el():
    s = Ikon(); s.par(P(egri([(8, 29), (7.4, 21), (6, 15), (8, 9), (14, 7), (22, 7.6), (26, 11), (26, 18), (23, 22), (22, 29), (15, 29.6), (8, 29)])), 'ten', 4, .3)       # yumruk
    for i in range(4): s.par(P(egri([(7.6+i*4.6, 14), (7.4+i*4.6, 8.4+(i in (0, 3))*.8), (9.8+i*4.6, 6.4+(i in (0, 3))*.8), (12+i*4.6, 8.4+(i in (0, 3))*.8), (12+i*4.6, 14), (9.8+i*4.6, 16), (7.6+i*4.6, 14)])), 'ten', 2.4, .55)
    s.par(P(egri([(7, 20), (8, 16.6), (15, 16.4), (20, 18), (19.6, 21.6), (13, 22), (8, 23), (7, 20)])), 'ten', 2.4, .5); s.nok(('kirmizi', 2), (10, 8), (19, 8), (20, 9), (15, 8)); s.par(Q(7.6, 25.6, 15, 4), 'bez', 2, .4, lambda x, y, t: t+np.where(np.floor(x-y) % 4 < 1, -1, 0)); return s
@ikon('cop')
def cop():
    s = Ikon(); s.par(K(5, 27, 27, 5, 2.3), 'siyah', 2.3, .4); s.par(K(5.4, 26.6, 11, 21, 2.7), 'kahve', 2.6, .3, lambda x, y, t: t+np.where(np.floor(x-y) % 3 < 1, -1, 0)); s.par(K(11.4, 20.6, 12.4, 19.6, 3), 'altin', 2.4, .3); s.par(K(26, 6, 27, 5, 2.6), 'metal', 2.4, .4)
    s.par(S([(5, 27), (2.6, 23), (6, 20), (9, 22)], .7), 'kahve', .7, .7); s.nok(('siyah', 3), (17, 13), (18, 12), (20, 10), (21, 9)); return s
@ikon('beysbol')
def bey():
    s = Ikon(); m = P(don([(2, -1.5), (12, -1.7), (22, -3.6), (29, -3.7), (31.6, -2), (31.6, 2), (29, 3.7), (22, 3.6), (12, 1.7), (2, 1.5)])); s.par(m, 'ip', 3.4, .3, damar((.7, -.7), 7, .6)); s.par(K(5, 27, 10, 22, 1.9), 'siyah', 1.8, .6, lambda x, y, t: t+np.where(np.floor(x-y) % 3 < 1, -1, 0)); s.par(E(4.8, 27.2, 2.5, 2.5), 'ip', 2, .4)
    s.par(P(don([(20, -3.2), (22, -3.6), (22, 3.6), (20, 3.2)])), 'kirmizi', 3, .4, cizgi=False); s.nok(('kirmizi', 1), (25, 9), (26, 9), (24, 10), (26, 7)); return s
@ikon('sopa')
def sopa():
    s = Ikon(); s.par(P(don([(0, -1.8), (10, -2), (20, -3.6), (27, -4.2), (31, -2.6), (31.4, 1.6), (28, 4), (21, 3.4), (12, 2.4), (0, 1.8)])), 'ahsap', 3.6, .15, dizi(damar((.7, -.7), 4, 1), leke(22, .05, -1))); s.par(E(20.5, 12.6, 1.9, 1.6, -45), 'kahve', 1, .3, cizgi=False); s.par(E(26.4, 6, 2.6, 2.4), 'ip', 1.2, .4); s.nok(('ip', 1), (26, 5), (27, 6)); s.par(K(20, 15, 23, 17.6, .9), 'ahsap', .9, .4); return s
@ikon('civili')
def civ():
    s = Ikon(); s.par(P(don([(0, -1.7), (10, -1.9), (20, -3.4), (28, -4), (31, -2.4), (31, 2.4), (28, 4), (20, 3.4), (10, 1.9), (0, 1.7)])), 'ahsap', 3.4, .15, damar((.7, -.7), 4, .9)); s.par(K(5, 27, 9.6, 22.4, 2.1), 'bez', 2, .4, lambda x, y, t: t+np.where(np.floor(x-y) % 3 < 1, -1, 0))
    for u, v in ((18, -1), (23, -1), (27.4, -1), (20, 1), (25, 1), (29, 1)):
        a, b = don([(u, v*2.6), (u+1, v*8)]); s.par(K(*a, *b, 1.05, .5), 'metal', 1, 1)
    s.nok(('kirmizi', 2), (25, 8), (24, 9), (26, 9), (23, 11)); s.nok(('kirmizi', 1), (25, 9), (24, 10)); return s
def balta(s, ramp, bas, agiz='metal', bagli=False):
    """bas: başlığın u,v çokgeni"""
    s.par(P(don(bas)), ramp, 2.4, .25, leke(23, .07, -1))
@ikon('tasBalta')
def tb():
    s = Ikon(); sapla(s, 4.5, 27.5, 25, 7, 1.7, 'ahsap', None); s.par(P(don([(18, -3), (20, -10.6), (25.4, -12), (28.6, -9), (28, -3), (28, 4), (24, 6.4), (19, 4)])), 'beton', 3, .3, leke(24, .12, -1)); s.yol(('beton', 3), (12, 7), (14, 3)); s.nok(('beton', 3), (11, 8), (13, 5))
    for d in (-1.6, 1.2): a, b = don([(20+d, -3.6), (26+d, 3.6)]); s.par(K(*a, *b, .9), 'ip', .9, .5)
    a, b = don([(26, -3.6), (20, 3.6)]); s.par(K(*a, *b, .9), 'ip', .9, .6); return s
def demir_balta(s, ramp):
    s.par(P(don([(20.4, 4.6), (27.4, 4.6), (27.4, -3), (31, -9), (30, -12), (24.6, -13), (18, -11.4), (17, -8.6), (20.6, -3)])), ramp, 2, .2, leke(25, .05, -1))
    s.par(P(don([(31, -9), (30, -12), (24.6, -13), (18, -11.4), (17, -8.6), (24, -10.4)])), 'metal', 1, 1, cizgi=False)
@ikon('demirBalta')
def db():
    s = Ikon(); sapla(s, 4.5, 27.5, 26.4, 5.6, 1.7); demir_balta(s, 'metal'); s.nok(('pas', 2), (23, 11), (24, 11), (20, 8), (21, 7)); return s
@ikon('yanginBalta')
def yb():
    s = Ikon(); sapla(s, 4.5, 27.5, 26.4, 5.6, 1.8, 'altin', 'siyah'); demir_balta(s, 'kirmizi'); s.par(P(don([(21.6, 4.6), (26.4, 4.6), (24.6, 9.6)])), 'kirmizi', 1.4, .3); s.nok(('metal', 2), (22, 9), (20, 8)); return s
def kazma(s, ramp, k):
    s.par(P(don([(20, -13.4), (25.4, -7), (28, 0), (25.4, 7), (20, 13.4), (20.6, 6), (22, 0), (20.6, -6)])), ramp, 2, .3, k); s.par(P(don([(20.6, -2.8), (29, -2.8), (29, 2.8), (20.6, 2.8)])), ramp, 1.6, 0)
@ikon('tasKazma')
def tk():
    s = Ikon(); sapla(s, 4.5, 27.5, 26, 6, 1.7, 'ahsap', None); s.par(P(don([(18.6, -13), (25, -8), (28.4, 0), (25, 8), (18.6, 13), (19.6, 5), (20.6, 0), (19.6, -5)])), 'beton', 2.6, .3, leke(26, .1, -1)); a, b = don([(20.4, -3), (28, 3)]); s.par(K(*a, *b, .9), 'ip', .9, .5); a, b = don([(28, -3), (20.4, 3)]); s.par(K(*a, *b, .9), 'ip', .9, .6); return s
@ikon('demirKazma')
def dk():
    s = Ikon(); sapla(s, 4.5, 27.5, 26, 6, 1.7); kazma(s, 'metal', leke(27, .06, -1)); s.nok(('pas', 2), (13, 6), (14, 6), (26, 18), (26, 17)); return s
@ikon('balyoz')
def bal():
    s = Ikon(); sapla(s, 4.5, 27.5, 24, 8, 1.8, 'ahsap', 'kirmizi'); a, b = don([(24.6, -9), (24.6, 9)]); s.par(P(don([(19.4, -9.4), (29.8, -9.4), (29.8, 9.4), (19.4, 9.4)])), 'metal', 2, .1, leke(28, .06, -1)); s.par(P(don([(19.4, 6), (29.8, 6), (29.8, 9.4), (19.4, 9.4)])), 'metal', 1, .4); s.par(P(don([(19.4, -9.4), (29.8, -9.4), (29.8, -6), (19.4, -6)])), 'metal', 1, .7); s.nok(('pas', 2), (22, 9), (21, 9), (23, 12)); return s
@ikon('ocakBalyoz')
def obal():
    s = Ikon(); sapla(s, 4, 28, 24, 8, 2.0, 'siyah', 'kahve'); s.par(P(don([(17.6, -11), (31, -11), (31, 11), (17.6, 11)])), 'metal', 2.4, -.1, leke(44, .06, -1)); s.par(P(don([(17.6, 7.6), (31, 7.6), (31, 11), (17.6, 11)])), 'metal', 1, .4); s.par(P(don([(17.6, -11), (31, -11), (31, -7.6), (17.6, -7.6)])), 'metal', 1, .7); s.par(P(don([(17.2, -2), (31.4, -2), (31.4, 2), (17.2, 2)])), 'altin', 1, .2)
    s.yol(('kirmizi', 3), (18, 5), (20, 6), (20, 8)); s.yol(('altin', 3), (19, 6), (20, 7)); s.yol(('kirmizi', 3), (25, 12), (27, 13), (26, 15)); s.nok(('altin', 3), (26, 13)); return s
@ikon('mizrak')
def miz():
    s = Ikon(); s.par(K(3.4, 28.6, 22, 10, 1.4), 'ahsap', 1.4, .4, SAP); s.par(P(don([(23, -3), (27, -4), (36, 0), (27, 4), (23, 3)])), 'beton', 2.2, .5); s.yol(('beton', 3), (22, 9), (28, 3)); a, b = don([(21, -1.6), (25, 1.6)]); s.par(K(*a, *b, 1.6), 'ip', 1.4, .4, lambda x, y, t: t+np.where(np.floor(x-y) % 2 < 1, -1, 0)); s.par(S([(19, 14), (18, 18), (20, 21)], .7), 'kirmizi', .7, .6); return s
@ikon('tabanca')
def tab():
    s = Ikon(); s.par(P((5, 15), (13, 15), (12, 27.4), (4, 27.4)), 'ahsap', 2, .2, lambda x, y, t: t+np.where((np.floor(x)+np.floor(y)) % 3 < 1, -1, 0)); s.par(halka(16, 18.4, 4, 2.7), 'metal', 1, .1); s.par(P((4, 13), (25, 13), (25, 17), (12, 17), (4, 17)), 'siyah', 1, .4); s.par(P((3, 7), (28.4, 7), (28.4, 13), (3, 13)), 'metal', 2, .15)
    for x in (5, 7, 9): s.yol(('metal', 0), (x, 9), (x, 11))
    s.par(Q(15, 8, 5, 2.4), 'siyah', 0, -1, cizgi=False); s.par(Q(26, 5.2, 1.8, 2.2), 'metal', 0, .4); s.par(Q(3.4, 5.4, 2.4, 2), 'metal', 0, .1); s.yol(('metal', 3), (15, 17), (15, 19)); s.nok(('altin', 2), (8, 21), (8, 22)); s.nok(('siyah', 0), (28, 9), (27, 9), (28, 10)); return s

from ikon_lib import *
dik = lambda renk, *n: (lambda s: [s.nok(renk, p) for p in n])
serit = lambda a, g=-1: (lambda x, y, t: t+np.where(np.floor(y+.25*x) % a < 1, g, 0))
orgu = lambda x, y, t: t+np.where(np.floor(x) % 2 < 1, -.7, .1)
# ---------------- eldiven: sol el, avuç aşağı, parmaklar yukarı
def eld(r, bilek, doku=None, kat=.3, bk=.3, bd=None, kalin=0):
    s = Ikon()
    for x, u, a in ((9.2, 7.6, -5), (13.4, 4.6, -1.5), (17.6, 4.4, 1.5), (21.6, 6.8, 5)): s.par(K(x+a*.25, u, x, 17, 1.9+kalin), r, 1.9, kat, doku)
    s.par(P(egri([(24, 21), (27, 16.6), (29.4, 14.6), (30, 17.4), (27.4, 22), (23, 25.6), (24, 21)])), r, 2, kat, doku)
    s.par(P(egri([(7.2, 15), (15, 13.6), (23.8, 15), (24.4, 20), (22.6, 25), (9, 25), (7, 20), (7.2, 15)])), r, 4, kat, doku, cizgi=False); s.par(P((8, 24), (23.4, 24), (24.4, 29.6), (7, 29.6)), bilek, 2, bk, bd); return s
@ikon('g_eldiven1', 'g_eldiven2', 'g_eldiven3')
def eldiven(ad):
    if ad[-1] == '1':
        s = eld('ten', 'krem', None, .3, .4, serit(3)); 
        for y in (15, 18, 21): s.par(P((7, y), (24.4, y-1.4), (24.4, y+.6), (7, y+2)), 'krem', .8, .5)
        for x in (9, 13, 17.4, 21.6): s.par(Q(x-1.8, 10, 3.6, 2.2), 'krem', .8, .6)
        s.nok(('kirmizi', 2), (18, 17), (19, 17), (18, 18)); return s
    if ad[-1] == '2':
        s = eld('ahsap', 'kahve', leke(31, .05, -1), .5, .6); [s.nok(('ip', 3), (x, 17)) for x in (9, 11, 13, 15, 17, 19, 21)]; [s.nok(('ip', 3), (x, 26)) for x in range(9, 23, 2)]; s.par(E(15.6, 21, 3.6, 2.4), 'pas', 1, .3, cizgi=False); return s
    s = eld('zeytin', 'siyah', leke(32, .06, -1), .1, .6); s.par(P((8.4, 15), (23, 15), (22.4, 19), (9, 19)), 'siyah', 1.6, .8); [s.par(E(x, 14.6, 1.5, 1.3), 'metal', 1, .8) for x in (9.4, 13.4, 17.6, 21.6)]; s.par(Q(17, 25.4, 5, 2.4), 'metal', 1, .4); return s
# ---------------- ayakkabı: çift, burun sağda
def cizme(s, dx, dy, r, taban, boy, doku=None, kat=.3, burun=None):
    y0 = 25+dy; g = P(egri([(6+dx, y0-boy), (12+dx, y0-boy-.6), (13+dx, y0-8), (15.6+dx, y0-6), (20.4+dx, y0-4), (21.4+dx, y0), (6+dx, y0), (6.2+dx, y0-6), (6+dx, y0-boy)], 12)); s.par(g, r, 3, kat, doku)
    if burun: s.par(g & (X > 16.4+dx), burun, 2.4, .4, cizgi=False)
    s.par(P((5.4+dx, y0-.6), (21.8+dx, y0-.6), (21.8+dx, y0+2), (5.4+dx, y0+2)), taban, 1, .1)
@ikon('g_bot1', 'g_bot2', 'g_bot3')
def bot(ad):
    s = Ikon(); n = ad[-1]
    for dx, dy, k in ((7.6, -3.4, -.4), (-1.6, 2.4, .1)):
        if n == '1':
            cizme(s, dx, dy, 'krem', 'ip', 12, serit(3, -1), .4+k); s.par(S([(12.6+dx, 16+dy), (15.4+dx, 14.4+dy), (17+dx, 16.6+dy)], .8), 'krem', .8, .8); s.nok(('pas', 1), (int(17+dx), int(22+dy)), (int(18+dx), int(23+dy)))
        elif n == '2': cizme(s, dx, dy, 'yaprak', 'siyah', 18, None, .1+k); s.par(Q(5.4+dx, 6+dy, 7.8, 2.4), 'yaprak', 1, .7+k); s.yol(('yaprak', 3), (int(7+dx), int(10+dy)), (int(7+dx), int(18+dy)), ustune=True)
        else:
            cizme(s, dx, dy, 'siyah', 'kahve', 17, None, .5+k, 'siyah'); s.par(Q(5.6+dx, 7+dy, 7.4, 2.2), 'kahve', 1, .8+k)
            for i in range(4): s.yol(('bez', 3), (int(10+dx), int(11+dy+i*2.6)), (int(12+dx), int(11+dy+i*2.6)), ustune=True)
    return s
# ---------------- başlık
@ikon('g_kask1')
def k1():
    s = Ikon(); s.par(P(egri([(5, 22), (6, 13), (11, 7), (16, 5.6), (21, 7), (26, 13), (27, 22), (16, 24), (5, 22)])), 'zeytin', 6, .2, orgu); s.par(P(egri([(4, 20.6), (16, 22.6), (28, 20.6), (28.4, 26), (16, 28.4), (3.6, 26), (4, 20.6)], 12)), 'zeytin', 2.4, .5, orgu); s.par(E(16, 5, 3.4, 3), 'zeytin', 2.4, .6, leke(33, .3, -1)); s.par(D(21, 15, 4.4, 4, 15), 'bez', 0, .4); s.nok(('bez', 0), (19, 14), (22, 17)); return s
@ikon('g_kask2')
def k2():
    s = Ikon(); s.par(P(egri([(4, 17), (6, 9), (13, 4.4), (21, 5), (27, 10), (28, 18), (27, 25), (21, 28), (12, 28), (6, 25), (4, 17)])), 'siyah', 7, .7); s.par(P(egri([(12, 12), (20, 11), (28.4, 13), (28.6, 20), (20, 21.4), (12.6, 20), (12, 12)], 12)), 'mavi', 2, -.3); s.yol(('mavi', 3), (15, 13), (22, 12)); s.nok(('mavi', 3), (15, 14), (16, 14)); s.par(P((14, 24), (27, 23), (24.6, 27.4), (15, 28)), 'siyah', 1.4, .3)
    s.par(P((9.4, 5.6), (12.4, 4.4), (8.6, 15), (5, 16)), 'kirmizi', 2, .6, cizgi=False); [s.nok(('siyah', 0), (x, 25), (x, 26)) for x in (18, 20, 22)]; s.nok(('metal', 3), (9, 18), (9, 19)); s.yol(('metal', 2), (11, 24), (8, 21)); return s
@ikon('g_kask3')
def k3():
    s = Ikon(); s.par(S([(8, 20), (10, 26), (16, 29), (22, 26), (24, 20)], .9), 'kahve', .9, .6); s.par(P(egri([(4, 20), (5, 11), (11, 5.4), (19, 5.4), (26, 11), (28, 20), (16, 22), (4, 20)])), 'metal', 7, -.05, leke(34, .05, -1)); s.par(P(egri([(2.4, 19.6), (8, 19.4), (16, 20.6), (24, 19.4), (29.6, 19.6), (28, 23), (16, 24.4), (4, 23), (2.4, 19.6)], 12)), 'metal', 1.6, .3)
    s.nok(('metal', 0), (8, 17), (23, 17)); s.nok(('metal', 3), (8, 16), (23, 16)); s.nok(('pas', 2), (20, 9), (21, 10), (20, 10), (10, 21), (24, 21)); s.yol(('metal', 0), (13, 9), (15, 11)); s.par(Q(14.4, 27, 3.4, 3), 'siyah', 1, .6); return s
# ---------------- gövde
def ust(s, r, kat=.3, doku=None, kol=1, yaka=True):
    if kol:
        s.par(P(egri([(9, 5.6), (4.6, 8), (1.6, 14 if kol == 1 else 22), (6, 16.4 if kol == 1 else 24), (10.6, 12), (9, 5.6)], 10)), r, 2.6, kat-.1, doku); s.par(P(egri([(23, 5.6), (27.4, 8), (30.4, 14 if kol == 1 else 22), (26, 16.4 if kol == 1 else 24), (21.4, 12), (23, 5.6)], 10)), r, 2.6, kat-.4, doku)
    s.par(P((9, 5), (13, 4.4), (16, 7), (19, 4.4), (23, 5), (24, 11), (23.6, 28), (8.4, 28), (8, 11)), r, 3, kat, doku)
@ikon('g_govde1')
def g1():
    s = Ikon(); ust(s, 'bez', .2, leke(35, .05, -1)); s.par(E(16, 5, 4, 2.6), 'bez', 0, -1.2); s.kes(P((9, 28.6), (11, 25), (13, 28.6)) | P((17, 28.6), (19.6, 26), (21, 28.6)) | P((8, 19), (10.4, 20), (8, 22))); s.par(D(19.6, 20, 5, 4.4, 8), 'mavi', 0, .4); s.nok(('krem', 3), (17, 18), (21, 22), (17, 22), (22, 18)); s.par(P((11, 11), (14.6, 14), (13, 17)), 'ten', 0, .2); s.nok(('pas', 1), (14, 22), (13, 23), (14, 24)); return s
@ikon('g_govde2')
def g2():
    s = Ikon(); ust(s, 'ahsap', .15, leke(36, .05, -1), 2); s.par(P((12, 4.4), (16, 9), (20, 4.4), (17.6, 4), (14.4, 4)), 'krem', 0, .2); s.par(P((9.4, 4.4), (13, 4), (15.6, 10), (12, 13)), 'ahsap', 1.4, .8); s.par(P((22.6, 4.4), (19, 4), (16.4, 10), (20, 13)), 'ahsap', 1.4, .4); s.yol(('metal', 3), (16, 11), (16, 26)); s.yol(('kahve', 0), (17, 11), (17, 27)); s.yol(('kahve', 0), (10, 19), (13, 18)); s.yol(('kahve', 0), (19, 18), (22, 19)); s.par(Q(8.2, 25.4, 15.6, 3), 'kahve', 1, .5); s.par(Q(14.4, 25.4, 3.4, 3), 'metal', 1, .4); return s
@ikon('g_govde3')
def g3():
    s = Ikon(); s.par(P((8, 4), (12, 3.4), (13, 8), (19, 8), (20, 3.4), (24, 4), (25.4, 13), (27, 15), (26.6, 28), (5.4, 28), (5, 15), (6.6, 13)), 'zeytin', 3, .15, leke(37, .05, -1)); s.par(Q(10, 10, 12, 6), 'siyah', 1, .7); s.yol(('krem', 3), (12, 12), (18, 12)); s.yol(('krem', 2), (12, 13), (16, 13))
    for x in (6.6, 13.2, 19.8): s.par(Q(x, 18.4, 5.6, 7.4), 'zeytin', 1.4, .5); s.par(Q(x, 18.4, 5.6, 2.4), 'zeytin', .8, .9, cizgi=False); s.nok(('metal', 3), (int(x+2.6), 20))
    s.par(Q(7.6, 6, 4, 2), 'siyah', .8, .7); s.par(Q(20.6, 6, 4, 2), 'siyah', .8, .7); s.nok(('metal', 0), (15, 11), (20, 14)); return s
# ---------------- pantolon
def pan(s, r, kat, doku=None, kemer='kahve'):
    s.par(P((7.4, 4), (24.6, 4), (26, 15), (25.4, 29), (18, 29), (16.4, 14.6), (15.6, 14.6), (14, 29), (6.6, 29), (6, 15)), r, 3, kat, doku); s.yol((r, 0), (16, 8), (16, 14)); s.par(Q(7, 3, 18, 3), kemer, 1.2, .4); s.par(Q(14.4, 2.6, 3.6, 3.8), 'altin' if kemer != 'ip' else 'ip', 1, .4)
@ikon('g_pantolon1', 'g_pantolon2', 'g_pantolon3')
def pantolon(ad):
    s = Ikon(); n = ad[-1]
    if n == '1':
        pan(s, 'bez', -.1, leke(38, .08, -1), 'ip'); s.kes(P((6, 30), (8, 26.4), (10, 30)) | P((11, 30), (13, 27), (15, 30)) | P((18, 30), (20, 26), (22, 30)) | P((23, 30), (25, 27.4), (26.6, 30))); s.par(E(10, 17.6, 2.6, 2), 'ten', 1, .2); s.par(D(21.4, 14, 5, 5, 10), 'kirmizi', 0, .2); s.nok(('krem', 3), (19, 12), (23, 16), (23, 12), (19, 16)); return s
    if n == '2':
        pan(s, 'zeytin', .1, leke(39, .05, -1)); [(s.par(Q(x, 15, 5, 6.4), 'zeytin', 1.2, .5), s.par(Q(x, 15, 5, 2.2), 'zeytin', .6, .9, cizgi=False), s.nok(('metal', 3), (int(x+2), 16))) for x in (5.4, 21.8)]; s.yol(('zeytin', 0), (9, 8), (11, 10)); s.yol(('zeytin', 0), (23, 8), (21, 10)); return s
    pan(s, 'kahve', .5, leke(40, .05, -1)); [(s.par(E(x, 18, 3.6, 4), 'siyah', 2.6, .7), s.par(E(x, 17.4, 2, 2), 'metal', 1.6, .3), s.yol(('kahve', 0), (int(x-4), 24), (int(x+3), 24), ustune=True)) for x in (10.2, 21.8)]; return s
# ---------------- çanta
@ikon('g_canta1')
def c1():
    s = Ikon(); s.par(S([(1.6, 14), (8, 11), (24, 11), (30.4, 14)], 1.5), 'zeytin', 1.4, .1); s.par(P(egri([(6, 12), (26, 12), (27.6, 20), (24, 26), (8, 26), (4.4, 20), (6, 12)], 12)), 'ip', 4, .1, leke(41, .05, -1)); s.par(P(egri([(5.6, 11.6), (26.4, 11.6), (26, 17), (16, 19.4), (6, 17), (5.6, 11.6)], 12)), 'ip', 2, .7); s.par(Q(14, 16.4, 4, 5), 'metal', 1.2, .5); s.yol(('ip', 0), (9, 22), (12, 23)); s.yol(('ip', 0), (20, 23), (23, 22)); return s
def sirt(s, r, kat, ust, cep, dx=0):
    s.par(S([(12, 5), (13, 2), (19, 2), (20, 5)], 1), cep, .9, .2); s.par(P(egri([(6.6, 28), (6, 15), (8, 7), (13, 4.4), (19, 4.4), (24, 7), (26, 15), (25.4, 28), (16, 29), (6.6, 28)])), r, 4, kat, leke(42, .04, -1)); s.par(P(egri([(6, 14), (8, 6.6), (13, 4), (19, 4), (24, 6.6), (26, 14), (16, 17), (6, 14)])), ust, 3, kat+.25)
@ikon('g_canta2')
def c2():
    s = Ikon(); sirt(s, 'ahsap', .15, 'ahsap', 'kahve'); s.par(P((9, 19), (23, 19), (23.4, 27), (8.6, 27)), 'ahsap', 1.6, .5); s.yol(('kahve', 0), (10, 21), (21, 21)); [(s.par(Q(x, 11, 2.2, 9), 'kahve', .8, .6), s.par(Q(x-.4, 15.6, 3, 2.4), 'altin', .8, .5)) for x in (10, 20)]; s.par(Q(3.4, 17, 3.4, 9), 'kahve', 1.4, .5); s.par(Q(25.4, 17, 3.2, 9), 'kahve', 1.4, .2); return s
@ikon('g_canta3')
def c3():
    s = Ikon(); s.par(K(7, 5, 25, 5, 3), 'bez', 3, .4, serit(4) if 0 else (lambda x, y, t: t+np.where(np.floor(x) % 5 < 1, -.8, 0))); s.par(P(egri([(5, 29), (5, 14), (7, 8.6), (16, 7.6), (25, 8.6), (27, 14), (27, 29), (16, 30), (5, 29)])), 'zeytin', 4, .1, leke(43, .04, -1)); s.par(P(egri([(5, 14), (7, 8), (16, 7), (25, 8), (27, 14), (16, 16), (5, 14)])), 'zeytin', 2.6, .6)
    s.par(Q(9, 18.4, 14, 9.6), 'zeytin', 1.8, .4); s.par(Q(9, 18.4, 14, 3), 'zeytin', 1, .8, cizgi=False); s.par(Q(14.6, 20, 3, 3), 'metal', 1, .5); s.par(Q(1.8, 16, 4, 11), 'zeytin', 1.6, .3); s.par(Q(26.2, 16, 4, 11), 'camgobegi', 1.8, .2); s.par(Q(26.8, 14, 2.8, 2.4), 'siyah', 1, .5); [s.par(Q(x, 3, 1.8, 13), 'kahve', .8, .6) for x in (9.6, 20.6)]; return s
# ---------------- boş yuvalar: aynı eşyanın soluk silueti
@ikon('g_bos_eldiven', 'g_bos_bot', 'g_bos_kask', 'g_bos_govde', 'g_bos_pantolon', 'g_bos_canta', golge=False)
def bos(ad):
    k = {'eldiven': eldiven, 'bot': bot, 'kask': lambda a: k3(), 'govde': lambda a: g1(), 'pantolon': pantolon, 'canta': lambda a: c2()}[ad[6:]]; o = k('g_%s2' % ad[6:]); m = o.c[..., 3] > 0; s = Ikon(); L = (o.c[..., :3].astype(float) @ [.3, .59, .11])
    a, b = np.percentile(L[m], (15, 80)); q = np.where(L < a, 0, np.where(L > b, 2, 1)); s.c[m] = np.concatenate([np.array([H('#3d2f24'), H('#5f4a38'), H('#775d46')], np.uint8)[q], np.full((N, N, 1), 255, np.uint8)], 2)[m]; return s

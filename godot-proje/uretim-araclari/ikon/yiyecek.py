from ikon_lib import *
# ---------------- balıklar: gövde şekli, sırt/karın rengi ve desen her türde farklı
def balik(boy, yuk, sirt, karin, desen=None, kuyruk=5, pis=False, cy=16):
    s = Ikon(); x0 = 16-boy/2; x1 = 16+boy/2; b = x1-1
    # kuyruk
    s.par(P((x0+4, cy), (x0-1, cy-kuyruk), (x0+1.5, cy), (x0-1, cy+kuyruk)), sirt, 1.5, .2)
    # sırt ve karın yüzgeçleri
    s.par(P((15, cy-yuk+1), (10.5, cy-yuk-2.6), (19, cy-yuk-2), (21, cy-yuk+2)), sirt, 1, -.4)
    s.par(P((12, cy+yuk-1.5), (10, cy+yuk+2), (15, cy+yuk+.5)), sirt, 1, -.4)
    # gövde: başa doğru dolgun
    g = egri([(x0+2, cy-1), (x0+boy*.3, cy-yuk*.8), (x0+boy*.62, cy-yuk), (b-1.5, cy-yuk*.45), (b+.6, cy+.4), (b-2, cy+yuk*.55), (x0+boy*.6, cy+yuk), (x0+boy*.3, cy+yuk*.75), (x0+2, cy+1.2)])
    m = P(g); s.par(m, sirt, yuk*.9, .25, desen)
    k = m & (Y > cy+yuk*.18) & (X > x0+4); s.par(k, karin, 2.2, .75, cizgi=False)
    # solungaç, göz, ağız
    gx = int(b-5); 
    for i, y in enumerate(range(int(cy-yuk*.5), int(cy+yuk*.6)+1)): s.nok((sirt, 0), (gx-(1 if abs(y+.5-cy) > yuk*.33 else 0), y))
    s.nok('#ece4d0', (int(b-3), int(cy-1.5))); s.nok('#1f1a17', (int(b-2), int(cy-1.5)))
    s.yol((sirt, 0), (int(b-1), int(cy+1)), (int(b), int(cy+1)))
    s.par(P((gx-1.5, cy+.6), (gx-5, cy+3), (gx-4.2, cy+.2)), sirt, 0, -.6, cizgi=False)
    if pis:                                             # ızgara izi
        for i in range(3):
            x = int(x0+7+i*4); s.yol(('kahve', 0), (x+2, int(cy-yuk*.62)), (x, int(cy+yuk*.5)), ustune=True)
    return s
cizgili = lambda a, e, g=-1: (lambda x, y, t: t+np.where((np.floor(x+y*e) % a) < 1, g, 0))
pul = lambda x, y, t: t+np.where((np.floor(x)+2*np.floor(y)) % 4 < 1, -.7, 0)
TUR = {'hamsi': (21, 3.2, 'mavi', 'krem', None, 3.6), 'istavrit': (24, 4.4, 'balik', 'krem', None, 4.6), 'cipura': (24, 7.2, 'beton', 'krem', pul, 5.5),
       'palamut': (28, 5.4, 'mavi', 'krem', cizgili(3, .8), 5.8), 'lufer': (27, 6.2, 'camgobegi', 'krem', pul, 6), 'balik': (25, 5.4, 'zeytin', 'krem', pul, 5),
       'alabalik': (26, 5.0, 'camgobegi', 'turuncu', pul, 5.4), 'sazan': (26, 7.0, 'altin', 'bez', pul, 5.8), 'yayin': (30, 6.0, 'siyah', 'bez', None, 4.6)}
def hamsicik(s, x, y, sirt=('mavi', 1), orta=('balik', 3), karin=('krem', 3), n=17):
    """incecik hamsi: n piksel boy, en kalın yeri 3 piksel; çatal kuyruk, iri göz"""
    x, y = int(x), int(y); m = np.zeros((N, N), bool)
    for i in range(3, n):                                # satırlar: sırt, yan, karın
        for dy in ((-1, 0, 1) if 5 <= i <= n-3 else (0,) if i < n-1 else (0,)): m[y+dy, x+i] = True
    m[y, x+2] = True
    for q in ((x, y-2), (x+1, y-1), (x, y+2), (x+1, y+1)): m[q[1], q[0]] = True
    s.cizgi(m); s.c[m] = (*s._r(sirt), 255); R0 = (sirt[0], max(sirt[1]-1, 0))
    for i in range(5, n-2): s.nok(orta, (x+i, y)); s.nok(karin, (x+i, y+1))
    s.nok(R0, (x+8, y-1), (x+9, y-1), (x+12, y-1)); s.nok((sirt[0], 3), (x+6, y-1), (x+10, y-1)); s.nok(sirt, (x+n-2, y), (x+n-6, y), (x+n-6, y+1)); s.nok('#ece4d0', (x+n-4, y-1)); s.nok('#1f1a17', (x+n-3, y-1)); s.nok(R0, (x+n-1, y))
@ikon('hamsi', 'istavrit', 'cipura', 'palamut', 'lufer', 'balik', 'alabalik', 'sazan', 'yayin')
def cig(ad):
    if ad == 'hamsi':                                   # küçücük, ince: üç tane
        s = Ikon(); hamsicik(s, 9, 9); hamsicik(s, 5, 16); hamsicik(s, 10, 23); return s
    s = balik(*TUR[ad])
    if ad == 'istavrit': s.yol(('altin', 2), (8, 16), (20, 16), ustune=True)
    if ad == 'alabalik': s.nok(('kirmizi', 2), (10, 15), (13, 17), (16, 15), (19, 17), (12, 13), (17, 13))
    if ad == 'yayin': s.par(S([(27, 17), (30, 20), (29, 24)], .6), 'siyah', .5, .6); s.par(S([(26, 18), (27, 22), (25, 25)], .6), 'siyah', .5, .6)
    if ad == 'cipura': s.nok(('altin', 3), (22, 11), (23, 11)); s.nok(('altin', 2), (21, 11), (24, 12))
    return s
@ikon('pHamsi', 'pIstavrit', 'pCipura', 'pPalamut', 'pLufer', 'pBalik')
def pismis(ad):
    t = {'pHamsi': 'hamsi', 'pIstavrit': 'istavrit', 'pCipura': 'cipura', 'pPalamut': 'palamut', 'pLufer': 'lufer', 'pBalik': 'balik'}[ad]; b, y, _, _, d, k = TUR[t]
    s = Ikon()                                          # emaye tabakta
    s.par(E(16, 20.5, 14.5, 7), 'krem', 2.5, .5); s.par(E(16, 20, 11.5, 5), 'krem', 0, -.4, cizgi=False)
    for x, yy in ((4, 24), (27, 23), (3, 20)): s.nok(('mavi', 2), (x, yy))
    ta = 'pas' if t != 'palamut' else 'kahve'
    if t == 'hamsi':
        for x, y in ((8, 15), (6, 19), (9, 23)): hamsicik(s, x, y, ('pas', 1), ('pas', 3), ('turuncu', 3), 16)
    else: s.bas(balik(min(b, 25), min(y, 6), ta, 'turuncu', None, k, True, 16), 0, 1)
    s.par(E(25.5, 23, 2.6, 2), 'altin', 1.2, .8); s.nok(('altin', 3), (25, 22))     # limon
    return s
@ikon('curukBalik')
def cb():
    s = balik(25, 5.4, 'zombi', 'bez', leke(3, .22, -1.2), 5)
    s.yol(('krem', 3), (10, 15), (17, 15)); [s.yol(('krem', 2), (x, 13), (x, 17)) for x in (11, 13, 15)]     # açığa çıkan kılçık
    s.nok('#1f1a17', (24, 14), (25, 14)); 
    for x, y in ((8, 5), (20, 4), (27, 7)): s.nok(('siyah', 1), (x, y)); s.nok(('siyah', 3), (x+1, y-1), (x-1, y-1))   # sinek
    return s
# ---------------- et
@ikon('etCig', 'etPis')
def et(ad):
    p = ad == 'etPis'; s = Ikon(); g = P(egri([(5, 17), (7, 9), (14, 6), (23, 8), (28, 14), (26, 21), (19, 25), (11, 25), (6, 22), (5, 17)]))
    s.par(g, 'kahve' if p else 'krem', 3, .1 if p else .6); ic = P(egri([(7.5, 17), (9, 11), (14, 8.5), (22, 10), (25.5, 14.5), (24, 19.5), (18, 22.5), (11.5, 22.5), (8, 20.5), (7.5, 17)]))
    s.par(ic, 'pas' if p else 'et', 3.5, .5 if p else .35, leke(4, .08, -.8), cizgi=False)
    s.par(E(20.5, 14.5, 2.6, 2.1), 'krem', 1.5, .8); s.nok(('pas', 1), (20, 14))      # kemik
    if p:
        for i in range(4): s.yol(('kahve', 0), (9+i*4, 21-(i == 3)), (13+i*4 if i < 3 else 24, 12 if i < 2 else 17), ustune=True)
        s.nok(('turuncu', 3), (11, 11), (12, 10), (13, 10))
    else:
        s.yol(('et', 3), (10, 16), (13, 18), (16, 18)); s.yol(('et', 3), (12, 12), (15, 11)); s.yol(('et', 3), (16, 21), (20, 20)); s.nok(('krem', 3), (10, 13), (11, 12))
    return s
@ikon('etKuru')
def ek():
    s = Ikon(); s.par(K(2, 6, 30, 6, 1.1), 'ahsap', 1.2, .3)
    for x, h, k in ((7, 24, 0), (15, 27, 1), (23, 23, 2)):
        s.par(P(egri([(x-1.4, 8), (x-3.4, 13), (x-2.6, h-5), (x-.4, h), (x+2.6, h-4), (x+3, 13), (x+1.6, 8), (x-1.4, 8)])), 'pas', 2.6, -.1, dizi(leke(7+k, .12, -1), cizgili(3, .9, .5)))
        s.par(Q(x-1, 4, 2, 5), 'ip', .8, .5)
    return s
@ikon('curuk')
def cur():
    s = Ikon(); s.par(P(egri([(5, 17), (6, 10), (12, 7.5), (16, 9), (21, 7.5), (27, 11), (27, 19), (22, 26), (16, 26.5), (10, 26), (5, 17)])), 'zombi', 6, .1, leke(5, .1, -1))
    s.par(E(21, 19, 4, 3.4), 'kahve', 2, .1); s.par(E(10.5, 15, 2.2, 1.8), 'kahve', 1, .1, cizgi=False); s.nok(('krem', 3), (20, 18), (22, 20), (23, 18), (13, 22), (14, 23), (12, 23))
    s.par(K(16, 9, 18, 4, .9), 'ahsap', 1); 
    for x, y in ((6, 4), (26, 5)): s.nok(('siyah', 1), (x, y)); s.nok(('siyah', 3), (x+1, y-1), (x-1, y-1))
    return s
# ---------------- pişmiş yemekler ve kuru gıda
def kase(s, ramp='mavi'):
    s.par(P((3, 15), (29, 15), (27, 21), (22, 26), (10, 26), (5, 21)), ramp, 4, .2); s.par(Q(11, 26, 10, 2), ramp, 1, -.6); s.yol(('krem', 3), (5, 18), (26, 18), ustune=True)
@ikon('pPilav', 'pMakarna')
def kaseli(ad):
    s = Ikon(); kase(s, 'camgobegi' if ad == 'pPilav' else 'kirmizi'); s.par(E(16, 15, 13, 3.6), 'krem', 1.5, .4)
    if ad == 'pPilav':
        s.par(P(egri([(5, 15.5), (8, 10), (13, 7), (18, 6.6), (23, 9.5), (27, 15.5), (16, 17.5), (5, 15.5)])), 'krem', 5, .55, leke(9, .2, -.9))
        s.nok(('turuncu', 2), (11, 11), (18, 9), (22, 13)); s.nok(('yaprak', 2), (14, 9), (20, 12), (9, 14), (16, 13))
    else:
        s.par(P(egri([(5, 15.5), (8, 10.5), (14, 8), (19, 8), (24, 10.5), (27, 15.5), (16, 17.5), (5, 15.5)])), 'altin', 5, .5, lambda x, y, t: t+np.where(np.floor(x+2.2*np.sin(y*1.3)) % 3 < 1, -1, 0))
        s.par(E(16, 8.8, 5.5, 3), 'kirmizi', 2, .7); s.nok(('yaprak', 3), (15, 7), (18, 8), (13, 9)); s.nok(('krem', 3), (16, 9))
    for x in (11, 20): s.nok(('krem', 1), (x, 3), (x+1, 2), (x, 4))
    return s
@ikon('pYumurta')
def sy():
    s = Ikon(); s.par(K(22, 21, 30, 27, 1.6, 1.3), 'ahsap', 1.6, .2); s.par(E(14, 16.5, 12.5, 9), 'siyah', 2.2, .2); s.par(E(14, 16, 10.5, 7), 'siyah', 0, -.9, cizgi=False)
    s.par(P(egri([(6, 16), (8, 11.5), (14, 10.5), (19, 11.5), (22.5, 15), (20, 20), (15, 21), (10, 20.5), (6, 16)])), 'krem', 2.2, .95); s.par(E(13.5, 15.5, 3.6, 3), 'altin', 2.4, .6); s.nok(('krem', 3), (12, 14))
    return s
@ikon('makarna')
def mk():
    s = Ikon(); s.par(P((8, 5), (24, 5), (25, 27), (7, 27)), 'mavi', 2.5, .1); s.par(P((7, 3), (25, 3), (24, 6), (8, 6)), 'mavi', 1, .6, lambda x, y, t: t+np.where(np.floor(x) % 2 < 1, -.8, 0))
    s.par(E(16, 19, 5.5, 5), 'siyah', 0, -.3); s.par(E(16, 19, 4.8, 4.4), 'altin', 0, .4, lambda x, y, t: t+np.where(np.floor(x+y) % 3 < 1, -1, .3), cizgi=False)
    s.par(Q(9, 8, 14, 5), 'krem', 0, .9, cizgi=False); s.yol(('kirmizi', 2), (11, 10), (20, 10)); s.yol(('kirmizi', 1), (13, 11), (18, 11)); return s
@ikon('pirinc')
def pr():
    s = Ikon(); s.par(P(egri([(8, 9), (6, 17), (5.5, 24), (9, 28), (16, 28.6), (23, 28), (26.5, 24), (26, 17), (24, 9), (16, 8), (8, 9)])), 'bez', 5, .2, leke(2, .1, -.8))
    s.par(P((10, 9), (8, 4), (13, 5), (16, 3.5), (19, 5), (24, 4), (22, 9)), 'bez', 2, .3); s.par(Q(9, 8, 14, 2), 'kirmizi', 1, .3)
    s.par(D(16, 19, 9, 8, 0), 'krem', 0, .8, cizgi=False)
    for x, y in ((13, 17), (16, 16), (18, 18), (14, 20), (17, 21), (15, 18)): s.nok(('ip', 1), (x, y)); s.nok(('ip', 2), (x+1, y))
    return s
@ikon('konserve')
def kn():
    s = Ikon(); s.par(Q(8, 6, 16, 21) | E(16, 27, 8, 2.6), 'metal', 5, .1, lambda x, y, t: t+np.where(np.isin(np.floor(y), (9, 25)), -1, 0))
    s.par((Q(8, 11, 16, 13)), 'kirmizi', 6, .3, cizgi=False); s.par(E(16, 6.5, 8, 2.8), 'metal', 1, .9); s.yol(('metal', 1), (12, 6), (19, 6)); s.par(halka(18, 6.2, 2, 1, 1.4), 'metal', 0, .9, cizgi=False)
    s.par(E(16, 17.5, 4.8, 4), 'krem', 0, .8, cizgi=False)                         # etiket: fasulye
    for x, y in ((14, 16), (17, 17), (14, 19), (17, 20)): s.nok(('pas', 1), (x, y), (x+1, y))
    s.nok(('pas', 2), (9, 26), (10, 27), (22, 26)); return s
@ikon('cay')
def cy():
    s = Ikon(); s.par(E(16, 26, 11.5, 3.6), 'krem', 1.6, .7); s.par(E(16, 25.5, 7, 1.8), 'kirmizi', 0, .3, cizgi=False)      # tabak
    b = P(egri([(10, 5), (10.6, 9), (12.6, 13), (12.2, 16), (10.4, 20), (12, 24.5), (16, 25.4), (20, 24.5), (21.6, 20), (19.8, 16), (19.4, 13), (21.4, 9), (22, 5), (16, 4.6), (10, 5)]))
    s.par(b, 'cam', 2.5, .5); s.par(b & (Y > 8) & (X > 10.8) & (X < 21.2), 'pas', 3.5, .25, cizgi=False); s.par(E(16, 8, 4.6, 1.2), 'turuncu', 0, .5, cizgi=False)
    s.nok(('krem', 3), (12, 10), (13, 12), (12, 19), (12, 20)); s.yol(('metal', 3), (19, 8), (24, 1)); s.nok(('metal', 2), (25, 1)); s.nok(('krem', 1), (14, 2), (15, 1), (14, 3)); return s
@ikon('termos')
def tr():
    s = Ikon(); s.par(S([(22, 12), (27, 13), (27, 20), (22, 22)], 1.2), 'siyah', 1.2, .3); s.par(Q(9, 9, 14, 19), 'yaprak', 5, -.1, leke(6, .06, -1)); s.par(Q(9, 13, 14, 2), 'krem', 5, .6, cizgi=False); s.par(Q(9, 24, 14, 1), 'krem', 5, .6, cizgi=False)
    s.par(Q(10, 6.5, 12, 3), 'metal', 5, .2); s.par(P((11, 2), (21, 2), (22, 7), (10, 7)), 'metal', 4, .5); s.nok(('metal', 3), (12, 16), (12, 17), (12, 18)); s.nok(('metal', 1), (19, 21), (20, 22), (18, 19)); return s
def sise(s, sivi, doku=None, dolu=12):
    g = P(egri([(9, 28), (8.4, 20), (9, 13), (12.6, 9), (12.6, 6), (19.4, 6), (19.4, 9), (23, 13), (23.6, 20), (23, 28), (16, 28.8), (9, 28)])); s.par(g, 'cam', 4.5, .3)
    s.par(g & (Y > dolu) & (X > 9.5) & (X < 22.5), sivi, 4.5, .1, doku, cizgi=False); s.par(Q(12, 3, 8, 3.6), 'ahsap', 2, .3); s.nok(('krem', 3), (11, 14), (11, 15), (11, 17)); return s
@ikon('kirliSu')
def ks():
    s = Ikon(); s.par(Q(8, 8, 16, 19) | E(16, 27, 8, 2.4), 'metal', 5, -.1, dizi(leke(8, .07, -1), lambda x, y, t: t+np.where(np.isin(np.floor(y), (13, 18, 23)), -1, 0)))
    s.par(E(16, 8, 8, 3.2), 'metal', 1, .8); s.par(E(16, 8.4, 6.2, 2), 'zeytin', 0, -.2, lambda x, y, t: t+np.where(np.floor(x+2*y) % 5 < 1, 1.3, 0), cizgi=False)
    s.nok(('yaprak', 2), (13, 8), (18, 9)); s.par(S([(23, 12), (24, 16), (23, 20)], .8), 'zeytin', 0, .2, cizgi=False); s.nok(('pas', 2), (10, 25), (11, 26), (21, 22), (12, 15)); s.nok(('zeytin', 2), (24, 22), (24, 23)); return s
@ikon('mantar')
def mt():
    s = Ikon()
    def tek(cx, cy, k):
        s.par(P(egri([(cx-2.4*k, cy), (cx-2*k, cy+5*k), (cx-3*k, cy+8*k), (cx+3*k, cy+8*k), (cx+2*k, cy+5*k), (cx+2.4*k, cy), (cx-2.4*k, cy)])), 'krem', 2.4*k, .4)
        s.par(P(egri([(cx-7.5*k, cy+.6), (cx-6*k, cy-5*k), (cx, cy-8*k), (cx+6*k, cy-5*k), (cx+7.5*k, cy+.6), (cx, cy+2.2*k), (cx-7.5*k, cy+.6)])), 'ahsap', 5*k, .45); s.yol(('krem', 1), (int(cx-4*k), int(cy+1)), (int(cx+3*k), int(cy+1)))
    tek(12.5, 16, 1.25); tek(24, 21, .75); s.nok(('yaprak', 2), (7, 27), (8, 26), (18, 27), (19, 26), (28, 27)); return s
@ikon('tohum')
def th():
    s = Ikon(); s.par(P(egri([(7, 13), (5, 20), (6, 26), (11, 28.5), (19, 28.5), (24.6, 26), (26, 20), (23, 13), (15, 11.5), (7, 13)])), 'ip', 5, .1, damar((0, 1), 3, .5)); s.par(E(15, 13, 8.2, 3), 'ip', 1.2, .7); s.par(E(15, 13.3, 6.4, 1.9), 'altin', 0, .3, lambda x, y, t: t+np.where(np.floor(x+y) % 2 < 1, -1.2, .4), cizgi=False)
    s.par(P((14.2, 13), (15, 6), (16, 13)), 'yaprak', 0, .4, cizgi=False); s.par(E(11.5, 5.6, 3.6, 1.9, 25), 'yaprak', 1.5, .5); s.par(E(19, 5, 3.8, 1.9, -28), 'yaprak', 1.5, .5)
    for x, y in ((26, 28), (28, 27), (4, 28)): s.nok(('altin', 3), (x, y)); s.nok(('altin', 1), (x, y+1))
    return s
@ikon('yumurta')
def ym():
    s = Ikon(); g = lambda cx, cy, a: P([(cx+math.cos(t)*(5.2)*math.cos(a)-math.sin(t)*(6.8+(1.2 if math.sin(t) < 0 else 0))*math.sin(a), cy+math.cos(t)*5.2*math.sin(a)+math.sin(t)*(6.8+(1.2 if math.sin(t) < 0 else 0))*math.cos(a)) for t in np.linspace(0, 6.283, 40)[:-1]])
    s.par(E(16, 24.5, 13, 4), 'ip', 1.8, .2, cizgili(3, 1.4, -1)); s.par(g(11, 17, -.35), 'krem', 5, .45, leke(3, .05, -1)); s.par(g(20.5, 18, .3), 'ten', 5, .55, leke(5, .06, -1))
    for a, b in (((3, 24), (9, 26)), ((12, 26), (19, 25)), ((21, 26), (28, 24)), ((6, 27), (14, 28)), ((18, 28), (26, 26))): s.yol(('ip', 3), a, b); s.yol(('ip', 1), (a[0]+1, a[1]+1), (b[0], b[1]+1), ustune=True)
    return s
@ikon('tavuk')
def tv():
    s = Ikon(); [s.yol(('altin', 2), (x, 24), (x, 28), (x+2, 28)) for x in (14, 18)]
    s.par(P(egri([(3, 9), (2, 14), (6, 21), (12, 25), (19, 25), (24, 20), (24.5, 14), (20, 14), (13, 15), (8, 13), (3, 9)])), 'krem', 5, .55); s.par(P(egri([(19, 17), (19.5, 9), (22, 5.5), (26, 6.5), (26.6, 11), (25, 17), (19, 17)])), 'krem', 3.5, .6, cizgi=False)
    s.par(P(egri([(8, 16), (13, 16.5), (18, 16), (17, 20), (12, 21.5), (8, 16)])), 'krem', 2, -.1, cizgili(3, .5, -.7)); s.yol(('krem', 0), (3, 10), (6, 15)); s.yol(('krem', 0), (5, 10), (8, 14))
    s.par(E(21, 4.5, 1.6, 1.6) | E(23.5, 3.6, 1.6, 1.9) | E(25.5, 5, 1.2, 1.4), 'kirmizi', 1.5, .8); s.par(P((26.4, 8), (30, 9.6), (26.4, 11)), 'altin', 1, .6); s.par(E(26.6, 12.6, 1.1, 1.7), 'kirmizi', 1, .7); s.nok('#1f1a17', (24, 8)); return s

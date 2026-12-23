from ikon_lib import *
@ikon('cakmak')
def cak():
    s = Ikon(); s.par(Q(9.6, 14, 11, 15), 'kirmizi', 3, .4); s.par(Q(11, 18, 3, 9), 'kirmizi', 0, 1.2, cizgi=False); s.par(Q(9.4, 9.4, 11.4, 5), 'metal', 2, .3); s.par(E(19, 9, 2.6, 2.6), 'metal', 1.2, .2, lambda x, y, t: t+np.where(np.floor(x+y) % 2 < 1, -1, 0))
    s.par(P(egri([(13, 9.4), (10.4, 6), (13, .8), (14.6, 3.6), (16, 6.6), (14.6, 9.4), (13, 9.4)])), 'turuncu', 2, 1); s.par(E(13.2, 7, 1.3, 2), 'altin', 0, 1.4, cizgi=False); s.nok(('krem', 1), (17, 21), (17, 22), (18, 23)); return s
@ikon('telefon')
def tel():
    s = Ikon(); s.par(Q(7.4, 2, 17, 27), 'siyah', 2, .7); s.par(Q(9, 5.4, 14, 18.4), 'mavi', 0, -1); s.par(Q(10, 6, 12, 17), 'mavi', 0, -.6, lambda x, y, t: t+np.where(x+y < 23, 1, 0), cizgi=False)
    s.yol(('krem', 2), (21, 7), (16, 12), (18, 17), (13, 22)); s.yol(('krem', 2), (16, 12), (10, 14)); s.yol(('krem', 2), (18, 17), (21, 19)); s.nok(('krem', 3), (16, 12), (17, 12), (18, 17))
    s.par(E(16, 26.2, 1.8, 1.2), 'metal', 0, .3); s.yol(('metal', 1), (14, 3), (17, 3)); s.kes(P((21, 0), (26, 0), (26, 6))); s.nok(('yaprak', 1), (8, 24), (9, 25)); return s
@ikon('radyo')
def rad():
    s = Ikon(); s.par(K(23, 11, 28, 1.6, .8), 'metal', .8, .9); s.par(S([(7, 11), (8, 6), (20, 6), (21, 11)], 1), 'siyah', 1, .5); s.par(Q(3, 10, 26, 17), 'zeytin', 2.6, .3, leke(19, .05, -1)); s.par(E(10.6, 18.6, 5.6, 5.8), 'siyah', 1, .1, lambda x, y, t: t+np.where((np.floor(x)+np.floor(y)) % 2 < 1, .9, -.3))
    s.par(Q(18, 12.6, 9, 4), 'krem', 0, .8); s.yol(('kirmizi', 2), (22, 13), (22, 16)); s.nok(('krem', 0), (19, 15), (21, 15), (24, 15), (26, 15)); s.par(E(20.4, 21.6, 2.2, 2.2), 'metal', 1.6, .6); s.par(E(25.4, 21.6, 1.8, 1.8), 'pas', 1.4, .6); s.par(Q(5, 27, 3, 1.4) | Q(24, 27, 3, 1.4), 'siyah', 0, 0); return s
@ikon('atlasKayit')
def atl():
    s = Ikon(); s.par(P((6, 7), (23, 7), (23, 29), (6, 29)), 'metal', 2.4, .2, leke(20, .05, -1)); s.par(P((23, 7), (26, 5), (26, 27), (23, 29)), 'metal', 0, -.9); s.par(P((6, 7), (9, 5), (26, 5), (23, 7)), 'metal', 0, 1.3)     # el tipi kasetli kayıt cihazı
    s.par(Q(8, 9, 10, 5), 'siyah', 0, 0, lambda x, y, t: t+np.where(np.floor(y) % 2 < 1, 1.2, 0)); s.nok(('kirmizi', 3), (20, 10)); s.nok(('kirmizi', 2), (20, 11), (21, 10))
    s.par(Q(8, 16, 13, 7), 'krem', 0, .6); s.par(Q(9, 17, 11, 2), 'turuncu', 0, .4, cizgi=False)
    for x in (11.5, 17.5): s.par(E(x, 21, 1.3, 1.3), 'siyah', 0, -.6, cizgi=False)
    s.yol(('kahve', 1), (13, 21), (15, 21))
    for i, r in enumerate(('kirmizi', 'siyah', 'siyah', 'siyah')): s.par(Q(7.6+i*3.6, 25, 2.8, 2.4), r, 0, .8)
    s.par(S([(26, 9), (29, 14), (28, 22), (26, 25)], .8), 'siyah', .8, .5); s.par(K(9, 5, 9, 1.6, 1), 'siyah', 1, .4); return s
@ikon('yakit')
def yak():
    s = Ikon(); s.par(S([(10, 8), (10, 4), (18, 4), (18, 8)], 1.3), 'kirmizi', 1.2, .2); s.par(P((6, 9), (20, 7.4), (26, 12), (26, 28), (6, 28)), 'kirmizi', 3, .4, leke(21, .06, -1)); s.par(P((20, 9), (24, 4), (27, 6), (24, 11.4)), 'siyah', 1.4, .5); s.par(E(26, 4.8, 1.8, 1.8), 'altin', 1, .5)
    s.par(P((16, 13.4), (22, 24), (10, 24)), 'altin', 0, .4); s.yol(('siyah', 0), (16, 17), (16, 20)); s.nok(('siyah', 0), (16, 22)); s.yol(('kirmizi', 0), (8, 26), (24, 26), ustune=True); return s
@ikon('tulum')
def tul():
    s = Ikon(); s.par(K(9, 18, 24, 15, 7.4), 'zeytin', 6, .2, cizgi=False); s.par(K(9, 18, 24, 15, 7.4), 'zeytin', 6, .25, lambda x, y, t: t+np.where(np.floor(x*.98-y*.2) % 5 < 1, -.8, 0)); s.par(E(8.4, 18, 6, 7.2), 'zeytin', 1.4, .5); s.par(halka(8.4, 18, 4.6, 3.4, 5.6), 'turuncu', 0, .2, cizgi=False); s.par(halka(8.4, 18, 2.6, 1.4, 3.2), 'turuncu', 0, .2, cizgi=False); s.nok(('turuncu', 0), (8, 17), (8, 18))
    for x in (17, 24): s.par(S([(x-1, 8.6), (x+1.6, 13), (x+1, 23.4)], .9), 'kahve', .9, .6); s.par(Q(x-.4, 13.6, 3, 3), 'metal', .8, .8)
    return s
@ikon('okulCanta', 'g_canta4')
def okul():
    s = Ikon(); s.par(S([(12, 6), (13, 2.4), (19, 2.4), (20, 6)], 1), 'mavi', 1, -.4); s.par(P(egri([(7, 28), (6, 16), (8, 8), (12, 5), (20, 5), (24, 8), (26, 16), (25, 28), (16, 29), (7, 28)])), 'mavi', 4, .35)
    s.par(P((8, 18), (24, 18), (24.6, 27), (7.4, 27)), 'mavi', 1.6, .1); s.yol(('altin', 3), (9, 20), (22, 20)); s.nok(('altin', 2), (22, 21), (22, 22)); s.yol(('mavi', 0), (9, 12), (22, 12)); s.par(E(16, 23.6, 2.5, 2.5), 'kirmizi', 1, .7); s.nok(('krem', 3), (16, 23), (15, 24)); s.par(Q(3.6, 17, 3.4, 9), 'kirmizi', 1.4, .3); s.par(Q(25.4, 17, 3, 9), 'krem', 1.4, .3)
    s.nok(('krem', 3), (12, 8), (13, 8), (18, 8), (19, 8)); return s
@ikon('susturucu')
def sus():
    s = Ikon(); s.par(K(9, 23, 23, 9, 4.8), 'siyah', 4.4, .6, lambda x, y, t: t+np.where(np.floor((x-y)*.7) % 5 < 1, -1, 0)); s.par(K(6.4, 25.6, 8, 24, 3.4), 'metal', 3, .4); s.par(E(24.6, 7.4, 4, 4), 'metal', 1.4, .3); s.par(E(24.8, 7.2, 1.8, 1.8), 'siyah', 0, -1); s.par(K(13, 16, 18, 21, 1), 'bez', 1, .5) ; return s

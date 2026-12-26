"""Mahalle silahları: arbaletler, sıkışınca yapılanlar, sapan, ağ, kalkan, tırpan, satır, dikiş makinesi, körük"""
from ikon_lib import *
from silah import sapla, don, SAP
from ek import ok, yay, kiris
sar = lambda x, y, t: t+np.where(np.floor(x-y) % 3 < 1, -1, 0)
@ikon('zipkinAtici')
def arb2():
    """dal yay, bez sargı: en köylü işi"""
    s = Ikon(); s.par(P(don([(-1, -2), (-1, 3), (6, 2.4), (25, 1.9), (25, -1.9), (6, -2)])), 'ahsap', 2.4, .05, damar((.7, -.7), 4, 1)); s.par(K(*don([(1, .4)])[0], *don([(6, .2)])[0], 2.7), 'bez', 2.4, .3, sar)
    yay(s, 'ip', 21.4, 0, (6.4, 13), 2, damar((.7, .7), 3, .7)); kiris(s, 21.4, (6.4, 13), 10.6, ('ip', 3)); ok(s, 11, 31, 'beton', 'krem')
    for v in (-2.6, 0, 2.6): a = don([(21.4, v)])[0]; s.par(E(*a, 1.4, 1.4), 'bez', 1, .7)
    return s
@ikon('arbalet2')
def arb1():
    """tahta kundak + araba makasından çelik yay"""
    s = Ikon(); s.par(P(don([(-1.5, -2.4), (-1.5, 4), (3, 4.2), (9, 2.2), (25, 1.9), (25, -1.9), (9, -2)])), 'ahsap', 2.4, .3, SAP); s.par(P(don([(-1.5, -2.4), (-1.5, 4), (.6, 4), (.6, -2.4)])), 'siyah', 1, .7)
    yay(s, 'metal', 22, 0, (5.4, 13), 1.75); kiris(s, 22, (5.4, 13), 11); ok(s, 11, 31.5); a, b = don([(22.4, -3), (22.4, 3)]); s.par(K(*a, *b, 1.5), 'ip', 1.2, .5, lambda x, y, t: t+np.where(np.floor(x+y) % 2 < 1, -1, 0)); a, b = don([(8.4, 3), (6.4, 6.4)]); s.par(K(*a, *b, .8), 'metal', .8, .5); return s
@ikon('arbalet3')
def arb3():
    """hurda: boru gövde, dişli kurma kolu, çelik yay"""
    s = Ikon(); s.par(K(*don([(4, 0)])[0], *don([(25, 0)])[0], 2.2), 'metal', 2.2, .1, leke(81, .1, -1)); s.par(P(don([(-1.5, -3), (-1.5, 4.4), (5, 3), (9, 2.2), (9, -2.2), (4, -2.4)])), 'ahsap', 2, .3, SAP); s.par(K(*don([(8, 0)])[0], *don([(10, 0)])[0], 2.7), 'kirmizi', 2, .4)
    yay(s, 'pas', 22, 0, (5, 13), 1.9); kiris(s, 22, (5, 13), 12); ok(s, 12, 31.5); c = don([(13, 5)])[0]; m = halka(*c, 3.6, 1.4)
    for a in range(0, 360, 60): m |= D(c[0]+3.8*math.cos(math.radians(a)), c[1]+3.8*math.sin(math.radians(a)), 2.2, 2, a)
    s.par(m, 'altin', 1.4, .3); s.par(K(*don([(22, -2.6)])[0], *don([(22, 2.6)])[0], 1.6), 'metal', 1.2, .5); return s
@ikon('topuz')
def topuz():
    """dal ucuna geçirilmiş, taş dolu konserve"""
    s = Ikon(); sapla(s, 4.5, 27.5, 20, 12, 1.8, 'ahsap'); s.par(P(don([(16, -5.4), (28, -5.4), (28, 5.4), (16, 5.4)])), 'metal', 4, .1); s.par(P(don([(19, -5.4), (25.6, -5.4), (25.6, 5.4), (19, 5.4)])), 'kirmizi', 4, .25, cizgi=False); a, b = don([(28, -4.4), (28, 4.4)]); s.par(K(*a, *b, 1.8), 'metal', 1.6, .7)
    for u, v in ((29, -2.6), (29.6, 1), (28.6, 3.6)): s.par(E(*don([(u, v)])[0], 2, 1.8), 'beton', 1.6, .6)
    a, b = don([(16.4, -4), (16.4, 4)]); s.par(K(*a, *b, 1), 'ip', 1, .6); s.nok(('metal', 0), (20, 10), (24, 15), (22, 9)); s.nok(('krem', 3), (19, 11), (20, 12), (22, 14)); return s
@ikon('corap')
def corap():
    """içine taş doldurulmuş, ucu düğümlü bez"""
    s = Ikon(); s.par(S([(5, 28), (9, 21), (15, 17), (19, 14)], 1.9, 2.6), 'bez', 2, .3, sar); s.par(P(egri([(16, 15), (16, 8), (21, 3.4), (27.6, 5), (29.6, 11.4), (26, 17), (20, 18.6), (16, 15)])), 'bez', 5, .3, lambda x, y, t: t+np.where(np.floor(x+y) % 6 < 2, -.8, 0)); s.par(E(22, 8.6, 2.6, 2.2), 'bez', 2, .8, cizgi=False); s.par(E(25.6, 12.6, 2.4, 2.2), 'bez', 2, .4, cizgi=False)
    s.par(E(16.6, 16, 2.8, 2.6), 'kirmizi', 1.8, .5); s.par(P((15, 17), (11.4, 14.4), (12.6, 18.6)), 'kirmizi', 0, .6); s.par(P(egri([(24, 5), (27, 4.4), (28, 7.4), (25, 7.6), (24, 5)])), 'beton', 1.6, .7); s.nok(('kirmizi', 2), (27, 12), (28, 11)); return s
@ikon('kiymik')
def kiymik():
    """bez sarılı paslı sac parçası"""
    s = Ikon(); s.par(P(don([(9, -3.6), (14, -4.4), (22, -3.4), (34, 1.6), (20, 3.4), (14, 2.4), (9, 3)])), 'metal', 1.6, .2, leke(83, .08, -1)); s.par(P(don([(14, 2.4), (20, 3.4), (34, 1.6), (21, .6), (12, .6)])), 'metal', 0, 1.2, cizgi=False); s.par(K(*don([(1, 0)])[0], *don([(9, 0)])[0], 3.1), 'bez', 2.6, .3, sar); s.par(S(don([(1, 2), (-1, 5), (2, 7)]), .9), 'bez', .9, .5)
    s.nok(('pas', 2), (15, 12), (16, 12), (14, 14), (19, 9), (12, 15), (18, 13)); s.nok(('pas', 1), (15, 13), (20, 10)); return s
@ikon('sapan')
def sapan():
    s = Ikon(); s.par(S([(16, 29), (16, 20), (10, 14), (8, 6)], 2.3, 1.9), 'ahsap', 2.2, .3, damar((0, 1), 5, .8)); s.par(S([(16, 20), (22, 14), (24, 6)], 2.2, 1.9), 'ahsap', 2.2, .1, damar((0, 1), 5, .8)); s.par(K(16, 22, 16, 28.6, 2.7), 'bez', 2.4, .3, lambda x, y, t: t+np.where(np.floor(y+x*.4) % 3 < 1, -1, 0))
    s.par(S([(8, 7), (11, 13), (15, 17)], .8), 'kirmizi', .7, .6); s.par(S([(24, 7), (21, 13), (17, 17)], .8), 'kirmizi', .7, .3); s.par(E(16, 17, 4, 2.6), 'kahve', 1.6, .6); s.par(E(16, 15.4, 2.6, 2.4), 'beton', 2.2, .6); return s
@ikon('tirpan')
def tirpan():
    s = Ikon(); s.par(S([(6, 29), (13, 19), (22, 7)], 1.6), 'ahsap', 1.6, .3, SAP); s.par(K(12, 21, 16.4, 23.6, 1.2), 'ahsap', 1.2, .5); s.par(P(egri([(23.6, 5), (18, 3), (10, 4.4), (4, 9), (1.6, 15.4), (6.4, 11.6), (12, 9), (18, 8.4), (23, 9.4), (23.6, 5)], 12)), 'metal', 2, .3, leke(71, .06, -1)); s.yol(('metal', 3), (3, 13), (7, 10), (13, 8)); s.par(K(20.6, 8, 23.6, 5, 2.2), 'bez', 2, .3, lambda x, y, t: t+np.where(np.floor(x-y) % 2 < 1, -1, 0)); s.nok(('pas', 2), (15, 5), (16, 6), (9, 7)); return s
@ikon('ag')
def ag():
    s = Ikon(); g = P(egri([(16, 3), (12, 9), (5, 18), (2.6, 26), (9, 28.6), (16, 27.6), (23, 28.6), (29.4, 26), (27, 18), (20, 9), (16, 3)], 12)); a = np.arctan2(X-16, Y-1); r = np.hypot(X-16, Y-1)
    m = g & ((np.abs(((a*9/1.2) % 1)-.5) > .36) | (np.abs(((r/4.4) % 1)-.5) > .34)); s.par(m, 'ip', 0, .5, cizgi=False); s.par(halka(16, 4, 2.4, 1), 'ip', 1, .7)
    for x, y in ((3.4, 26), (9.4, 28.6), (16, 27.8), (22.8, 28.6), (28.8, 26)): s.par(E(x, y, 1.9, 1.7), 'siyah', 1.4, .9)
    s.par(S([(16, 3), (20, 1.6), (26, 4), (29, 2)], .7), 'ip', .7, .3); return s
@ikon('kalkan')
def kalkan():
    s = Ikon(); s.par(E(16, 16, 13.6, 13.6), 'metal', 3, .0, leke(72, .04, -1)); s.par(halka(16, 16, 10, 9), 'metal', 0, -.7, cizgi=False); s.par(E(16, 16, 5, 5), 'kirmizi', 3, .3); s.par(E(16, 16, 2.2, 2.2), 'metal', 1.8, .7)
    for a in range(20, 380, 60): s.nok(('metal', 3), (int(16+11.6*math.cos(math.radians(a))), int(16+11.6*math.sin(math.radians(a)))))
    s.yol(('metal', 0), (22, 8), (25, 12)); s.yol(('metal', 0), (23, 8), (26, 11)); s.par(E(9, 23, 2, 1.4), 'pas', 0, .4, cizgi=False); s.nok(('kirmizi', 1), (8, 11), (9, 11), (9, 12), (10, 13)); return s
@ikon('satir')
def satir():
    s = Ikon(); sapla(s, 4.5, 27.5, 13, 19, 2.2, 'ahsap', None); s.par(P(don([(11, -4), (13, -9.4), (30, -9.4), (31, -7), (31, 3), (12, 3)])), 'metal', 1.4, .2, leke(73, .05, -1)); s.par(P(don([(13, -9.4), (30, -9.4), (31, -7), (12.4, -7)])), 'metal', 0, 1.2, cizgi=False); s.kes(E(*don([(27.4, .4)])[0], 1.3, 1.3)); s.nok(('ip', 3), (8, 24), (11, 21)); s.nok(('kirmizi', 2), (13, 10), (14, 9), (15, 9), (12, 12)); return s
@ikon('civiAtar')
def dikis():
    s = Ikon(); s.par(P((3, 21), (24, 21), (24, 25), (3, 25)), 'ahsap', 1, .4, damar((1, 0), 5, .8)); s.par(P((6, 25), (12, 25), (10.6, 30.4), (5, 30.4)), 'ahsap', 1.6, .1)                      # tabla + kabza
    s.par(P(egri([(16, 21), (15, 14), (11, 13), (6, 13.6), (4, 11), (5, 7.6), (12, 7), (20, 7.4), (23, 11), (23, 21), (16, 21)], 10)), 'siyah', 3, .5); s.yol(('altin', 2), (8, 10), (14, 9), (18, 11)); s.yol(('altin', 2), (19, 14), (20, 18)); s.nok(('altin', 3), (12, 10), (10, 9))
    s.par(E(25.6, 11.6, 4.6, 4.8), 'metal', 1.4, .3); s.par(E(25.6, 11.6, 2, 2.1), 'siyah', 1, .4); s.par(K(26, 11, 29.6, 7.4, .8), 'ahsap', .8, .9); s.par(Q(1.4, 14.6, 9, 3), 'metal', 1, .5); s.par(P((1.4, 14.6), (-1, 16), (1.4, 17.6)), 'metal', 0, .9); s.par(Q(9, 2.6, 3.4, 4.6), 'kirmizi', 1.4, .5); s.par(Q(8.4, 2, 4.6, 1.4) , 'ahsap', 0, .6); return s
@ikon('alevAtar')
def koruk():
    """mangal körüğü: iki tahta kapak, arada deri kıvrım, demir ağız, köz"""
    s = Ikon(); s.par(P(don([(3, 2), (-2, 9), (1, 11), (7, 5)])), 'ahsap', 1.8, .2); s.par(P(don([(3, -2), (-2, -9), (1, -11), (7, -5)])), 'ahsap', 1.8, .5)
    s.par(P(egri(don([(3, 0), (6, 7.6), (13, 8.4), (20, 3), (20, -3), (13, -8.4), (6, -7.6), (3, 0)]), 12)), 'pas', 3, .2, lambda x, y, t: t+np.where(np.floor((x+y)*.7) % 3 < 1, -1.2, .2))
    s.par(P(egri(don([(4, -3.4), (7, -8.6), (13, -9.4), (20, -3.6), (13, -4.4), (4, -3.4)]), 12)), 'ahsap', 1.6, .7); s.par(P(egri(don([(4, 3.4), (7, 8.6), (13, 9.4), (20, 3.6), (13, 4.4), (4, 3.4)]), 12)), 'ahsap', 1.6, 0)
    s.par(P(don([(19, -2.6), (26, -1.5), (26, 1.5), (19, 2.6)])), 'metal', 1.6, .3); [s.nok(('altin', 3), tuple(int(q) for q in p)) for p in don([(8, -7), (13, -7), (8, 7), (13, 7)])]
    s.par(P(egri(don([(26, 0), (28, -3.4), (34, -2.6), (31.6, 0), (34, 3), (28, 3.2), (26, 0)]), 10)), 'turuncu', 1.6, .8); [s.nok(('altin', 3), tuple(int(q) for q in p)) for p in don([(28, 0), (29, -1), (32, -5), (31, 5), (34.6, 0)])]; return s
@ikon('nester')
def nester():
    """doktorun neşteri: çelik sap, kısa kavisli ağız, sargı bezi"""
    s = Ikon(); s.par(K(*don([(0, 0)])[0], *don([(18, 0)])[0], 1.9), 'metal', 1.8, .2); [s.nok(('metal', 0), tuple(int(q) for q in p)) for p in don([(4, .4), (7, .4), (10, .4)])]
    s.par(P(egri(don([(17, -2.2), (22, -3.4), (29, -2.4), (33, 1.4), (26, 2.4), (17, 2.2), (17, -2.2)]), 12)), 'metal', 1.4, .8); s.par(P(don([(22, 1.4), (33, 1.4), (26, 2.5), (18, 2.4)])), 'krem', 0, .8, cizgi=False)
    s.par(K(*don([(1, 0)])[0], *don([(8, 0)])[0], 2.7), 'bez', 2.2, .3, sar); s.nok(('kirmizi', 2), *[tuple(int(q) for q in p) for p in don([(3, -1), (4, 0), (3, 1), (2, 0), (3, 0)])]); return s
@ikon('cekic')
def cekic():
    """usta çekici: ağır baş, tırnaklı arka, ip sarılı sap"""
    s = Ikon(); sapla(s, 4.5, 27.5, 22, 10, 2.1, 'ahsap', 'ip'); s.par(P(don([(20, -9), (27, -9), (28, 4), (19.4, 4)])), 'metal', 2.6, .1, leke(91, .06, -1)); s.par(P(don([(19, -11.4), (28, -11.4), (28, -8), (19, -8)])), 'metal', 1.6, .7)
    s.par(P(egri(don([(21, 3), (27.4, 3), (25.6, 9), (20, 13), (22, 8), (21, 3)]), 10)), 'metal', 1.6, .3); s.par(P(don([(21.6, -1.6), (26, -1.6), (26, 1.8), (21.6, 1.8)])), 'altin', 1, .5, cizgi=False); return s
@ikon('sungu')
def sungu():
    """onbaşının tüfeği: mermisi bitmiş, ucunda süngü"""
    s = Ikon(); s.par(P(don([(-2, -2), (-2, 5), (4, 4.4), (9, 2), (21, 1.7), (21, -1.7), (7, -1.8)])), 'ahsap', 2.2, .3, SAP); s.par(K(*don([(9, -1.8)])[0], *don([(25, -1.6)])[0], 1.1), 'siyah', 1.1, .7); s.par(P(don([(9, 1), (13, 1), (12.4, 5), (9.6, 5)])), 'siyah', 1, .4)
    s.par(P(don([(24, -2.4), (27, -2.2), (39, -.6), (27, 1.4), (24, 1.2)])), 'metal', 1.4, .5); s.par(P(don([(27, -1), (39, -.6), (27, 1.4)])), 'krem', 0, .7, cizgi=False); a, b = don([(17, -2.4), (17, 2.4)]); s.par(K(*a, *b, 1.1), 'bez', 1, .5); return s

@ikon('kunye7')
def kunye7():
    """vanadan sökülen pirinç künye: 7"""
    s = Ikon(); s.par(S([(11, 3), (15, 7), (18, 4), (16, 1.6), (12, 2), (11, 3)], .8), 'metal', .8, .5); s.par(E(16, 18.4, 11.4, 11.4), 'altin', 4, .1, leke(77, .07, -1)); s.par(halka(16, 18.4, 9.6, 8.6), 'altin', 0, -.9, cizgi=False); s.kes(E(15.6, 8.8, 1.3, 1.3))
    s.par(Q(11, 13, 9.4, 2.6) | P((17.6, 15), (20.4, 15), (16, 25), (13, 25)), 'altin', 0, -1.6, cizgi=False); s.nok(('altin', 3), (9, 13), (10, 12), (8, 15), (11, 11)); s.nok(('pas', 1), (23, 23), (24, 22), (22, 24), (8, 22)); return s
@ikon('zipkinSu')
def zipkinSu():
    """dalgıç zıpkını"""
    s = Ikon(); s.par(K(*don([(-3, 0)])[0], *don([(24, 0)])[0], 1.7), 'ahsap', 1.7, .3, SAP); s.par(K(*don([(4, 0)])[0], *don([(11, 0)])[0], 2.2), 'bez', 2, .3, sar)
    s.par(P(don([(24, -1), (34, 0), (24, 1)])), 'metal', .8, .8)
    for k in (-1, 1): s.par(S(don([(23, 0), (24.6, k*4.4), (30, k*4.6)]), .9), 'metal', .9, .5); s.par(P(don([(28.6, k*3.2), (33, k*4.6), (28.6, k*6)])), 'metal', .6, .9)
    s.par(K(*don([(21.4, 0)])[0], *don([(24, 0)])[0], 2.5), 'altin', 1.6, .4); return s
@ikon('yaba')
def yaba():
    s = Ikon(); s.par(K(3.4, 28.6, 19, 13, 1.5), 'ahsap', 1.5, .3, SAP); s.par(S([(13.4, 9.4), (18.4, 13), (22.4, 18.6)], 2.1), 'metal', 1.8, .1)
    for a, b in (((13.6, 9.8), (22.6, 1.8)), ((18, 13.8), (28, 4)), ((22.2, 18.2), (30.2, 9.4))): s.par(K(*a, *b, 1.35, .6), 'metal', 1.3, .5)
    s.par(K(17, 15, 20, 12, 2), 'pas', 1.8, .3); s.nok(('pas', 2), (16, 11), (20, 16), (24, 12)); return s
@ikon('nacak')
def nacak():
    s = Ikon(); s.par(K(6, 28, 21, 8, 1.7), 'ahsap', 1.7, .35, SAP); s.par(P(egri([(14, 9), (18, 3), (25, 2.4), (30, 7), (29.6, 14.4), (24.4, 12.4), (20.6, 14), (14, 9)], 12)), 'metal', 2.4, .15, leke(17, .06, -1))
    s.yol(('metal', 3), (25, 3), (29, 8), (29, 13)); s.par(K(8, 25.4, 11.4, 21, 2.2), 'kirmizi', 2, .3, lambda x, y, t: t+np.where(np.floor(x-y) % 3 < 1, -1, 0)); s.nok(('pas', 2), (19, 8), (22, 6)); return s
@ikon('bola')
def bola():
    s = Ikon(); s.par(S([(16, 14), (11, 17), (8, 22)], .9), 'ip', .9, .5); s.par(S([(16, 14), (22, 15), (25, 20)], .9), 'ip', .9, .5); s.par(S([(16, 14), (17, 9), (15, 6)], .9), 'ip', .9, .5)
    for x, y, r in ((8, 24, 5), (25, 23, 4.6), (15, 6, 4.4)): s.par(E(x, y, r, r*.94), 'beton', r*.8, .3, leke(int(x), .1, -1)); s.par(S([(x-r*.8, y+.6), (x, y-1.4), (x+r*.8, y+.6)], .8), 'ip', .8, .4)
    s.par(E(16, 14, 2.4, 2.2), 'ip', 2, .7); return s
@ikon('kanca')
def kanca():
    s = Ikon(); s.par(halka(11, 21, 9, 6.4, 7.6), 'ip', 1.6, .4, lambda x, y, t: t+np.where(np.floor(x+y) % 3 < 1, -1, 0)); s.par(halka(12, 22, 6.6, 4.2, 5.4), 'ip', 1.4, .2, lambda x, y, t: t+np.where(np.floor(x-y) % 3 < 1, -1, 0)); s.par(S([(17, 16), (20, 13), (21, 10)], 1.1), 'ip', 1, .5)
    s.par(K(20.6, 11, 24, 5.4, 1.5), 'metal', 1.4, .4)
    for p in ([(24, 5.4), (29.4, 5), (30, 10.4)], [(23.6, 5), (22, 1.6), (17, 3.4)], [(24, 5), (26.6, 8), (24.4, 12.4)]): s.par(S(p, 1.3, .6), 'metal', 1.2, .5)
    s.nok(('pas', 2), (26, 5), (22, 8)); return s

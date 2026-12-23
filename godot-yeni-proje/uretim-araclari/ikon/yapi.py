from ikon_lib import *
from malzeme import tahta
yat = damar((1, 0), 5, .8); dike = damar((0, 1), 5, .8)
def civ(s, *p): [s.nok(('metal', 3), a) for a in p]
@ikon('ib_alarm')
def alarm():
    s = Ikon(); s.par(K(4, 29, 5, 7, 1.4), 'ahsap', 1.3, .3); s.par(K(28, 29, 27, 7, 1.4), 'ahsap', 1.3, .1); s.yol(('metal', 3), (5, 9), (10, 11), (16, 12), (22, 11), (27, 9))        # ipe asılı tenekeler
    for x, y, r in ((9.4, 13, 'metal'), (16, 14.6, 'kirmizi'), (22.6, 13, 'metal')): s.yol(('ip', 3), (int(x), int(y)-2), (int(x), int(y))); s.par(Q(x-2.7, y, 5.4, 8), r, 2.6, .3); s.par(E(x, y+.4, 2.7, 1.1), 'metal', 0, 1.1); s.nok(('pas', 2), (int(x+1), int(y+6)))
    s.yol(('altin', 3), (4, 3), (2, 1)); s.yol(('altin', 3), (16, 5), (16, 2)); s.yol(('altin', 3), (27, 3), (29, 1)); s.yol(('altin', 3), (10, 5), (9, 3)); s.yol(('altin', 3), (22, 5), (23, 3)); return s
def ev(s, duvar, cati, doku=None, dd=None, kat=.4):
    s.par(P((4, 15), (18, 17), (18, 29), (4, 26)), duvar, 0, kat, doku); s.par(P((18, 17), (28, 13), (28, 25), (18, 29)), duvar, 0, kat-1, doku); s.par(P((1.6, 15), (9, 5), (25, 3), (18.6, 17.6)), cati, 0, .6, dd); s.par(P((18.6, 17.6), (25, 3), (30.4, 13)), cati, 0, -.6, dd)
@ikon('ib_baraka', 'ib_kulube')
def baraka(ad):
    s = Ikon()
    if ad == 'ib_baraka':                                # tahta + oluklu sac
        ev(s, 'ahsap', 'pas', lambda x, y, t: t+np.where(np.floor(x) % 3 < 1, -1, 0), lambda x, y, t: t+np.where(np.floor(x+y*.35) % 3 < 1, -1, 0)); s.par(P((7, 18), (12, 18.6), (12, 27.6), (7, 26.6)), 'kahve', 0, 0); s.nok(('altin', 3), (10, 23)); s.par(P((21, 18), (25, 16.4), (25, 20.4), (21, 22)), 'altin', 0, .9); s.yol(('kahve', 0), (23, 17), (23, 21)); s.par(D(15, 9, 6, 4, -8), 'metal', 0, .5); return s
    ev(s, 'ip', 'zeytin', lambda x, y, t: t+np.where(np.floor(y-x*.14) % 3 < 1, -1, 0)); s.par(P((7, 18), (12, 18.6), (12, 27.6), (7, 26.6)), 'kahve', 0, 0); s.nok(('altin', 3), (10, 23)); s.par(P((21, 18), (25, 16.4), (25, 20.4), (21, 22)), 'altin', 0, .9); return s
@ikon('ib_tasev')
def tasev():
    s = Ikon(); s.par(Q(21, 1.4, 4.4, 7), 'beton', 1, .2); ev(s, 'beton', 'kirmizi', lambda x, y, t: t+np.where((np.floor(y-x*.14) % 4 < 1) | (np.floor(x+np.floor((y-x*.14)/4)*3) % 6 < 1), -1, 0), lambda x, y, t: t+np.where(np.floor(y+x*.1) % 3 < 1, -1, 0), .7)
    s.par(P((7, 18), (12, 18.6), (12, 27.6), (7, 26.6)), 'ahsap', 0, 0); s.nok(('altin', 3), (10, 23)); s.par(P((21, 18), (25, 16.4), (25, 20.4), (21, 22)), 'mavi', 0, 1.2); s.yol(('krem', 3), (23, 17), (23, 21)); return s
def bari(s, r, kat, d):
    for x in (6, 22.6): s.par(P((x, 6), (x+1.8, 3), (x+3.6, 6), (x+3.6, 29), (x, 29)), 'ahsap', 1.4, -.1, dike)
    for i, (y, a) in enumerate(((10, -4), (17, 3), (24, -2))): s.par(D(16, y, 28, 5, a), r, 1.4, kat, d)
@ikon('ib_barikat')
def barikat():
    s = Ikon(); bari(s, 'ahsap', .5, yat); s.par(D(16, 17, 28, 3.6, -34), 'ahsap', 1.2, .2, damar((.8, -.55), 5, .8)); civ(s, (7, 10), (24, 9), (7, 24), (24, 24), (7, 22), (25, 11)); return s
@ikon('ib_barikat3')
def barikat3():
    s = Ikon(); bari(s, 'metal', .1, leke(44, .08, -1)); civ(s, (7, 10), (24, 9), (7, 16), (24, 18), (7, 24), (24, 24)); [s.nok(('pas', 2), p) for p in ((12, 11), (13, 11), (18, 19), (19, 19), (12, 25), (20, 24))]
    for x in range(3, 30, 4): s.par(P((x-1, 6.8), (x+.6, 2.6), (x+2, 6.8)), 'metal', 0, .6)
    return s
@ikon('ib_cit')
def cit():
    s = Ikon(); [s.par(D(16, y, 29, 3, a), 'ahsap', 1.2, .1, yat) for y, a in ((13, -2), (22, 2))]
    for i, x in enumerate((3, 9.4, 16, 22.6)): y = (5, 7, 4.4, 6)[i]; s.par(P((x, y+3), (x+2.6, y), (x+5, y+3), (x+5, 28), (x, 28)), 'ahsap', 1.5, .5-(i % 2)*.3, dike); civ(s, (int(x+2), 13), (int(x+2), 22))
    return s
@ikon('ib_bostan')
def bostan():
    s = Ikon(); s.par(P((1.6, 20), (11, 14), (30.4, 18), (21, 26)), 'kahve', 0, .2, lambda x, y, t: t+np.where(np.floor(x*.5+y*1.1) % 4 < 1, -1, 0)); s.par(P((1.6, 20), (21, 26), (21, 29.6), (1.6, 23.6)), 'ahsap', 0, .6, yat); s.par(P((21, 26), (30.4, 18), (30.4, 21.6), (21, 29.6)), 'ahsap', 0, -.4)
    def bit(x, y, k): s.par(E(x-2.4*k, y-4*k, 2.9*k, 1.7*k, 35), 'yaprak', 1.6, .4); s.par(E(x+2.4*k, y-4*k, 2.9*k, 1.7*k, -35), 'yaprak', 1.6, .2); s.par(E(x, y-6.6*k, 1.8*k, 3*k), 'yaprak', 1.6, .6)
    bit(12, 17, 1); bit(20.6, 18, 1); bit(9, 22, 1.1); s.par(E(17, 21.6, 2.7, 2.6), 'kirmizi', 2.4, .8); s.nok(('yaprak', 3), (17, 19), (16, 19)); s.par(E(21.6, 23, 2.2, 2.1), 'kirmizi', 2, .6); s.nok(('yaprak', 3), (21, 21)); return s
@ikon('ib_kamp')
def kamp():
    s = Ikon()
    for x, y in ((4, 24), (8.6, 27), (16, 28.4), (23.4, 27), (28, 24)): s.par(E(x, y, 2.9, 2.2), 'beton', 2, .3)
    s.par(K(7, 25, 23, 21, 1.9), 'ahsap', 1.8, .2, yat); s.par(K(25, 25, 9, 21, 1.9), 'ahsap', 1.8, .1, yat); s.par(P(egri([(16, 25), (9, 22), (8, 15), (12, 11), (12.6, 6), (16.6, 1.6), (18, 7.6), (21, 9.6), (24.4, 16), (22.4, 22.6), (16, 25)])), 'turuncu', 3, .5); s.par(P(egri([(16, 24.4), (11.6, 21), (12.4, 15.6), (16, 10), (19, 15), (20.4, 20.6), (16, 24.4)])), 'altin', 2.6, .9, cizgi=False); s.par(E(16, 21, 2.2, 2.6), 'krem', 0, 1, cizgi=False); s.nok(('altin', 3), (7, 8), (24, 5), (22, 3)); return s
@ikon('ib_kapan')
def kapan():
    s = Ikon(); s.par(halka(16, 19, 13.4, 10.6, 8.4), 'metal', 1.3, .2, leke(45, .1, -1)); s.par(D(16, 19, 26, 2, 0), 'pas', .8, .3); s.par(E(16, 19, 4, 2.6), 'metal', 1.4, .5)
    for a in range(200, 345, 20): x, y = 16+12*math.cos(math.radians(a)), 19+7.4*math.sin(math.radians(a)); s.par(P((x-1.7, y+1), (x+(16-x)*.05, y-5.6), (x+1.7, y+1)), 'metal', 0, .9)
    for a in range(20, 165, 20): x, y = 16+12*math.cos(math.radians(a)), 19+7.4*math.sin(math.radians(a)); s.par(P((x-1.8, y+1), (x+(16-x)*.05, y-6), (x+1.8, y+1)), 'metal', 0, .5)
    s.par(S([(28, 21), (30, 25), (26, 28.6), (22, 29)], .9), 'pas', .9, .5, lambda x, y, t: t+np.where(np.floor(x+y) % 3 < 1, -1, 0)); return s
@ikon('ib_kumes')
def kumes():
    s = Ikon(); s.par(Q(5, 26, 2.4, 4) | Q(22, 27, 2.4, 3.4), 'ahsap', 1, 0); s.par(P((4, 14), (25, 14), (25, 27), (4, 27)), 'ahsap', 1, .3, dike); s.par(P((1.6, 15), (7, 5), (24, 5), (29, 15)), 'pas', 1, .4, lambda x, y, t: t+np.where(np.floor(x) % 3 < 1, -1, 0)); s.par(E(11, 21, 4.4, 4.8), 'kahve', 0, -1); s.par(E(11, 22.6, 2.6, 2.6), 'krem', 2, .6); s.par(E(12.6, 19.6, 1.8, 1.8), 'krem', 1.4, .8, cizgi=False); s.nok(('kirmizi', 3), (12, 17), (13, 17)); s.nok(('altin', 3), (14, 19)); s.nok('#1f1a17', (13, 19))
    s.par(Q(17, 17, 7, 6), 'siyah', 0, 0, lambda x, y, t: t+np.where((np.floor(x+y) % 3 < 1) | (np.floor(x-y) % 3 < 1), 2.4, 0)); s.par(P((13, 26), (17, 26), (22, 30.4), (17, 30.4)), 'ip', 0, .3, lambda x, y, t: t+np.where(np.floor(y) % 2 < 1, -1, 0)); return s
@ikon('ib_masa')
def masa():
    s = Ikon(); s.par(Q(4, 17, 3.4, 12.6) | Q(24.6, 17, 3.4, 12.6), 'ahsap', 1.4, .1, dike); s.par(Q(6, 23, 20, 2.4), 'ahsap', 1, -.2); s.par(P((5, 10), (27, 10), (30.4, 16), (1.6, 16)), 'ahsap', 0, 1, yat); s.par(Q(1.6, 16, 28.8, 3), 'ahsap', 1, 0, yat)
    s.par(Q(20, 11, 7, 3), 'metal', 1, .2); s.par(Q(19.4, 7, 2.6, 6), 'metal', 1, .5); s.par(Q(25, 7, 2.6, 6), 'metal', 1, .3); s.yol(('metal', 3), (27, 9), (30, 9)); s.par(K(6, 13.6, 13, 9, 1), 'ahsap', 1, .7); s.par(D(13.6, 8.4, 3.4, 6.4, -34), 'metal', 1.4, .5); s.nok(('metal', 3), (16, 14), (17, 14)); return s
def sandik(s, r, kat, bant):
    s.par(P((3, 15), (22, 15), (22, 28), (3, 28)), r, 1.4, kat, yat); s.par(P((22, 15), (29, 11), (29, 24), (22, 28)), r, 0, kat-1, yat); s.par(P(egri([(3, 15.6), (4, 10), (10, 6), (28, 5.6), (29, 11), (22, 15.6), (3, 15.6)], 12)), r, 3, kat+.5, yat)
    for x in (5, 17.6): s.par(Q(x, 15, 2.6, 13), bant, 1, .4); s.par(P((x, 15), (x+3, 7.2), (x+5.6, 7), (x+2.6, 15)), bant, 1, .8)
    s.yol(('kahve', 0), (3, 15), (22, 15)); s.par(Q(10.6, 13, 4, 5), 'altin', 1.2, .3); s.nok('#1f1a17', (12, 15), (12, 16))
@ikon('ib_sandik', 'ib_sandik2')
def sand(ad):
    s = Ikon()
    if ad == 'ib_sandik': sandik(s, 'ahsap', .3, 'kahve'); return s
    sandik(s, 'zeytin', .2, 'metal'); s.par(Q(3, 25.4, 19, 2.4), 'metal', 1, .3); civ(s, (4, 26), (9, 26), (14, 26), (20, 26)); return s
@ikon('ib_toplayici')
def top():
    s = Ikon(); s.par(P((2, 4), (30, 4), (22, 12), (10, 12)), 'mavi', 2, .3); s.par(E(16, 4.6, 13.6, 2.6), 'mavi', 0, -.8); s.par(Q(8, 13, 16, 16) | E(16, 29, 8, 1.8), 'mavi', 6, .1, lambda x, y, t: t+np.where(np.isin(np.floor(y), (17, 24)), -1, 0)); s.par(E(16, 13, 8, 2.4), 'mavi', 1, .8); s.par(E(16, 13.2, 6, 1.4), 'cam', 0, .6, cizgi=False); s.par(Q(14.4, 10, 3.2, 3), 'metal', 1, .5); s.par(Q(22.6, 24, 5, 2.4), 'metal', 1, .5); s.par(E(27.4, 29, 1.2, 1.5), 'cam', 1, 1)
    for x, y in ((7, 0), (16, 1), (25, 0)): s.nok(('mavi', 3), (x, y), (x-1, y+1))
    return s
@ikon('ib_tuzak')
def tuzak():
    s = Ikon(); s.par(P((1.6, 21), (8, 16), (30.4, 16), (25, 21)), 'ahsap', 0, .3, yat); s.par(P((1.6, 21), (25, 21), (25, 27), (1.6, 27)), 'ahsap', 1, .1, yat); s.par(P((25, 21), (30.4, 16), (30.4, 22), (25, 27)), 'ahsap', 0, -.7)
    for x, y in ((11, 18), (18, 18), (25, 18), (6, 20.6), (13, 20.6), (20, 20.6)): s.par(P((x-1.9, y), (x-.2, y-12.6), (x+1.9, y)), 'metal', 1.4, .5)
    s.nok(('kirmizi', 2), (13, 9), (13, 10), (12, 11), (13, 11)); s.nok(('kirmizi', 1), (13, 12), (13, 13), (25, 8), (25, 9)); return s
@ikon('ib_yatak')
def yatak():
    s = Ikon(); s.par(Q(2, 24, 2.6, 6) | Q(21, 27, 2.6, 3.4) | Q(27.6, 20, 2.4, 6), 'ahsap', 1, 0); s.par(P((2, 10), (10, 6), (10, 18), (2, 25)), 'ahsap', 1.4, .4, dike); s.par(P((4, 19), (11, 14.4), (30, 17), (24, 23)), 'krem', 0, .8); s.par(P((4, 19), (24, 23), (24, 28), (4, 24.6)), 'ahsap', 0, .2, yat); s.par(P((24, 23), (30, 17), (30, 22.6), (24, 28)), 'ahsap', 0, -.7)
    s.par(P(egri([(12, 20.8), (17, 14.6), (30, 16.6), (30.4, 19), (24.6, 25), (12, 22.6), (12, 20.8)], 10)), 'mavi', 2.4, .2, lambda x, y, t: t+np.where(np.floor(x+y*.8) % 5 < 1, .9, 0)); s.par(P(egri([(5, 18.4), (8.6, 14), (13.6, 14.6), (11, 19.4), (5, 18.4)])), 'krem', 2, .7); return s

"""Yol araçlarının döngüleri (arac_<ad>.wav, dikişsiz) ve yeni fırlatmalıkların, boss'ların sesleri (sfx_<ad>_<n>.mp3). Kayıt değil, üretilir (telifsiz)."""
import re, wave, subprocess, os, sys
K = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'silah_sesleri.py')).read()
exec(K[:K.index('def sapan')])          # bant, alt, kat, mod, tik, vuus, son
CIK = sys.argv[1] if len(sys.argv) > 1 else '../varliklar/ses'; SL = 22050
def dongu(ad, s, vurus, taban=None, g=.8):
    """vurus: [(zaman, dizi, güç)] sona taşan kısım başa döner -> dikiş duyulmaz"""
    n = int(s*SR); y = np.zeros(n)
    for b, x, v in vurus:
        i = (np.arange(len(x))+int(b*SR)) % n; np.add.at(y, i, x*v)
    if taban is not None:
        m = int(.4*SR); x = taban(n+m); x[:m] = x[:m]*np.sqrt(np.linspace(0, 1, m))+x[n:n+m]*np.sqrt(np.linspace(1, 0, m)); y += x[:n]
    y = np.tanh(y/max(abs(y).max(), 1e-6)*1.4); y = y/abs(y).max()*g
    N = int(s*SL); y = np.interp(np.arange(N)/SL, np.arange(n+1)/SR, np.append(y, y[0]))
    w = wave.open(f'{CIK}/arac_{ad}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SL); w.writeframes((y*32000).astype('<i2').tobytes()); w.close()
def pat(f, d, gur, a, b, s=.16):   # silindirde patlama: alçak vuruş + egzoz gürültüsü
    t = t_(s); return np.sin(2*np.pi*f*t*(1-.9*t))*np.exp(-t/d)+bant(R.randn(len(t)), a, b)*np.exp(-t/(d*.7))*gur
# motor: tek silindir, saniyede 22 patlama, hafif düzensiz
dongu('moto', 2., [(i/22+R.uniform(-.0012, .0012), pat(92*(1+.05*(i % 2)), .022, .9, 180, 2600, .09), .8+.35*(i % 2)+R.uniform(-.08, .08)) for i in range(44)], lambda n: bant(R.randn(n), 900, 4200)*.05)
# traktör: tok tok, saniyede 7
dongu('traktor', 2., [(i/7+R.uniform(-.004, .004), pat(58, .05, .8, 90, 900, .22), 1+R.uniform(-.12, .12)) for i in range(14)]+[(i/14+.03, mod(.05, [640, 1130], [.012, .008]), .16) for i in range(28)], lambda n: alt(R.randn(n), 160)*.5)
# drezin: ray aralığı tak-tak, kol gıcırtısı
def gic(f): t = t_(.42); return np.sin(2*np.pi*np.cumsum(f*(1+.10*np.sin(2*np.pi*2.2*t)))/SR+3*np.sin(2*np.pi*f*.5*t))*np.sin(np.pi*t/.42)**2
dongu('ray', 2.4, [(b, mod(.12, [310, 720, 1540, 2700], [.05, .035, .02, .012])+np.pad(tik(.02, 500, 5000), (0, int(.12*SR)-int(.02*SR))), g) for b, g in ((0, 1.), (.13, .8), (1.2, 1.), (1.33, .8))]+[(.35, gic(520), .28), (1.55, gic(470), .26)], lambda n: bant(R.randn(n), 120, 700)*.16)
# bisiklet: zincir tıkırtısı, lastik hışırtısı
dongu('bisiklet', 2., [(i/16, tik(.012, 2400, 8000), .5+.2*(i % 4 == 0)) for i in range(32)]+[(.5, gic(900), .06), (1.5, gic(860), .05)], lambda n: bant(R.randn(n), 400, 2200)*.10, .55)
# teleferik: makara uğultusu, direkten geçerken takırtı, halat iniltisi
dongu('teleferik', 3., [(i/3., mod(.3, [74, 148, 222], [.2, .14, .1]), .25) for i in range(9)]+[(1.1+q*.09, mod(.1, [420, 980, 1900], [.04, .025, .012]), .5) for q in range(4)]+[(2.1, gic(230), .3)], lambda n: alt(R.randn(n), 240)*.35+np.sin(2*np.pi*110*np.arange(n)/SR)*.06, .7)
def boy(s): return np.zeros(int(s*SR))
def yaba(k): y = boy(.5); kat(y, vuus(.42, 180*k, 900*k, .4), 0, 1.); [kat(y, mod(.16, [2300*k*(1+.07*i), 4100*k], [.05, .03]), .05+.012*i, .10) for i in range(3)]; return son(y)
def nacak(k): y = boy(.62); [kat(y, vuus(.15, 420*k, 2300*k, .5), .115*i, 1-.17*i) for i in range(5)]; return son(y)
def bola(k): y = boy(.7); [kat(y, vuus(.12, 260*k, 1300*k, .5), .082*i, .5+.1*i) for i in range(7)]; return son(y)
def bolasar(k): y = boy(.5); [kat(y, bant(R.randn(int(.05*SR)), 900, 4200)*np.hanning(int(.05*SR)), .045*i, .8) for i in range(5)]; kat(y, pat(75*k, .05, .7, 100, 900, .2), .24, 1.5); [kat(y, tik(.015, 900, 4000), .28+.06*i, .4) for i in range(3)]; return son(y)
def zincir(n, s, k): 
    y = boy(s+.2)
    for i in range(n): kat(y, mod(.07, [1900*k*(1+R.uniform(-.12, .12)), 3300*k, 5200*k], [.02, .013, .008]), s*i/n+R.uniform(0, .01), R.uniform(.35, .8))
    return y
def kanca(k): y = zincir(15, .42, k); kat(y, vuus(.38, 300*k, 1400*k, .4), 0, .7); return son(y)
def cek(k): y = zincir(22, .4, k*.85); kat(y, bant(R.randn(int(.4*SR)), 150, 800)*np.linspace(.2, 1, int(.4*SR)), 0, .4); return son(y)
def duduk(k): t = t_(.95); f = 2550*k*(1+.035*np.sin(2*np.pi*28*t)); y = np.sin(2*np.pi*np.cumsum(f)/SR)*(.7+.3*np.sin(2*np.pi*28*t))+bant(R.randn(len(t)), 2000, 6000)*.12; return son(y*np.minimum(1, t/.03)*np.minimum(1, (.95-t)/.1))
def buhar(k): t = t_(2.3); x = bant(R.randn(len(t)), 1400*k, 9000)*.8+bant(R.randn(len(t)), 200, 900)*.3; return son(x*np.minimum(1, t/.05)*np.exp(-np.maximum(0, t-1.4)/.35))
def yildirim(k): y = boy(1.7); [kat(y, tik(.05, 600, 9000), b, g) for b, g in ((0, 1.), (.03, .8), (.075, .9), (.13, .5), (.2, .35))]; t = t_(1.6); kat(y, alt(R.randn(len(t)), 190*k)*np.exp(-t/.5)*np.minimum(1, t/.02), .04, 3.2); return son(y)
def serum(k): y = boy(.8); kat(y, mod(.4, [880*k, 1730*k, 2900*k], [.12, .08, .05]), 0, .8); [kat(y, mod(.12, [f*k, f*1.7*k], [.03, .02]), b, .5) for b, f in ((.12, 3900), (.17, 5200), (.21, 4500), (.3, 6100), (.36, 4900))]; kat(y, pat(90, .04, .8, 200, 1500, .15), .1, .8); return son(y)
def levha(k): y = boy(1.1); kat(y, mod(1., [210*k, 497*k, 870*k, 1390*k, 2210*k], [.3, .24, .16, .1, .06]), 0, 1.); kat(y, mod(.5, [260*k, 610*k, 1210*k], [.12, .1, .06]), .42, .55); kat(y, tik(.03, 400, 6000), 0, 1.); return son(y)
for ad, f in dict(yaba=yaba, nacak=nacak, bolaDon=bola, bolaSar=bolasar, kancaAt=kanca, kancaCek=cek, duduk=duduk, buhar=buhar, yildirim=yildirim, serumKir=serum, levha=levha).items():
    for i, k in enumerate((.94, 1.07) if ad not in ('duduk', 'buhar') else (1.,)):
        y = (f(k)*32000).astype('<i2'); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-b:a', '48k', f'{CIK}/sfx_{ad}_{i}.mp3'], input=y.tobytes(), check=True)

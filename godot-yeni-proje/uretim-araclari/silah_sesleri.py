"""Mahalle silahlarının sesleri: kayıt değil, fiziksel modelden üretilir (telifsiz). -> varliklar/ses/sfx_<ad>_<n>.mp3"""
import numpy as np, subprocess, sys, os
from scipy.signal import butter, sosfilt
SR = 32000; R = np.random.RandomState(7); CIK = sys.argv[1] if len(sys.argv) > 1 else '../varliklar/ses'
t_ = lambda s: np.arange(int(s*SR))/SR
def bant(x, a, b): return sosfilt(butter(2, [a, min(b, SR/2-100)], 'band', fs=SR, output='sos'), x)
def alt(x, a): return sosfilt(butter(2, a, 'low', fs=SR, output='sos'), x)
def kat(y, x, bas=0., g=1.):
    i = int(bas*SR); n = min(len(x), len(y)-i); y[i:i+n] += x[:n]*g; return y
def mod(s, F, T, G=None):
    """modal rezonans: her frekans kendi süresiyle söner (metal, teneke, tahta)"""
    t = t_(s); y = np.zeros(len(t))
    for i, (f, d) in enumerate(zip(F, T)): y += (G[i] if G else 1/(1+i*.35))*np.sin(2*np.pi*f*(1+R.uniform(-.004, .004))*t+R.uniform(0, 6))*np.exp(-t/d)
    return y
def tik(s=.012, a=900, b=7000): t = t_(s); return bant(R.randn(len(t)), a, b)*np.exp(-t/(s*.28))
def vuus(s, a, b, tepe=.4, g=1.):
    """havayı yaran savuruş: süzgeci kayan gürültü"""
    n = int(s*SR); x = R.randn(n); y = np.zeros(n); P = 10
    for k in range(P):
        m = np.clip(1-abs(np.linspace(0, P-1, n)-k), 0, 1); u = k/(P-1); f = a+(b-a)*np.sin(np.pi*min(1, u/ (tepe*2)) if u < tepe else np.pi*.5+np.pi*.5*(u-tepe)/(1-tepe)); y += bant(x, f*.6, f*1.6)*m
    e = np.sin(np.pi*np.linspace(0, 1, n)**(.7))**1.6; return y*e*g
def son(y): y = np.tanh(y/max(abs(y).max(), 1e-6)*1.25); n = int(.02*SR); y[-n:] *= np.linspace(1, 0, n); return y/abs(y).max()*.9
def sapan(k):   # lastik gerilir, şaklar, taş vızlar
    y = np.zeros(int(.42*SR)); t = t_(.13); f = 210*k*np.exp(-t*9)+90; kat(y, np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/.03), 0, .9); kat(y, tik(.02, 1500, 8000), 0, 1.2); kat(y, mod(.1, [640*k, 1130*k], [.018, .012]), .004, .5); return son(kat(y, vuus(.34, 900, 2600*k, .25), .03, .75))
def taslas(k):  # taşın düşmesi
    y = np.zeros(int(.36*SR))
    for i, b in enumerate((0, .1, .17, .215)): kat(y, mod(.07, [1500*k*(1+.1*i), 2650*k, 3900*k], [.012, .008, .005])+tik(.02, 700, 5000)*.0 if 0 else mod(.07, [1500*k*(1+.1*i), 2650*k, 3900*k], [.012, .008, .005]), b, .8**i*(1 if i else 1.1)); kat(y, tik(.015, 600, 4000), b, .5*.7**i)
    return son(y)
def ag(k):      # ip hışırtısı, ardından kurşunların pıtırtısı
    y = np.zeros(int(.75*SR)); kat(y, vuus(.42, 350*k, 1500*k, .45), 0, 1.); x = bant(R.randn(int(.4*SR)), 2500, 7000); m = np.repeat((R.rand(80) < .5)*R.rand(80), len(x)//80+1)[:len(x)]; kat(y, x*alt(m, 300)*np.hanning(len(x)), .02, .55)
    for i in range(9): b = .36+R.rand()*.16; kat(y, mod(.06, [260*k*R.uniform(.8, 1.3), 560*k], [.02, .01]), b, .5*R.uniform(.5, 1)); kat(y, tik(.01, 400, 3000), b, .35)
    return son(y)
def kapak(k):   # tencere kapağı çınlaması
    F = [f*k for f in (412, 688, 1047, 1391, 1962, 2571, 3310, 4180)]; y = mod(.75, F, [.22, .19, .16, .12, .09, .07, .05, .03], [.6, 1, .9, .7, .55, .4, .3, .2]); w = 1+.12*np.sin(2*np.pi*7*t_(.75)); y = y[:len(w)]*w; kat(y, tik(.02, 300, 7000), 0, 2.6); return son(y)
def teneke(k):  # içi taş dolu konserve
    y = np.zeros(int(.38*SR)); kat(y, mod(.2, [530*k, 1240*k, 1810*k, 2760*k], [.035, .03, .022, .015]), 0, 1); kat(y, mod(.12, [120, 185], [.04, .03]), 0, 1.1); kat(y, tik(.018, 400, 6000), 0, 1.6)
    for i in range(7): kat(y, mod(.05, [1900*k*R.uniform(.8, 1.4), 3100*k], [.008, .006]), .03+R.rand()*.22, .42*R.uniform(.4, 1))
    return son(y)
def corap(k):   # bez içinde taş: boğuk pat
    y = np.zeros(int(.26*SR)); t = t_(.2); kat(y, np.sin(2*np.pi*np.cumsum(150*k*np.exp(-t*14)+55)/SR)*np.exp(-t/.05), 0, 1.2); kat(y, alt(R.randn(int(.12*SR)), 900)*np.exp(-t_(.12)/.025), 0, 2.2); kat(y, mod(.05, [900*k, 1500*k], [.01, .007]), .006, .35); return son(y)
def satir(k):   # ağır bıçak: çınlama + et
    y = mod(.5, [1180*k, 2340*k, 3720*k, 5160*k], [.13, .1, .07, .04], [.5, .8, .6, .4])*.55; kat(y, alt(R.randn(int(.14*SR)), 1200)*np.exp(-t_(.14)/.03), 0, 2.4); kat(y, mod(.12, [95, 150], [.05, .03]), 0, 1.1); kat(y, tik(.012, 2000, 9000), 0, 1.6); return son(y)
def dikis(k):   # volan döner, iğne vurur, çivi fırlar
    y = np.zeros(int(.2*SR)); kat(y, tik(.014, 900, 6000), 0, 1.4); kat(y, mod(.09, [820*k, 1470*k, 2380*k], [.018, .014, .01]), 0, .8); kat(y, mod(.06, [310*k], [.02]), .012, .8); kat(y, tik(.01, 1500, 8000), .055, .8); kat(y, mod(.07, [1250*k, 2010*k], [.012, .01]), .055, .5); return son(kat(y, vuus(.1, 2200, 4200, .3), .02, .35))
def koruk(k):   # üfleyiş + köz çıtırtısı
    n = int(.34*SR); x = R.randn(n); e = np.sin(np.pi*np.linspace(0, 1, n)**.6)**1.2; y = (alt(x, 420*k)*2.6+bant(x, 500*k, 1700*k)*.7)*e
    for i in range(12): kat(y, tik(.006, 1800, 9000), R.uniform(.03, .3), R.uniform(.3, 1.1))
    return son(y)
def cizir(k):   # yağda, ateşte cızırtı: sürekli hışırtı + rastgele çıtırtı
    n = int(.8*SR); y = bant(R.randn(n), 3200*k, 9500)*(.35+.25*alt(R.randn(n), 9)*8); e = np.minimum(1, np.minimum(np.linspace(0, 8, n), np.linspace(6, 0, n))); y *= e
    for i in range(34): kat(y, tik(.005, 2200, 10000), R.uniform(0, .74), R.uniform(.3, 1.6))
    return son(y)
def fokur(k):   # kaynayan su: yükselen küçük kabarcıklar
    y = np.zeros(int(.8*SR)); kat(y, alt(R.randn(len(y)), 500)*.5*np.hanning(len(y)))
    for i in range(20):
        t = t_(R.uniform(.03, .07)); f = R.uniform(260, 620)*k; kat(y, np.sin(2*np.pi*np.cumsum(f*(1+t*R.uniform(6, 14)))/SR)*np.sin(np.pi*np.linspace(0, 1, len(t)))**1.5, R.uniform(0, .7), R.uniform(.3, 1))
    return son(y)
def sargi(k):   # bez dolanır: kısa hışırtılar
    y = np.zeros(int(.4*SR)); n = int(.3*SR); x = bant(R.randn(n), 900*k, 5200*k); kat(y, x*np.sin(np.pi*np.linspace(0, 1, n)**.7)**2*(1+.5*np.sin(np.linspace(0, 60, n))), .02, 1); kat(y, alt(R.randn(int(.05*SR)), 700)*np.exp(-t_(.05)/.015), .26, 1.4); return son(y)
if __name__ == '__main__':
    os.makedirs(CIK, exist_ok=True); L = {'sapan': (sapan, 3), 'tasSek': (taslas, 3), 'ag': (ag, 2), 'kapak': (kapak, 3), 'teneke': (teneke, 3), 'corap': (corap, 3), 'satir': (satir, 3), 'dikis': (dikis, 3), 'koruk': (koruk, 3), 'cizir': (cizir, 3), 'fokur': (fokur, 3), 'sargi': (sargi, 3)}
    if len(sys.argv) > 2: L = {k: L[k] for k in sys.argv[2:]}   # yalnız istenenler
    for ad, (f, n) in L.items():
        for i in range(n):
            y = f([1, 1.09, .92][i]); p = '/tmp/_s.wav'
            from scipy.io import wavfile; wavfile.write(p, SR, (y*32767*.9).astype(np.int16)); h = '%s/sfx_%s_%d.mp3' % (CIK, ad, i)
            subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', p, '-ac', '1', '-ar', '32000', '-b:a', '56k', h], check=True)
        F = np.abs(np.fft.rfft(y)); fr = np.fft.rfftfreq(len(y), 1/SR); print('%-8s sure %.2f  merkez %d Hz  rms %.2f' % (ad, len(y)/SR, (F*fr).sum()/F.sum(), np.sqrt((y**2).mean())))

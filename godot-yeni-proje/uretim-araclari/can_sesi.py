# Nöbet kulesinin çanı (kendi üretimimiz): dört vuruşluk küçük pirinç çan -> varliklar/ses/sfx_kuleCani_0.mp3
import math, random, struct, subprocess, wave
R = 32000; N = int(R * 2.6); y = [0.0] * N; random.seed(4)
PAR = [(0.5, .35, 1.1), (1.0, 1.0, .9), (1.19, .45, .7), (1.5, .4, .55), (2.0, .6, .45), (2.74, .35, .28), (3.76, .22, .16), (5.4, .12, .08)]
for v, t0 in enumerate((0.0, .34, .72, 1.08)):
    g = (1.0, .82, .95, .8)[v]; f0 = 655 * (1 + .002 * v); s = int(t0 * R)
    for i in range(s, N):
        t = (i - s) / R; a = 0.0
        for k, w, d in PAR: a += w * math.exp(-t / d) * math.sin(2 * math.pi * f0 * k * t)
        if t < .008: a += (random.random() * 2 - 1) * 1.2 * (1 - t / .008)   # tokmak
        y[i] += g * a * min(1.0, t / .0012)
m = max(map(abs, y)); F = int(.25 * R)
for i in range(F): y[N - 1 - i] *= i / F
w = wave.open('/tmp/can.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
w.writeframes(b''.join(struct.pack('<h', int(26000 * v / m)) for v in y)); w.close()
subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-i', '/tmp/can.wav', '-af', 'lowpass=f=6500', '-b:a', '64k', 'varliklar/ses/sfx_kuleCani_0.mp3'], check=True)

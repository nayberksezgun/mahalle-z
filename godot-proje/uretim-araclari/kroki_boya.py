# kroki_pisir.gd'nin çektiği kuş bakışlarını harita karosuna çevirir -> varliklar/kroki/<bolge>.png (2 px/m)
import glob, math, os
from PIL import Image, ImageChops, ImageEnhance, ImageStat
C = os.path.dirname(os.path.abspath(__file__)) + '/../varliklar/kroki'; os.makedirs(C, exist_ok=True)
for p in sorted(glob.glob('/tmp/kroki/*.png')):
    a = Image.open(p).convert('RGB'); n = a.width // 2; ham = a; kose = a.getpixel((3, 3))
    a = a.resize((n, n), Image.BOX); ort = ImageStat.Stat(a.convert('L')).mean[0]; g = max(0.55, min(0.85, math.log(100 / 255) / math.log(ort / 255)))
    a = a.point([min(255, int(255 * (i / 255) ** g)) for i in range(256)] * 3)
    a = ImageEnhance.Color(a).enhance(1.12); a = ImageEnhance.Contrast(a).enhance(1.08)
    a = a.quantize(64, Image.MEDIANCUT, dither=Image.NONE)
    if 'kurtbeli' in p:   # yolun dışı boş: saydam
        d = ImageChops.difference(ham, Image.new('RGB', ham.size, kose)).convert('L').resize((n, n), Image.BOX).point(lambda v: 255 if v > 3 else 0); a = a.convert('RGBA'); a.putalpha(d)
    q = C + '/' + os.path.basename(p); a.save(q); print(os.path.basename(p), n, os.path.getsize(q))

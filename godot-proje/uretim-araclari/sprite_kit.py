#!/usr/bin/env python3
"""sprite_kit: small pixel-art toolkit for drawing game sprites with code.

Use as a library (recommended, from a per-sprite draw script):

    import sys; sys.path.insert(0, "<skill>/scripts")
    from sprite_kit import Sprite, load_palette
    pal = load_palette("<skill>/references/palettes/mahalle-z.json")
    s = Sprite(32, 32, pal)
    s.ellipse(16, 18, 9, 5, "rope2", thickness=3)
    s.edge_light(["rope0", "rope1", "rope2", "rope3"])   # ramp dark -> light
    s.outline("out", lit="out_lit")
    print(s.check())
    s.save("ip.png"); s.preview("ip_preview.png", scale=10)

Or as a CLI for hand-written grid specs (JSON):

    python sprite_kit.py spec.json out_dir/
    spec = {"name": "ip", "palette": "path.json" | {"r": "#aa8855", ...},
            "legend": {"a": "rope2", ".": null}, "rows": ["..aa..", ...],
            "outline": "out", "outline_lit": "out_lit", "scale": 10}

Reference analysis (pixel cell, native grid, palette) of screenshots or sprites:

    python sprite_kit.py ref ref1.png ref2.png

Option strip to show before asking the detail question:
    thumb_strip([("DÜŞÜK", "alt yazı", sprite_or_path), ...], "secenekler.png")

Only Pillow is required. Pixel keys are palette names; None = transparent.
"""
from __future__ import annotations

import json
import math
import os
import sys
from collections import deque

from PIL import Image, ImageDraw

N4 = [(1, 0), (-1, 0), (0, 1), (0, -1)]
N8 = N4 + [(1, 1), (1, -1), (-1, 1), (-1, -1)]


def hex_rgba(h: str):
    h = h.lstrip("#")
    if len(h) == 6:
        h += "ff"
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4, 6))


def load_palette(path_or_dict):
    """Palette JSON: {"colors": {"name": "#rrggbb", ...}, ...} or a flat dict."""
    if isinstance(path_or_dict, dict):
        d = path_or_dict
    else:
        with open(path_or_dict, encoding="utf-8") as f:
            d = json.load(f)
    colors = d.get("colors", d)
    return {k: v for k, v in colors.items() if isinstance(v, str) and v.startswith("#")}


class Sprite:
    def __init__(self, w: int, h: int, palette: dict):
        self.w, self.h = w, h
        self.palette = dict(palette)
        self.px = [[None] * w for _ in range(h)]

    # ---------- basics ----------
    def inside(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h

    def get(self, x, y):
        return self.px[y][x] if self.inside(x, y) else None

    def set(self, x, y, c):
        x, y = int(round(x)), int(round(y))
        if self.inside(x, y):
            if c is not None and c not in self.palette:
                raise KeyError(f"unknown palette key: {c}")
            self.px[y][x] = c

    def copy(self):
        s = Sprite(self.w, self.h, self.palette)
        s.px = [row[:] for row in self.px]
        return s

    def opaque(self, x, y):
        return self.get(x, y) is not None

    # ---------- primitives ----------
    def rect(self, x, y, w, h, c, fill=True):
        for j in range(y, y + h):
            for i in range(x, x + w):
                if fill or i in (x, x + w - 1) or j in (y, y + h - 1):
                    self.set(i, j, c)

    def line(self, x0, y0, x1, y1, c, width=1):
        """Bresenham line (pixel-perfect, no doubled corners at width 1)."""
        x0, y0, x1, y1 = map(int, map(round, (x0, y0, x1, y1)))
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            self.dot(x0, y0, c, width)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy; x0 += sx
            if e2 <= dx:
                err += dx; y0 += sy

    def dot(self, x, y, c, width=1):
        if width <= 1:
            self.set(x, y, c); return
        r = (width - 1) / 2
        for j in range(-int(math.ceil(r)), int(math.ceil(r)) + 1):
            for i in range(-int(math.ceil(r)), int(math.ceil(r)) + 1):
                if i * i + j * j <= r * r + 0.5:
                    self.set(x + i, y + j, c)

    def ellipse(self, cx, cy, rx, ry, c, fill=False, thickness=1):
        """Axis-aligned ellipse; ring when fill=False (thickness px inward)."""
        for y in range(self.h):
            for x in range(self.w):
                dx, dy = (x - cx) / max(rx, .01), (y - cy) / max(ry, .01)
                d = dx * dx + dy * dy
                if d > 1.0:
                    continue
                if fill:
                    self.set(x, y, c); continue
                irx, iry = rx - thickness, ry - thickness
                if irx <= 0 or iry <= 0:
                    self.set(x, y, c); continue
                ix, iy = (x - cx) / irx, (y - cy) / iry
                if ix * ix + iy * iy > 1.0:
                    self.set(x, y, c)

    def polygon(self, pts, c):
        """Filled polygon (even-odd, pixel centers)."""
        for y in range(self.h):
            yc = y + .5
            xs = []
            for (x0, y0), (x1, y1) in zip(pts, pts[1:] + pts[:1]):
                if (y0 <= yc < y1) or (y1 <= yc < y0):
                    xs.append(x0 + (yc - y0) * (x1 - x0) / (y1 - y0))
            xs.sort()
            for a, b in zip(xs[::2], xs[1::2]):
                for x in range(int(math.ceil(a - .5)), int(math.floor(b - .5)) + 1):
                    self.set(x, y, c)

    def stroke(self, points, width, color_fn, step=0.25, only_empty=False):
        """Thick path with per-pixel coloring.

        color_fn(s, u) -> palette key or None; s = distance along path (px),
        u = signed offset across the stroke in [-1, 1] (negative = left of travel).
        Great for ropes, cables, braids, belts, wood grain.
        """
        hw = width / 2
        best = {}
        seg_s = 0.0
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            L = math.hypot(x1 - x0, y1 - y0)
            if L == 0:
                continue
            tx, ty = (x1 - x0) / L, (y1 - y0) / L
            nx, ny = -ty, tx
            n = max(1, int(L / step))
            for k in range(n + 1):
                t = k / n
                px_, py_ = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
                for x in range(int(px_ - hw - 1), int(px_ + hw + 2)):
                    for y in range(int(py_ - hw - 1), int(py_ + hw + 2)):
                        ox, oy = x + .5 - px_, y + .5 - py_
                        along = ox * tx + oy * ty
                        across = ox * nx + oy * ny
                        if abs(along) > step and abs(along) > .5:
                            continue
                        if abs(across) > hw:
                            continue
                        dist = abs(across) + abs(along) * .5
                        key = (x, y)
                        if key not in best or dist < best[key][0]:
                            best[key] = (dist, seg_s + L * t, across / hw if hw else 0)
            seg_s += L
        for (x, y), (_, s, u) in best.items():
            if only_empty and self.opaque(x, y):
                continue
            c = color_fn(s, u)
            if c is not None:
                self.set(x, y, c)

    def flood(self, x, y, c):
        target = self.get(x, y)
        if target == c or not self.inside(x, y):
            return
        q = deque([(x, y)])
        while q:
            i, j = q.popleft()
            if self.inside(i, j) and self.px[j][i] == target:
                self.px[j][i] = c
                q.extend((i + a, j + b) for a, b in N4)

    def replace(self, a, b):
        for row in self.px:
            for i, v in enumerate(row):
                if v == a:
                    row[i] = b

    def paste(self, other, ox=0, oy=0):
        for y in range(other.h):
            for x in range(other.w):
                v = other.px[y][x]
                if v is not None:
                    self.set(x + ox, y + oy, v)

    @classmethod
    def from_grid(cls, rows, legend, palette):
        h, w = len(rows), max(len(r) for r in rows)
        s = cls(w, h, palette)
        for y, r in enumerate(rows):
            if len(r) != w:
                raise ValueError(f"row {y} has length {len(r)}, expected {w}")
            for x, ch in enumerate(r):
                if ch not in legend:
                    raise KeyError(f"row {y} col {x}: char {ch!r} not in legend")
                s.px[y][x] = legend[ch]
        return s

    # ---------- finishing ----------
    def edge_light(self, ramp, light=(-1, -1), steps=1):
        """Auto rim-light/shadow inside a material ramp (dark -> light keys).

        Pixels whose neighbor toward the light is empty/other-material get one
        step lighter; pixels whose neighbor away from the light is empty get
        one step darker. Gives volume without hand-placing every highlight.
        """
        idx = {k: i for i, k in enumerate(ramp)}
        lx, ly = light
        src = self.copy()
        for y in range(self.h):
            for x in range(self.w):
                v = src.px[y][x]
                if v not in idx:
                    continue
                i = idx[v]
                toward = src.get(x + lx, y + ly)
                away = src.get(x - lx, y - ly)
                if toward not in idx:
                    i += steps
                elif away not in idx:
                    i -= steps
                self.px[y][x] = ramp[max(0, min(len(ramp) - 1, i))]

    def outline(self, c, lit=None, light=(-1, -1), diagonal=False):
        """Outer 1px outline around all opaque pixels.

        lit: optional lighter outline key used on the side facing the light
        (a cheap 'selective outline' that reads less heavy).
        diagonal=False gives the classic clean pixel-art outline.
        """
        src = self.copy()
        nbrs = N8 if diagonal else N4
        for y in range(self.h):
            for x in range(self.w):
                if src.px[y][x] is not None:
                    continue
                touching = [(a, b) for a, b in nbrs if src.opaque(x + a, y + b)]
                if not touching:
                    continue
                key = c
                if lit:
                    # the opaque body is on the opposite side of the light
                    lx, ly = light
                    if any((a, b) in ((-lx, 0), (0, -ly), (-lx, -ly)) for a, b in touching):
                        key = lit
                self.px[y][x] = key

    def drop_shadow(self, c, dx=1, dy=1):
        src = self.copy()
        for y in range(self.h):
            for x in range(self.w):
                if src.px[y][x] is not None and self.get(x + dx, y + dy) is None:
                    self.set(x + dx, y + dy, c)

    def path(self, points, c, closed=False):
        """1 px'lik temiz yol: noktaları örnekleyip pikselleri sırayla koyar,
        sonra L köşeleri temizler (pixel-perfect çizgi). Halka/sarmal/kıvrım için."""
        pts = points + ([points[0]] if closed else [])
        seq = []
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(1, int(math.hypot(x1 - x0, y1 - y0) * 4))
            for k in range(n + 1):
                p = (int(math.floor(x0 + (x1 - x0) * k / n)), int(math.floor(y0 + (y1 - y0) * k / n)))
                if not seq or seq[-1] != p:
                    seq.append(p)
        # L köşe: a-b-c'de a ile c çapraz komşuysa b gereksiz
        out = []
        for p in seq:
            out.append(p)
            while len(out) >= 3:
                (ax, ay), (bx, by), (cx_, cy_) = out[-3:]
                if abs(ax - cx_) == 1 and abs(ay - cy_) == 1:
                    out.pop(-2)
                else:
                    break
        for x, y in out:
            self.set(x, y, c)

    def cleanup_orphans(self, min_neighbors=1):
        """Remove lone opaque pixels with < min_neighbors opaque 4-neighbors."""
        src = self.copy()
        n = 0
        for y in range(self.h):
            for x in range(self.w):
                if src.px[y][x] is None:
                    continue
                if sum(src.opaque(x + a, y + b) for a, b in N4) < min_neighbors:
                    self.px[y][x] = None; n += 1
        return n

    # ---------- checks ----------
    def bbox(self):
        xs = [x for y in range(self.h) for x in range(self.w) if self.px[y][x] is not None]
        ys = [y for y in range(self.h) for x in range(self.w) if self.px[y][x] is not None]
        if not xs:
            return None
        return min(xs), min(ys), max(xs), max(ys)

    def check(self, max_colors=16):
        used = {}
        for row in self.px:
            for v in row:
                if v is not None:
                    used[v] = used.get(v, 0) + 1
        orphans = []
        for y in range(self.h):
            for x in range(self.w):
                if self.px[y][x] is not None and not any(self.opaque(x + a, y + b) for a, b in N8):
                    orphans.append((x, y))
        bb = self.bbox()
        warn = []
        if len(used) > max_colors:
            warn.append(f"{len(used)} colors > {max_colors}")
        if orphans:
            warn.append(f"orphan pixels at {orphans[:8]}")
        if bb:
            x0, y0, x1, y1 = bb
            if x0 == 0 or y0 == 0 or x1 == self.w - 1 or y1 == self.h - 1:
                warn.append("art touches the canvas edge (outline may be clipped)")
            fill = (x1 - x0 + 1) * (y1 - y0 + 1) / (self.w * self.h)
            if fill < .35:
                warn.append(f"subject fills only {fill:.0%} of canvas; draw bigger")
        if any(self.palette[k].lower() in ("#000000", "#000") for k in used):
            warn.append("pure black used; prefer a tinted dark")
        return {"size": f"{self.w}x{self.h}", "bbox": bb, "colors": len(used),
                "pixels": sum(used.values()), "warnings": warn or ["ok"]}

    # ---------- output ----------
    def image(self, scale=1):
        img = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        p = img.load()
        for y in range(self.h):
            for x in range(self.w):
                v = self.px[y][x]
                if v is not None:
                    p[x, y] = hex_rgba(self.palette[v])
        if scale != 1:
            img = img.resize((self.w * scale, self.h * scale), Image.NEAREST)
        return img

    def save(self, path, scale=1):
        os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
        self.image(scale).save(path)
        return path

    def preview(self, path, scale=10, label=None):
        """Native size + zoom on checker, dark and light backgrounds + an
        inventory-slot mock, side by side. Inspect this after every change."""
        return preview_sheet([(label or "", self)], path, scale)


def _checker(w, h, cell, a=(128, 128, 128, 255), b=(192, 192, 192, 255)):
    img = Image.new("RGBA", (w, h), a)
    d = ImageDraw.Draw(img)
    for y in range(0, h, cell):
        for x in range(0, w, cell):
            if (x // cell + y // cell) % 2:
                d.rectangle([x, y, x + cell - 1, y + cell - 1], fill=b)
    return img


def preview_sheet(items, path, scale=10, slot_color=(38, 34, 31, 255)):
    """items: list of (label, Sprite). One row per sprite:
    [checker zoom] [dark zoom] [light zoom] [inventory slot 2x] [native 1x]."""
    pad = 12
    rows = []
    for label, s in items:
        z = s.image(scale)
        W, H = z.size
        tiles = []
        tiles.append(Image.alpha_composite(_checker(W, H, max(scale * 4, 8)), z))
        dark = Image.new("RGBA", (W, H), (28, 26, 24, 255)); tiles.append(Image.alpha_composite(dark, z))
        light = Image.new("RGBA", (W, H), (226, 220, 205, 255)); tiles.append(Image.alpha_composite(light, z))
        # inventory slot mock at 2x
        s2 = s.image(2)
        slot = Image.new("RGBA", (s.w * 2 + 16, s.h * 2 + 16), slot_color)
        sd = ImageDraw.Draw(slot)
        sd.rectangle([0, 0, slot.width - 1, slot.height - 1], outline=(92, 84, 74, 255), width=2)
        slot.alpha_composite(s2, (8, 8))
        tiles.append(slot)
        tiles.append(Image.alpha_composite(Image.new("RGBA", s.image(1).size, (28, 26, 24, 255)), s.image(1)))
        rw = sum(t.width for t in tiles) + pad * (len(tiles) + 1)
        rh = max(t.height for t in tiles) + pad * 2 + (16 if label else 0)
        row = Image.new("RGBA", (rw, rh), (18, 17, 16, 255))
        d = ImageDraw.Draw(row)
        x = pad
        top = pad + (16 if label else 0)
        if label:
            d.text((pad, 4), label, fill=(230, 220, 200, 255))
        for t in tiles:
            row.alpha_composite(t, (x, top)); x += t.width + pad
        rows.append(row)
    W = max(r.width for r in rows)
    out = Image.new("RGBA", (W, sum(r.height for r in rows)), (18, 17, 16, 255))
    y = 0
    for r in rows:
        out.alpha_composite(r, (0, y)); y += r.height
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    out.save(path)
    return path


def _font(size):
    from PIL import ImageFont
    for f in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
              "C:/Windows/Fonts/arialbd.ttf", "/Library/Fonts/Arial Bold.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()


def thumb_strip(items, path, size=128, label_h=36):
    """Soru sormadan önce gösterilecek küçük seçenek şeridi.

    items: [(etiket, alt_etiket, Sprite | PIL.Image | dosya_yolu), ...]
    Her seçenek aynı boyutta kare kutu (nearest-neighbor), altında etiket.
    """
    pad = 10
    n = len(items)
    W = n * size + (n + 1) * pad
    H = size + label_h + 2 * pad
    out = Image.new("RGBA", (W, H), (22, 20, 19, 255))
    d = ImageDraw.Draw(out)
    f1, f2 = _font(13), _font(9)
    for i, (lab, sub, src) in enumerate(items):
        if isinstance(src, Sprite):
            im = src.image(1)
        elif isinstance(src, str):
            im = Image.open(src).convert("RGBA")
        else:
            im = src.convert("RGBA")
        k = max(1, min(size // im.width, size // im.height))
        im = im.resize((im.width * k, im.height * k), Image.NEAREST)
        if im.width > size or im.height > size:
            im.thumbnail((size, size), Image.NEAREST)
        x = pad + i * (size + pad)
        box = Image.new("RGBA", (size, size), (38, 34, 31, 255))
        box.alpha_composite(im, ((size - im.width) // 2, (size - im.height) // 2))
        out.alpha_composite(box, (x, pad))
        d.rectangle([x, pad, x + size - 1, pad + size - 1], outline=(92, 84, 74, 255), width=2)
        d.text((x + size // 2, pad + size + 6), lab, font=f1, fill=(235, 226, 208, 255), anchor="mt")
        if sub:
            d.text((x + size // 2, pad + size + 22), sub, font=f2, fill=(160, 150, 136, 255), anchor="mt")
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    out.save(path)
    return path


def analyze_reference(path, max_colors=24):
    """Referans görselden stil bilgisi çıkarır: tahmini piksel hücresi (büyütülmüş
    ekran görüntülerinde), gerçek ızgara boyutu, palet, renk sayısı, saydamlık.
    Çıktıyı stil rehberine yaz; çizimde aynı ızgara ve paleti kullan."""
    im = Image.open(path).convert("RGBA")
    w, h = im.size
    px = im.load()

    def diff(a, b):
        return sum(abs(p - q) for p, q in zip(a, b))

    # Ekran görüntülerinde kenarlar bulanık ve renkler gürültülü olur: önce az renge
    # indirge, sonra aynı renkteki yatay/dikey koşuların uzunluklarını topla.
    q = im.convert("RGB").point(lambda v: (v // 40) * 40)   # kaba posterize: gürültüyü sil
    qp = q.load()
    gaps = {}

    def add_runs(seq):
        runs, cur, n = [], seq[0], 1
        for c in seq[1:]:
            if c == cur:
                n += 1
            else:
                runs.append(n); cur, n = c, 1
        runs.append(n)
        # 1-3 px'lik geçiş koşularını komşusuna kat (kenar yumuşaması)
        merged = []
        for r in runs:
            if r <= 3 and merged:
                merged[-1] += r
            else:
                merged.append(r)
        for r in merged[1:-1]:            # görselin kenarına değen koşuları sayma
            if 3 < r < max(w, h) // 3:
                gaps[r] = gaps.get(r, 0) + 1

    for y in range(0, h, max(1, h // 60)):
        add_runs([qp[x, y] for x in range(w)])
    for x in range(0, w, max(1, w // 60)):
        add_runs([qp[x, y] for y in range(h)])
    cell = 1.0
    # 96 px altı görseller zaten 1x sprite kabul edilir (ince çizgi aralıkları yanıltır)
    big = dict(gaps) if min(w, h) >= 96 else {}
    if big:
        # Histogramın yumuşatılmış en yüksek tepesi = hücre boyu. Çapraz kenar
        # basamakları küçük, dağınık aralıklar üretir; gerçek hücre ve katları (2c, 3c)
        # ise belirgin tepeler oluşturur.
        def mass(c):
            win = max(1.0, .12 * c)
            return sum(n for g, n in big.items() if abs(g - c) <= win)

        def support(c):              # tepe + katlarının toplam ağırlığı
            return sum(mass(c * k) / k for k in (1, 2, 3))

        cands = range(3, max(4, min(w, h) // 4))
        c0 = max(cands, key=support)
        # kesirli boyu (ör. 16.3x) katlardan ortalayarak bul
        num = den = 0.0
        for g, n in big.items():
            k = max(1, round(g / c0))
            if k <= 4 and abs(g / k - c0) <= max(1.0, .12 * c0):
                num += g * n; den += k * n
        if den:
            cell = num / den
    if cell > 1.5:
        gw, gh = max(1, round(w / cell)), max(1, round(h / cell))
        small = Image.new("RGBA", (gw, gh))
        sp = small.load()
        for j in range(gh):
            for i in range(gw):       # hücre merkezinden örnekle (kenar karışımlarından kaçın)
                sp[i, j] = px[min(w - 1, int((i + .5) * cell)), min(h - 1, int((j + .5) * cell))]
    else:
        small = im
    cell = round(cell, 2)
    data = small.get_flattened_data() if hasattr(small, "get_flattened_data") else small.getdata()
    counts = {}
    for c in data:
        if c[3] > 0:
            # ekran görüntüsü/JPEG gürültüsünü birleştir: yakın tonları tek renge topla
            key = next((k for k in counts if sum(abs(a - b) for a, b in zip(k, c[:3])) < 24), c[:3])
            counts[key] = counts.get(key, 0) + 1
    pal = sorted(counts.items(), key=lambda kv: -kv[1])[:max_colors]
    return {"source": os.path.basename(path), "image_size": f"{w}x{h}",
            "pixel_cell": cell, "grid_size": f"{small.width}x{small.height}",
            "colors": len(counts), "has_transparency": im.getextrema()[3][0] == 0,
            "palette": ["#%02x%02x%02x" % c for c, _ in pal]}


def sprite_sheet(sprites, path, cols=None, gap=0):
    """Pack same-size sprites into one transparent sheet (engine import)."""
    cols = cols or len(sprites)
    w, h = sprites[0].w, sprites[0].h
    rows = math.ceil(len(sprites) / cols)
    out = Image.new("RGBA", (cols * w + (cols - 1) * gap, rows * h + (rows - 1) * gap), (0, 0, 0, 0))
    for i, s in enumerate(sprites):
        out.alpha_composite(s.image(1), ((i % cols) * (w + gap), (i // cols) * (h + gap)))
    out.save(path)
    return path


def main(argv):
    if len(argv) >= 3 and argv[1] == "ref":          # python sprite_kit.py ref a.png b.png ...
        for p in argv[2:]:
            print(json.dumps(analyze_reference(p), ensure_ascii=False))
        return 0
    if len(argv) < 3:
        print(__doc__); return 1
    spec_path, out_dir = argv[1], argv[2]
    with open(spec_path, encoding="utf-8") as f:
        spec = json.load(f)
    pal = spec["palette"]
    if isinstance(pal, str):
        pal = load_palette(os.path.join(os.path.dirname(os.path.abspath(spec_path)), pal)
                           if not os.path.isabs(pal) else pal)
    else:
        pal = load_palette(pal)
    s = Sprite.from_grid(spec["rows"], spec["legend"], pal)
    if spec.get("ramp"):
        s.edge_light(spec["ramp"])
    if spec.get("outline"):
        s.outline(spec["outline"], lit=spec.get("outline_lit"))
    name = spec.get("name", "sprite")
    os.makedirs(out_dir, exist_ok=True)
    s.save(os.path.join(out_dir, f"{name}.png"))
    s.preview(os.path.join(out_dir, f"{name}_preview.png"), spec.get("scale", 10), name)
    print(json.dumps(s.check(), ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

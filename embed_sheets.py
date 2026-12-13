import base64, io, re
from PIL import Image
import numpy as np

s = open('index.html', encoding='utf-8').read()


def embed(name, src_path, size, q):
    im = Image.open(src_path).convert('RGBA').resize(size, Image.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, 'WEBP', quality=q, method=6)
    data = base64.b64encode(buf.getvalue()).decode()
    pat = re.compile(name + r" = 'data:image/webp;base64,[^']*'")
    assert pat.search(s), name + ' not found'
    return pat, data, im


# ---- MC sheet ----
pat_s, data_s, im_s = embed('SPRITE_SRC', 'assets/mc.png', (960, 960), 88)
s = pat_s.sub(lambda m: "SPRITE_SRC = 'data:image/webp;base64," + data_s + "'", s, count=1)

# anchor: feet of idle row (row0) in 960x960 (cell 240)
a = np.array(im_s)
al = a[..., 3] > 40
row0 = al[0:240]
ys, xs = np.where(row0)
ay = int(ys.max())  # lowest pixel of standing art
ax = 120            # cell center
print('MC sheet 960x960  row0 bbox x=%d..%d y=%d..%d  -> ax=%d ay=%d' % (xs.min(), xs.max(), ys.min(), ys.max(), ax, ay))
print('SPRITE_SRC KB', round(len(data_s) * 3 / 4 / 1024))

# ---- Boss sheet ----
pat_b, data_b, im_b = embed('BOSS_SRC', 'assets/finalboss.png', (1024, 1024), 86)
s = pat_b.sub(lambda m: "BOSS_SRC = 'data:image/webp;base64," + data_b + "'", s, count=1)
print('BOSS_SRC KB', round(len(data_b) * 3 / 4 / 1024))

open('index.html', 'w', encoding='utf-8', newline='\r\n').write(s)
print('index.html MB', round(len(s.encode('utf-8')) / 1024 / 1024, 2))

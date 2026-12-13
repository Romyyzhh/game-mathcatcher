import base64, io
from PIL import Image

s = open('index.html', encoding='utf-8').read()


def b64(im, q=86):
    buf = io.BytesIO()
    im.save(buf, 'WEBP', quality=q, method=6)
    return base64.b64encode(buf.getvalue()).decode()


def crop_alpha(im, pad=6):
    import numpy as np
    im = im.convert('RGBA')
    a = np.array(im)[:, :, 3] > 24
    ys, xs = np.where(a)
    x0, x1 = xs.min(), xs.max() + 1
    y0, y1 = ys.min(), ys.max() + 1
    x0 = max(0, x0 - pad); y0 = max(0, y0 - pad)
    x1 = min(im.width, x1 + pad); y1 = min(im.height, y1 + pad)
    return im.crop((int(x0), int(y0), int(x1), int(y1)))


def swap(name, src_file, resize=None, q=86, pad=6):
    global s
    key = "const %s = 'data:image/webp;base64," % name
    i = s.index(key) + len(key)
    j = s.index("'", i)
    im = Image.open(src_file)
    im = crop_alpha(im, pad)
    if resize:
        im.thumbnail(resize, Image.LANCZOS)
    data = b64(im, q)
    s = s[:i] + data + s[j:]
    print(name, im.size, round(len(data) * 3 / 4 / 1024), 'KB')


# portal sheet columns: 1 closed, 2 opening, 3 open
sheet = Image.open('assets/portal.png')
cw = sheet.width // 4
sheet.crop((0, 0, cw, sheet.height)).save('.portal1.png')
sheet.crop((cw * 2, 0, cw * 3, sheet.height)).save('.portal3.png')
swap('PORTAL_SRC', '.portal1.png', pad=6)
swap('PORTAL_ON_SRC', '.portal3.png', pad=6)
swap('TITLE_SRC', 'assets/title.png', resize=(1100, 1100), q=88, pad=4)

open('index.html', 'w', encoding='utf-8', newline='\r\n').write(s)
print('done', round(len(s.encode('utf-8')) / 1024 / 1024, 2), 'MB')

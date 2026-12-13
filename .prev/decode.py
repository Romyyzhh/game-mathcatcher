import base64, re, hashlib
from PIL import Image
import io

for f in ('assets/mc.png', 'assets/finalboss.png'):
    b = open(f, 'rb').read()
    print(f, hashlib.md5(b).hexdigest(), len(b))

s = open('index.html', encoding='utf-8').read()
for name in ('SPRITE_SRC', 'BOSS_SRC'):
    m = re.search(name + r" = 'data:image/webp;base64,([^']+)'", s)
    data = base64.b64decode(m.group(1))
    open('.prev/dec_%s.webp' % name, 'wb').write(data)
    im = Image.open(io.BytesIO(data))
    print(name, len(data), im.size, im.mode)

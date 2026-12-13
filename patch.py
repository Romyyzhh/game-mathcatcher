import base64, io, re
from PIL import Image

HTML = 'index.html'
s = open(HTML, encoding='utf-8').read()  # universal newlines -> \n


def rep(old, new, count=1):
    global s
    assert s.count(old) >= 1, 'MISSING: ' + old[:80]
    s = s.replace(old, new, count)


def block(start, end, new):
    global s
    i = s.index(start)
    j = s.index(end, i)
    s = s[:i] + new + s[j:]


def b64(im, q=86):
    buf = io.BytesIO()
    im.save(buf, 'WEBP', quality=q, method=6)
    return base64.b64encode(buf.getvalue()).decode()


# ---------- 1. new image assets ----------
def crop_alpha(im, pad=8):
    im = im.convert('RGBA')
    bb = im.getbbox()
    x0, y0, x1, y1 = bb
    x0 = max(0, x0 - pad); y0 = max(0, y0 - pad)
    x1 = min(im.width, x1 + pad); y1 = min(im.height, y1 + pad)
    return im.crop((x0, y0, x1, y1))

title = crop_alpha(Image.open('assets/title.png'), 4)
title.thumbnail((1100, 1100), Image.LANCZOS)
TITLE_B64 = b64(title, 88)
print('title', title.size, round(len(TITLE_B64) * 3 / 4 / 1024), 'KB')

for name in ('PORTAL_SRC', 'PORTAL_ON_SRC'):
    m = re.search(name + r" = 'data:image/webp;base64,([^']+)'", s)
    im = Image.open(io.BytesIO(base64.b64decode(m.group(1))))
    im2 = crop_alpha(im, 6)
    data = b64(im2, 86)
    s = s[:m.start(1)] + data + s[m.end(1):]
    print(name, im.size, '->', im2.size)

MENU_MP3 = base64.b64encode(open('assets/backsound nmain menu.mp3', 'rb').read()).decode()
print('menu music', round(len(MENU_MP3) / 1024 / 1024, 2), 'MB base64')

# ---------- 2. asset declarations ----------
rep("const MENU_IMG = new Image(); MENU_IMG.src = MENU_SRC;",
    "const MENU_IMG = new Image(); MENU_IMG.src = MENU_SRC;\n"
    "const TITLE_SRC = 'data:image/webp;base64," + TITLE_B64 + "';\n"
    "const TITLE_IMG = new Image(); TITLE_IMG.src = TITLE_SRC;")

rep("const MUSIC_SRC = {",
    "const MENU_MUSIC_SRC = 'data:audio/mpeg;base64," + MENU_MP3 + "';\nconst MUSIC_SRC = {")

# music: tracks are switched by syncMusic(), so setMood must not pause them
rep("    if (m === 'menu' || m === 'win') { this.useTracks = false; if (this.track) this.track.pause(); }",
    "    // music tracks are switched by syncMusic()")

rep("function playMusicForLevel(n) {",
    """function playMenuMusic() {
  Sound.useTracks = true;
  if (!Sound.track) { Sound.track = new Audio(); Sound.track.loop = true; }
  if (Sound.track.dataset.level !== 'menu') {
    Sound.track.dataset.level = 'menu';
    Sound.track.src = MENU_MUSIC_SRC;
    Sound.track.currentTime = 0;
  }
  Sound.track.volume = settings.music * 0.6;
  const pr = Sound.track.play();
  if (pr && pr.catch) pr.catch(() => {});
}
function ensureMusic() {
  if (!Sound.useTracks || !Sound.track) return;
  if (Sound.track.paused) {
    const pr = Sound.track.play();
    if (pr && pr.catch) pr.catch(() => {});
  }
}
function wantedMusic() {
  if (game.screen === 'game' || game.screen === 'loading') return 'level' + game.level;
  return 'menu';
}
function syncMusic() {
  const key = wantedMusic();
  if (game._musicKey === key) return;
  game._musicKey = key;
  if (key === 'menu') playMenuMusic(); else playMusicForLevel(game.level);
}

function playMusicForLevel(n) {""")

# ---------- 3. state ----------
rep("  portalActive: false, levelScoreStart: 0, reason: '', stars: 0,",
    "  portalActive: false, levelScoreStart: 0, reason: '', stars: 0,\n"
    "  levelSel: 1, introSeen: false, _musicKey: null,")

rep("const MENU_ITEMS = ['MAIN', 'CARA BERMAIN', 'PENGATURAN', 'KELUAR'];",
    "const MENU_ITEMS = ['MULAI GAME', 'CARA BERMAIN', 'PENGATURAN', 'KELUAR'];")

# ---------- 4. menu ----------
block("function drawMenu(t) {", "function activateMenu() {", """function drawMenu(t) {
  if (MENU_IMG.complete && MENU_IMG.naturalWidth) {
    ctx.drawImage(MENU_IMG, 0, 0, W, H);
  } else {
    const g = ctx.createLinearGradient(0, 0, 0, H);
    g.addColorStop(0, '#0c161a'); g.addColorStop(1, '#0b1416');
    ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  }
  // darken the left side so the title and menu stay readable
  ctx.save();
  const g = ctx.createLinearGradient(0, 0, 900, 0);
  g.addColorStop(0, 'rgba(5,11,14,.92)');
  g.addColorStop(.55, 'rgba(5,11,14,.6)');
  g.addColorStop(1, 'rgba(5,11,14,0)');
  ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  const v = ctx.createLinearGradient(0, H - 190, 0, H);
  v.addColorStop(0, 'rgba(4,8,10,0)'); v.addColorStop(1, 'rgba(4,8,10,.8)');
  ctx.fillStyle = v; ctx.fillRect(0, H - 190, W, 190);
  ctx.restore();

  // dust motes around the crystal
  ctx.save();
  ctx.globalCompositeOperation = 'lighter';
  for (let i = 0; i < 14; i++) {
    const a = t * .5 + i * 1.7;
    const px = 790 + Math.cos(a) * (120 + i * 9);
    const py = 380 + Math.sin(a * 1.3) * (90 + i * 5);
    ctx.globalAlpha = .18 + Math.sin(a * 2) * .1;
    ctx.fillStyle = i % 3 === 0 ? 'rgba(255,225,150,1)' : 'rgba(150,240,255,1)';
    ctx.beginPath(); ctx.arc(px, py, 1.8 + (i % 3), 0, TAU); ctx.fill();
  }
  ctx.restore();

  // title artwork
  if (TITLE_IMG.complete && TITLE_IMG.naturalWidth) {
    const tw = 540, th = tw * TITLE_IMG.naturalHeight / TITLE_IMG.naturalWidth;
    ctx.save();
    ctx.shadowColor = 'rgba(0,0,0,.8)'; ctx.shadowBlur = 24;
    ctx.drawImage(TITLE_IMG, 92, 76, tw, th);
    ctx.restore();
  } else {
    text('MATH CATCHER', 110, 168, 56, '#ffffff', 'left', '800');
    text('PETUALANGAN MENANGKAP ANGKA', 112, 198, 18, '#e8f3f5', 'left', '600');
  }

  // menu items
  const baseY = 402, rowH = 52;
  MENU_ITEMS.forEach((label, i) => {
    const y = baseY + i * rowH;
    const hover = mouse.active && mouse.x > 96 && mouse.x < 430 && mouse.y > y - 30 && mouse.y < y + 16;
    const sel = game.menuSel === i;
    if (sel || hover) {
      ctx.save();
      const hg = ctx.createLinearGradient(96, 0, 430, 0);
      hg.addColorStop(0, 'rgba(160,235,255,.26)');
      hg.addColorStop(1, 'rgba(160,235,255,0)');
      ctx.fillStyle = hg;
      roundRect(ctx, 96, y - 30, 330, 46, 8); ctx.fill();
      ctx.fillStyle = 'rgba(190,245,255,.95)';
      roundRect(ctx, 96, y - 30, 4, 46, 2); ctx.fill();
      ctx.restore();
    }
    ctx.save();
    ctx.shadowColor = 'rgba(0,0,0,.85)'; ctx.shadowBlur = 8;
    text(label, 118, y + 1, 24, (sel || hover) ? '#ffffff' : 'rgba(226,238,240,.8)', 'left', '600');
    ctx.restore();
    addHot('menu' + i, 96, y - 30, 330, 46, () => { game.menuSel = i; activateMenu(); });
  });

  // footer
  ctx.save();
  ctx.strokeStyle = 'rgba(220,235,240,.6)'; ctx.lineWidth = 1.6;
  roundRect(ctx, 112, 584, 16, 16, 3); ctx.stroke();
  ctx.fillStyle = 'rgba(220,235,240,.6)';
  ctx.beginPath(); ctx.arc(120, 592, 4, 0, TAU); ctx.fill();
  ctx.restore();
  text('Game Edukasi Platformer', 138, 598, 14, 'rgba(210,228,232,.7)', 'left', '600');
  text(settings.touch ? 'SENTUH TOMBOL \\u25c0 \\u25b6 \\u25b2 DI LAYAR UNTUK BERGERAK'
    : 'PANAH / WASD UNTUK BERGERAK  \\u2022  SPASI UNTUK LOMPAT',
    116, 634, 12, 'rgba(200,222,226,.5)', 'left', '600');
}

""")

block("function activateMenu() {", "/* ============================================================\n   CUTSCENE", """function activateMenu() {
  const i = game.menuSel;
  Sound.ui();
  if (i === 0) { game.screen = 'levelselect'; game.levelSel = 1; game.overlay = null; }
  else if (i === 1) { game.overlay = { type: 'howto' }; game.overlaySel = 0; }
  else if (i === 2) { game.overlay = { type: 'settings' }; game.overlaySel = 0; }
  else { game.overlay = { type: 'quit' }; game.overlaySel = 0; }
}

""")

# ---------- 5. level select screen ----------
rep("/* ============================================================\n   CUTSCENE",
    """/* ============================================================
   LEVEL SELECT
   ============================================================ */
const LEVEL_CARDS = [
  { n: 1, name: 'HUTAN PENJUMLAHAN', sub: 'Penjumlahan', c1: '#8fe3a8', c2: '#22543a', target: 5, time: 120 },
  { n: 2, name: 'GUA PERKALIAN', sub: 'Perkalian', c1: '#8fdcff', c2: '#1a465f', target: 6, time: 140 },
  { n: 3, name: 'KASTIL RAJA KACAU', sub: 'Boss: Raja Kacau', c1: '#d6a8ff', c2: '#3f1f58', target: 8, time: 160 }
];
function startFromMenu(n) {
  Sound.init(); Sound.resume();
  Sound.ui();
  game.overlay = null;
  if (n === 1 && !game.introSeen) {
    game.introSeen = true;
    game.screen = 'cutscene'; game.cutT = 0; game.cutDone = false;
    return;
  }
  startLevel(n, true);
}
function updateLevelSelect() {
  if (keyPressed('ArrowLeft', 'KeyA')) { game.levelSel = game.levelSel <= 1 ? 3 : game.levelSel - 1; Sound.ui(); }
  if (keyPressed('ArrowRight', 'KeyD')) { game.levelSel = game.levelSel >= 3 ? 1 : game.levelSel + 1; Sound.ui(); }
  if (keyPressed('Digit1', 'Numpad1')) game.levelSel = 1;
  if (keyPressed('Digit2', 'Numpad2')) game.levelSel = 2;
  if (keyPressed('Digit3', 'Numpad3')) game.levelSel = 3;
  if (keyPressed('Enter', 'Space')) startFromMenu(game.levelSel);
  if (keyPressed('Escape')) { game.screen = 'menu'; game.menuSel = 0; game.overlay = null; Sound.ui(); }
}
function drawLevelSelect(t) {
  if (MENU_IMG.complete && MENU_IMG.naturalWidth) ctx.drawImage(MENU_IMG, 0, 0, W, H);
  ctx.save();
  ctx.fillStyle = 'rgba(5,10,14,.8)'; ctx.fillRect(0, 0, W, H);
  ctx.restore();

  text('PILIH LEVEL', W / 2, 116, 42, '#ffffff', 'center', '800');
  text('Pilih petualangan yang ingin kamu mainkan', W / 2, 152, 16, 'rgba(205,228,234,.75)', 'center', '600');

  const cw = 336, ch = 374, gap = 34, total = cw * 3 + gap * 2;
  const x0 = (W - total) / 2, y0 = 194;
  LEVEL_CARDS.forEach((c, i) => {
    const x = x0 + i * (cw + gap);
    const hover = mouse.active && mouse.x > x && mouse.x < x + cw && mouse.y > y0 && mouse.y < y0 + ch;
    const sel = game.levelSel === c.n;
    ctx.save();
    roundRect(ctx, x, y0, cw, ch, 18);
    const bg = ctx.createLinearGradient(x, y0, x, y0 + ch);
    bg.addColorStop(0, 'rgba(16,26,32,.97)');
    bg.addColorStop(1, c.c2 + 'e6');
    ctx.fillStyle = bg; ctx.fill();
    const tg = ctx.createRadialGradient(x + cw / 2, y0 + 90, 12, x + cw / 2, y0 + 90, 200);
    tg.addColorStop(0, c.c1 + '55'); tg.addColorStop(1, c.c1 + '00');
    ctx.fillStyle = tg;
    roundRect(ctx, x, y0, cw, ch, 18); ctx.fill();
    ctx.lineWidth = (sel || hover) ? 3 : 1.6;
    ctx.strokeStyle = (sel || hover) ? c.c1 : 'rgba(180,210,220,.35)';
    roundRect(ctx, x, y0, cw, ch, 18); ctx.stroke();
    ctx.restore();

    text('LEVEL ' + c.n, x + cw / 2, y0 + 56, 15, c.c1, 'center', '800');
    text(String(c.n), x + cw / 2, y0 + 168, 96, 'rgba(255,255,255,.12)', 'center', '800');
    wrapLines(c.name, cw - 56, 22, '800').slice(0, 2).forEach((ln, k) => {
      text(ln, x + cw / 2, y0 + 196 + k * 26, 22, '#ffffff', 'center', '800');
    });
    text(c.sub, x + cw / 2, y0 + 256, 14, 'rgba(225,240,245,.7)', 'center', '600');

    const chips = [c.target + ' JAWABAN', c.time + ' DETIK'];
    chips.forEach((label, k) => {
      const chw = 132, chx = x + cw / 2 - chw - 6 + k * (chw + 12), chy = y0 + 280;
      ctx.save();
      roundRect(ctx, chx, chy, chw, 30, 8);
      ctx.fillStyle = 'rgba(255,255,255,.10)'; ctx.fill();
      ctx.restore();
      text(label, chx + chw / 2, chy + 20, 12, 'rgba(235,248,250,.85)', 'center', '700');
    });

    const bw = cw - 72, bx = x + 36, by = y0 + ch - 62;
    ctx.save();
    roundRect(ctx, bx, by, bw, 44, 10);
    ctx.fillStyle = (sel || hover) ? c.c1 : 'rgba(255,255,255,.14)';
    ctx.fill();
    ctx.restore();
    text('MAIN', bx + bw / 2, by + 29, 17, (sel || hover) ? '#0d1a18' : '#ffffff', 'center', '800');
    addHot('sel' + c.n, x, y0, cw, ch, () => startFromMenu(c.n));
  });

  const backW = 240, backX = (W - backW) / 2, backY = y0 + ch + 26;
  ctx.save();
  roundRect(ctx, backX, backY, backW, 44, 10);
  ctx.fillStyle = 'rgba(255,255,255,.10)'; ctx.fill();
  ctx.strokeStyle = 'rgba(200,225,232,.35)'; ctx.lineWidth = 1.4; ctx.stroke();
  ctx.restore();
  text('KEMBALI KE MENU', backX + backW / 2, backY + 29, 14, 'rgba(235,248,250,.9)', 'center', '700');
  addHot('selBack', backX, backY, backW, 44, () => { game.screen = 'menu'; game.menuSel = 0; Sound.ui(); });

  text(settings.touch ? 'Ketuk kartu level untuk mulai' : 'Panah kiri / kanan untuk memilih  \\u2022  ENTER untuk mulai  \\u2022  ESC untuk kembali',
    W / 2, backY + 84, 12, 'rgba(200,222,226,.5)', 'center', '600');
}

/* ============================================================
   CUTSCENE""")

# ---------- 6. how to play & settings ----------
block("function drawHowto() {", "function drawSettings() {", """function drawHowto() {
  const w = 920, h = 604, x = (W - w) / 2, y = 58;
  ctx.save();
  ctx.fillStyle = 'rgba(0,0,0,.6)'; ctx.fillRect(0, 0, W, H);
  ctx.restore();
  addHot('howtoBackdrop', 0, 0, W, H, () => { game.overlay = null; });
  panelBox(x, y, w, h);
  text('CARA BERMAIN', x + 40, y + 56, 30, '#ffffff', 'left', '800');
  text('Bantu Nara menangkap angka yang benar dan hindari angka pengecoh.', x + 40, y + 86, 15, 'rgba(220,235,238,.72)');

  const touchBtn = (cx, cy, r, glyph) => {
    ctx.save();
    const g = ctx.createRadialGradient(cx, cy - r * .4, r * .2, cx, cy, r);
    g.addColorStop(0, 'rgba(70,120,140,.9)'); g.addColorStop(1, 'rgba(14,26,32,.9)');
    ctx.fillStyle = g;
    ctx.beginPath(); ctx.arc(cx, cy, r, 0, TAU); ctx.fill();
    ctx.strokeStyle = 'rgba(170,240,255,.75)'; ctx.lineWidth = 2.4; ctx.stroke();
    ctx.restore();
    text(glyph, cx, cy + r * .36, r * .9, '#ffffff', 'center', '800');
  };

  // touch section
  text('DI ANDROID / TABLET', x + 40, y + 128, 14, '#9fe7f5', 'left', '800');
  touchBtn(x + 78, y + 176, 30, '\\u25c0');
  touchBtn(x + 150, y + 176, 30, '\\u25b6');
  text('Tombol KIRI dan KANAN', x + 206, y + 168, 17, '#ffffff', 'left', '700');
  text('Tekan dan tahan untuk berjalan. Bisa ditekan bersamaan.', x + 206, y + 190, 13, 'rgba(228,240,243,.72)');
  touchBtn(x + 78, y + 250, 32, '\\u25b2');
  text('Tombol LOMPAT', x + 206, y + 242, 17, '#ffffff', 'left', '700');
  text('Tekan dua kali untuk lompat ganda. Tahan untuk lompat lebih tinggi.', x + 206, y + 264, 13, 'rgba(228,240,243,.72)');

  // keyboard section
  text('DI KOMPUTER', x + 40, y + 306, 14, '#9fe7f5', 'left', '800');
  let kx = x + 40;
  kx += drawKeyCap(kx, y + 322, 'A') + 8;
  kx += drawKeyCap(kx, y + 322, 'D') + 12;
  text('gerak', kx, y + 341, 13, 'rgba(228,240,243,.7)'); kx += 60;
  kx += drawKeyCap(kx, y + 322, 'W') + 8;
  kx += drawKeyCap(kx, y + 322, 'SPASI') + 12;
  text('lompat', kx, y + 341, 13, 'rgba(228,240,243,.7)');

  // orbs
  drawCheckOrb(x + 60, y + 406, '12', true);
  text('BOLA EMAS = JAWABAN BENAR', x + 98, y + 404, 17, '#ffe6a8', 'left', '700');
  text('Sentuh dengan Nara: +10 skor, soal berganti.', x + 98, y + 425, 13, 'rgba(230,238,240,.7)');
  drawCheckOrb(x + 60, y + 466, '9', false);
  text('BOLA ORANGE / UNGU = PENGECOH', x + 98, y + 464, 17, '#f5c08a', 'left', '700');
  text('Jangan disentuh. Kena = -1 hati.', x + 98, y + 485, 13, 'rgba(230,238,240,.7)');

  // items
  const items = [
    ['heart', 'HATI', '+1 nyawa'],
    ['hourglass', 'JAM PASIR', '+10 detik'],
    ['shield', 'PERISAI', 'kebal 5 detik']
  ];
  items.forEach(([type, name, desc], i) => {
    const ix = x + 560 + (i % 2) * 160, iy = y + 400 + Math.floor(i / 2) * 56;
    drawItem(ctx, { type, x: ix, y: iy, seed: 0 }, 0);
    text(name, ix + 30, iy - 4, 14, '#ffffff', 'left', '700');
    text(desc, ix + 30, iy + 14, 12, 'rgba(230,238,240,.65)', 'left', '600');
  });

  // boss note
  ctx.save();
  roundRect(ctx, x + 40, y + 512, w - 80, 42, 10);
  ctx.fillStyle = 'rgba(190,140,255,.12)'; ctx.fill();
  ctx.strokeStyle = 'rgba(210,170,255,.35)'; ctx.lineWidth = 1.4; ctx.stroke();
  ctx.restore();
  text('LEVEL 3: masuk ke ARENA BOSS, dekatkan Nara ke Raja Kacau. Hanya jawaban benar di dekat boss yang melukainya.',
    x + 60, y + 539, 13, 'rgba(232,214,255,.9)', 'left', '600');

  text('ESC / ketuk di luar panel untuk menutup', x + w - 40, y + h - 22, 13, 'rgba(255,255,255,.5)', 'right', '600');
  addHot('howtoClose', x, y, w, h, () => { game.overlay = null; });
}
""")

block("function drawSettings() {", "function drawQuit() {", """function drawSettings() {
  const w = 700, h = 540, x = (W - w) / 2, y = 96;
  ctx.save();
  ctx.fillStyle = 'rgba(0,0,0,.6)'; ctx.fillRect(0, 0, W, H);
  ctx.restore();
  addHot('settingsBackdrop', 0, 0, W, H, () => { game.overlay = null; });
  panelBox(x, y, w, h);
  text('PENGATURAN', x + 40, y + 56, 30, '#ffffff', 'left', '800');
  text('Atur musik, efek suara dan tombol sentuh.', x + 40, y + 86, 15, 'rgba(220,235,238,.7)');

  const slider = (label, val, sy, id, icon) => {
    text(icon + '  ' + label, x + 40, sy + 6, 18, '#dfeaf0', 'left', '600');
    const tx = x + 40, ty = sy + 26, tw = w - 130, th = 10;
    sliderRects.push({ id, x: tx, y: ty, w: tw });
    ctx.save();
    roundRect(ctx, tx, ty, tw, th, 5);
    ctx.fillStyle = 'rgba(255,255,255,.15)'; ctx.fill();
    roundRect(ctx, tx, ty, tw * val, th, 5);
    const g = ctx.createLinearGradient(tx, 0, tx + tw, 0);
    g.addColorStop(0, '#5fd6f0'); g.addColorStop(1, '#a9f0c4');
    ctx.fillStyle = g; ctx.fill();
    ctx.beginPath(); ctx.arc(tx + tw * val, ty + th / 2, 11, 0, TAU);
    ctx.fillStyle = '#ffffff'; ctx.fill();
    ctx.strokeStyle = 'rgba(10,20,25,.6)'; ctx.lineWidth = 2; ctx.stroke();
    ctx.restore();
    text(Math.round(val * 100) + '%', x + w - 48, sy + 32, 16, 'rgba(255,255,255,.8)', 'right', '700');
    addHot('slider' + id, tx - 14, ty - 16, tw + 28, 42, () => setSlider(id, val));
  };
  slider('MUSIK', settings.music, y + 128, 'music', '\\u266a');
  slider('EFEK SUARA', settings.sfx, y + 214, 'sfx', '\\u266b');

  // touch toggle
  const ty2 = y + 300;
  text('\\u25c0  TOMBOL SENTUH', x + 40, ty2 + 8, 18, '#dfeaf0', 'left', '600');
  text('Tampilkan tombol gerak dan lompat di layar saat bermain.', x + 40, ty2 + 32, 13, 'rgba(228,240,243,.65)');
  const tgX = x + w - 122, tgY = ty2 - 8;
  ctx.save();
  roundRect(ctx, tgX, tgY, 66, 32, 16);
  ctx.fillStyle = settings.touch ? 'rgba(120,230,200,.85)' : 'rgba(255,255,255,.16)';
  ctx.fill();
  ctx.beginPath(); ctx.arc(tgX + (settings.touch ? 50 : 16), tgY + 16, 12, 0, TAU);
  ctx.fillStyle = '#ffffff'; ctx.fill();
  ctx.restore();
  text(settings.touch ? 'AKTIF' : 'MATI', tgX - 16, tgY + 21, 13, 'rgba(230,240,243,.75)', 'right', '700');
  addHot('touchToggle', tgX - 8, tgY - 10, 82, 52, () => {
    settings.touch = !settings.touch; Sound.ui();
  });

  // info
  ctx.save();
  roundRect(ctx, x + 40, y + 358, w - 80, 58, 10);
  ctx.fillStyle = 'rgba(120,200,230,.10)'; ctx.fill();
  ctx.strokeStyle = 'rgba(150,220,240,.28)'; ctx.lineWidth = 1.4; ctx.stroke();
  ctx.restore();
  text('Di Android, putar layar ke mode lanskap.', x + 60, y + 380, 13, 'rgba(220,240,245,.85)', 'left', '600');
  text('Musik level dan musik menu diatur oleh slider MUSIK.', x + 60, y + 400, 13, 'rgba(220,240,245,.75)', 'left', '600');

  const bw = 240, bx = x + (w - bw) / 2, by = y + h - 76;
  ctx.save();
  roundRect(ctx, bx, by, bw, 46, 10);
  ctx.fillStyle = 'rgba(255,255,255,.12)'; ctx.fill();
  ctx.strokeStyle = 'rgba(200,230,238,.4)'; ctx.lineWidth = 1.4; ctx.stroke();
  ctx.restore();
  text('KEMBALI', bx + bw / 2, by + 30, 15, '#ffffff', 'center', '700');
  addHot('settingsClose', bx, by, bw, 46, () => { game.overlay = null; });

  text('ESC / ketuk di luar panel untuk menutup', x + w - 40, y + h - 12, 12, 'rgba(255,255,255,.45)', 'right', '600');
}
""")

# ---------- 7. pause menu gains a level select button ----------
rep("const PauseButtons = [\n  { label: 'LANJUTKAN', id: 'resume' },\n  { label: 'ULANGI LEVEL', id: 'restart' },\n  { label: 'MENU UTAMA', id: 'menu' }\n];",
    "const PauseButtons = [\n  { label: 'LANJUTKAN', id: 'resume' },\n  { label: 'ULANGI LEVEL', id: 'restart' },\n  { label: 'PILIH LEVEL', id: 'levels' },\n  { label: 'MENU UTAMA', id: 'menu' }\n];")
rep("    if (keyPressed('ArrowUp', 'KeyW')) { game.overlaySel = (game.overlaySel + 2) % 3; Sound.ui(); }\n"
    "    if (keyPressed('ArrowDown', 'KeyS')) { game.overlaySel = (game.overlaySel + 1) % 3; Sound.ui(); }",
    "    if (keyPressed('ArrowUp', 'KeyW')) { game.overlaySel = (game.overlaySel + PauseButtons.length - 1) % PauseButtons.length; Sound.ui(); }\n"
    "    if (keyPressed('ArrowDown', 'KeyS')) { game.overlaySel = (game.overlaySel + 1) % PauseButtons.length; Sound.ui(); }")
rep("    case 'pause2': game.overlay = null; game.screen = 'menu'; game.menuSel = 0; Sound.setMood('menu'); break;",
    "    case 'pause2': game.overlay = null; game.screen = 'levelselect'; game.levelSel = game.level; Sound.setMood('menu'); break;\n"
    "    case 'pause3': game.overlay = null; game.screen = 'menu'; game.menuSel = 0; Sound.setMood('menu'); break;")

# pause panel is taller now: 4 buttons need more room
rep("  const w = 460, h = 380, x = (W - w) / 2, y = 170;", "  const w = 460, h = 452, x = (W - w) / 2, y = 134;")
rep("    drawButton('pause' + i, x + 50, y + 130 + i * 66, w - 100, 52, b.label, game.overlaySel === i);",
    "    drawButton('pause' + i, x + 50, y + 132 + i * 66, w - 100, 52, b.label, game.overlaySel === i);")
# button ids come from drawButton's index, so map id by order
rep("  PauseButtons.forEach((b, i) => {", "  PauseButtons.forEach((b, i) => {")

# ---------- 8. portal: base on the ground, single sign ----------
block("function drawPortal(c, x, y, active, t, nextLabel) {", "function drawSign(c, s) {", """function drawPortal(c, x, y, active, t, nextLabel) {
  const pimg = active ? PORTAL_ON_IMG : PORTAL_IMG;
  const groundY = y;
  if (pimg.complete && pimg.naturalWidth) {
    const ih = active ? 258 : 244;
    const iw = ih * pimg.naturalWidth / pimg.naturalHeight;
    const top = groundY - ih + 3;
    if (active) {
      c.save();
      c.globalCompositeOperation = 'lighter';
      const pg = c.createRadialGradient(x, top + ih * .45, 10, x, top + ih * .45, iw * .95);
      pg.addColorStop(0, 'rgba(150,250,255,.45)');
      pg.addColorStop(1, 'rgba(40,170,210,0)');
      c.fillStyle = pg;
      c.beginPath(); c.arc(x, top + ih * .45, iw * .95, 0, TAU); c.fill();
      c.globalCompositeOperation = 'source-over';
      c.restore();
    }
    // contact shadow so the stone base sits on the ground
    c.save();
    c.fillStyle = 'rgba(12,28,22,.32)';
    c.beginPath(); c.ellipse(x, groundY + 4, iw * .43, 12, 0, 0, TAU); c.fill();
    c.fillStyle = 'rgba(12,28,22,.18)';
    c.beginPath(); c.ellipse(x, groundY + 7, iw * .55, 16, 0, 0, TAU); c.fill();
    c.restore();
    c.drawImage(pimg, x - iw / 2, top, iw, ih);

    // wooden sign next to the arch
    const sx = x + iw * .56 + 16, sy = groundY - 76;
    c.save();
    c.translate(sx, sy);
    c.fillStyle = '#8a6a43';
    roundRect(c, -4, -2, 7, 78, 2); c.fill();
    c.fillStyle = '#b18a55';
    roundRect(c, -40, -34, 80, 40, 4); c.fill();
    inkStroke(c, 1.8, 'rgba(50,34,20,.85)');
    text('PORTAL', 0, -16, 12, '#3a2716', 'center', '800');
    text(nextLabel || 'LEVEL 2', 0, -2, 11, '#3a2716', 'center', '700');
    c.restore();
    return;
  }
  c.save();
  // stone arch
  const g = c.createLinearGradient(x - 60, 0, x + 60, 0);
  g.addColorStop(0, '#6d7a78'); g.addColorStop(.5, '#8e9b98'); g.addColorStop(1, '#4d5958');
  c.strokeStyle = g; c.lineWidth = 20; c.lineCap = 'round';
  c.beginPath();
  c.moveTo(x - 46, y);
  c.lineTo(x - 46, y - 70);
  c.quadraticCurveTo(x, y - 150, x + 46, y - 70);
  c.lineTo(x + 46, y);
  c.stroke();
  c.strokeStyle = 'rgba(27,34,30,.6)'; c.lineWidth = 2;
  c.beginPath();
  c.moveTo(x - 56, y);
  c.lineTo(x - 56, y - 70);
  c.quadraticCurveTo(x, y - 162, x + 56, y - 70);
  c.lineTo(x + 56, y);
  c.stroke();
  for (let i = 0; i < 6; i++) {
    const a = -Math.PI * .95 + i * .38;
    const rx = x + Math.cos(a) * 46, ry = y - 70 + Math.sin(a) * 66;
    c.fillStyle = active ? '#9ff3ff' : '#5f9fa8';
    c.beginPath(); c.arc(rx, ry, 2.6, 0, TAU); c.fill();
  }
  if (active) {
    c.save();
    c.globalCompositeOperation = 'lighter';
    const pg = c.createRadialGradient(x, y - 62, 6, x, y - 62, 80);
    pg.addColorStop(0, 'rgba(190,252,255,.85)');
    pg.addColorStop(.55, 'rgba(80,215,240,.45)');
    pg.addColorStop(1, 'rgba(40,170,210,0)');
    c.fillStyle = pg;
    c.beginPath();
    c.moveTo(x - 44, y - 2);
    c.lineTo(x - 44, y - 68);
    c.quadraticCurveTo(x, y - 146, x + 44, y - 68);
    c.lineTo(x + 44, y - 2);
    c.closePath(); c.fill();
    c.strokeStyle = 'rgba(200,255,255,.8)'; c.lineWidth = 2;
    for (let i = 0; i < 3; i++) {
      const rr = 20 + ((t * 22 + i * 18) % 46);
      c.globalAlpha = 1 - rr / 70;
      c.beginPath(); c.ellipse(x, y - 60, rr * .8, rr, 0, 0, TAU); c.stroke();
    }
    c.restore();
  }
  c.restore();
  // sign
  c.save();
  c.translate(x + 116, y - 76);
  c.fillStyle = '#8a6a43';
  roundRect(c, -4, -2, 7, 78, 2); c.fill();
  c.fillStyle = '#b18a55';
  roundRect(c, -40, -34, 80, 40, 4); c.fill();
  inkStroke(c, 1.8, 'rgba(50,34,20,.85)');
  text('PORTAL', 0, -16, 12, '#3a2716', 'center', '800');
  text(nextLabel || 'LEVEL 2', 0, -2, 11, '#3a2716', 'center', '700');
  c.restore();
}

""")

# ---------- 9. boss: damage only inside the arena, close to the boss ----------
rep("function levelQuestion(level) {",
    """const ARENA_X = 4230;      // left edge of the boss room
const BOSS_RANGE = 330;    // Nara must be this close to hurt the boss

function levelQuestion(level) {""")

block("function addCorrect() {", "function gameOver(reason) {", """function addCorrect() {
  const p = game.player;
  const pcx = p.x + p.w / 2;
  game.correct++;
  game.score += 10;
  p.swing = 1;
  Sound.correct();
  burst(pcx + 20, p.y + 10, '#ffe58a', 22, 5.5);
  popup(pcx + 22, p.y - 26, '+10', '#ffe27a');

  if (game.level === 3 && game.boss && game.boss.hp > 0 && !(game.boss.dying > 0)) {
    const b = game.boss;
    const inArena = pcx > ARENA_X + 12;
    const nearBoss = Math.abs(pcx - b.x) <= BOSS_RANGE;
    if (inArena && nearBoss) {
      game.beams.push({
        x1: pcx, y1: p.y + 18,
        x2: b.x - 30, y2: b.y - 90, life: .32, max: .32
      });
      Sound.beam();
      b.hp--;
      b.flash = .35;
      Sound.bossHit();
      game.shake = 8;
      burst(b.x, b.y - 70, '#c9a4ff', 16, 5);
      popup(b.x - 40, b.y - 170, 'HP BOSS -1', '#e6c4ff');
      if (b.hp <= 0) {
        b.dying = 1.2;
        game.flash = .6;
        setTimeout(() => { if (game.screen === 'game') victory(); }, 1100);
      }
    } else if (inArena) {
      popup(pcx, p.y - 40, 'DEKATI BOSS UNTUK MENYERANG!', '#ffd98a');
      Sound.ui();
    } else {
      popup(pcx, p.y - 40, 'MASUK ARENA BOSS DULU!', '#ffd98a');
      Sound.ui();
    }
  }

  const portalReady = game.correct >= game.target && game.level !== 3;
  if (portalReady && !game.portalActive) {
    game.portalActive = true;
    Sound.portal();
    popup(pcx, p.y - 60, 'SEGERA KE PORTAL!', '#9ff3ff');
  }
  game.orbs = [];
  if (portalReady) {
    game.orbDelay = 0;
  } else {
    game.question = levelQuestion(game.level);
    game.orbDelay = 0.55;
  }
}
""")

# ---------- 10. boss arena art ----------
rep("/* ============================================================\n   RENDER: GAMEPLAY",
    """/* ============================================================
   BOSS ARENA
   ============================================================ */
function drawBossArena(L) {
  const gy = 600, x0 = ARENA_X, x1 = L.width;
  const p = game.player;
  const inside = p.x + p.w / 2 > x0;
  const pulse = .5 + .5 * Math.sin(game.t * 3);

  ctx.save();
  // purple floor glow of the arena
  const fg = ctx.createLinearGradient(x0, 0, x1, 0);
  fg.addColorStop(0, 'rgba(130,60,200,0)');
  fg.addColorStop(.2, 'rgba(130,60,200,.16)');
  fg.addColorStop(1, 'rgba(160,70,225,.3)');
  ctx.fillStyle = fg;
  ctx.fillRect(x0, gy - 46, x1 - x0, 46);
  // rune dashes on the floor
  ctx.strokeStyle = 'rgba(210,160,255,' + (.35 + pulse * .3) + ')';
  ctx.lineWidth = 3;
  for (let x = x0 + 26; x < x1 - 10; x += 46) {
    ctx.beginPath(); ctx.moveTo(x, gy - 6); ctx.lineTo(x + 22, gy - 6); ctx.stroke();
  }
  // wall of light that marks the arena entrance
  const wallH = 322;
  const wg = ctx.createLinearGradient(x0, gy - wallH, x0, gy);
  wg.addColorStop(0, 'rgba(190,120,255,0)');
  wg.addColorStop(.45, 'rgba(180,110,250,' + (inside ? .10 : .20 + pulse * .10) + ')');
  wg.addColorStop(1, 'rgba(210,150,255,' + (inside ? .18 : .34) + ')');
  ctx.fillStyle = wg;
  ctx.fillRect(x0 - 4, gy - wallH, 8, wallH);
  // shimmer lines
  ctx.strokeStyle = 'rgba(235,200,255,' + (.3 + pulse * .25) + ')';
  ctx.lineWidth = 1.6;
  for (let i = 0; i < 3; i++) {
    const yy = gy - 40 - ((game.t * 40 + i * 110) % (wallH - 40));
    ctx.beginPath(); ctx.moveTo(x0 - 12, yy); ctx.lineTo(x0 + 12, yy - 10); ctx.stroke();
  }
  // stone pillars at the entrance
  [x0 - 16, x0 + 16].forEach((px, i) => {
    const g2 = ctx.createLinearGradient(px - 12, 0, px + 12, 0);
    g2.addColorStop(0, '#4a3f57'); g2.addColorStop(.5, '#6f6181'); g2.addColorStop(1, '#362d42');
    ctx.fillStyle = g2;
    roundRect(ctx, px - 10, gy - 118, 20, 118, 5); ctx.fill();
    inkStroke(ctx, 2, 'rgba(20,14,26,.8)');
    ctx.fillStyle = inside ? 'rgba(200,150,255,.9)' : 'rgba(160,110,220,.9)';
    ctx.beginPath(); ctx.arc(px, gy - 96, 4 + pulse * 1.6, 0, TAU); ctx.fill();
  });
  // arena sign
  ctx.translate(x0, gy - 150);
  ctx.fillStyle = '#7b5b7f';
  roundRect(ctx, -46, -20, 92, 40, 5); ctx.fill();
  inkStroke(ctx, 1.8, 'rgba(30,16,40,.85)');
  text('ARENA', 0, -4, 13, '#f4e8ff', 'center', '800');
  text('BOSS', 0, 10, 13, '#e2c6ff', 'center', '800');
  ctx.restore();
}

/* ============================================================
   RENDER: GAMEPLAY""")

rep("  if (L.portal) drawPortal(ctx, L.portal.x, L.portal.y, game.portalActive, game.t, 'LEVEL ' + (game.level + 1));",
    "  if (L.boss) drawBossArena(L);\n  if (L.portal) drawPortal(ctx, L.portal.x, L.portal.y, game.portalActive, game.t, 'LEVEL ' + (game.level + 1));")

# boss hint under the HP bar
rep("    text('RAJA KACAU  HP: ' + game.boss.hp + ' / ' + game.boss.max, bx + bw / 2, by + 18, 14, '#ffffff', 'center', '700');",
    """    text('RAJA KACAU  HP: ' + game.boss.hp + ' / ' + game.boss.max, bx + bw / 2, by + 18, 14, '#ffffff', 'center', '700');
    if (game.boss.hp > 0) {
      const pcx = game.player.x + game.player.w / 2;
      const close = Math.abs(pcx - game.boss.x) <= BOSS_RANGE;
      let hint = 'MASUK ARENA BOSS \\u2192';
      if (game.boss.arena && close) hint = 'SERANG! JAWABAN BENAR = HP BOSS -1';
      else if (game.boss.arena) hint = 'DEKATI BOSS UNTUK MENYERANG';
      text(hint, bx + bw / 2, by + bh + 16, 12, close && game.boss.arena ? '#ffe6a8' : 'rgba(228,210,255,.8)', 'center', '700');
    }""")

# ---------- 11. touch controls ----------
block("function drawTouchControls() {", "function drawHUD() {", """const TOUCH_LAYOUT = {
  left: { x: 26, y: H - 152, w: 104, h: 104 },
  right: { x: 148, y: H - 152, w: 104, h: 104 },
  jump: { x: W - 150, y: H - 176, w: 122, h: 122 }
};
function drawTouchControls() {
  const drawBtn = (k, label, glyph) => {
    const r = TOUCH_LAYOUT[k];
    const held = touchState[k];
    const cx = r.x + r.w / 2, cy = r.y + r.h / 2;
    const rad = r.w / 2 * (held ? .93 : 1);
    ctx.save();
    ctx.globalAlpha = held ? .95 : .62;
    const g = ctx.createRadialGradient(cx, cy - rad * .45, rad * .15, cx, cy, rad);
    if (held) {
      g.addColorStop(0, 'rgba(190,248,255,.6)');
      g.addColorStop(1, 'rgba(50,140,170,.75)');
    } else {
      g.addColorStop(0, 'rgba(32,50,58,.7)');
      g.addColorStop(1, 'rgba(8,16,20,.62)');
    }
    ctx.fillStyle = g;
    ctx.beginPath(); ctx.arc(cx, cy, rad, 0, TAU); ctx.fill();
    ctx.strokeStyle = held ? 'rgba(210,255,255,.95)' : 'rgba(255,255,255,.45)';
    ctx.lineWidth = 3; ctx.stroke();
    ctx.globalAlpha = held ? .85 : .45;
    ctx.strokeStyle = 'rgba(160,235,255,.6)'; ctx.lineWidth = 1.5;
    ctx.beginPath(); ctx.arc(cx, cy, rad - 10, 0, TAU); ctx.stroke();
    ctx.globalAlpha = 1;
    text(glyph, cx, cy + rad * .33, rad * .92, held ? '#ffffff' : 'rgba(235,250,255,.92)', 'center', '800');
    text(label, cx, cy - rad - 8, 11, 'rgba(220,240,245,.6)', 'center', '700');
    ctx.restore();
  };
  drawBtn('left', 'KIRI', '\\u25c0');
  drawBtn('right', 'KANAN', '\\u25b6');
  drawBtn('jump', 'LOMPAT', '\\u25b2');
}
""")

# ---------- 12. input ----------
block("cv.addEventListener('pointerdown', e => {", "function setSlider(id, v) {", """const touchPointers = new Map();
function refreshTouchState() {
  const v = { left: false, right: false, jump: false };
  touchPointers.forEach(k => { v[k] = true; });
  if (v.jump && !touchState.jump) touchJumpEdge = true;
  touchState.left = v.left; touchState.right = v.right; touchState.jump = v.jump;
}
function touchButtonAt(x, y) {
  if (!(settings.touch && game.screen === 'game' && !game.overlay && !game.narration)) return null;
  for (const k in TOUCH_LAYOUT) {
    const b = TOUCH_LAYOUT[k], pad = 14;
    if (x >= b.x - pad && x <= b.x + b.w + pad && y >= b.y - pad && y <= b.y + b.h + pad) return k;
  }
  return null;
}
cv.addEventListener('pointerdown', e => {
  e.preventDefault();
  Sound.init(); Sound.resume(); ensureMusic();
  const { x, y } = toCanvas(e);
  mouse.x = x; mouse.y = y; mouse.down = true; mouse.active = true;
  // settings sliders
  if (game.overlay && game.overlay.type === 'settings') {
    for (const s of sliderRects) {
      if (x >= s.x - 14 && x <= s.x + s.w + 14 && y >= s.y - 16 && y <= s.y + 24) {
        draggingSlider = s.id;
        setSlider(s.id, clamp((x - s.x) / s.w, 0, 1));
        return;
      }
    }
  }
  if (game.screen === 'game' && game.narration) { dismissNarration(); return; }
  // on-screen movement buttons (multi-touch aware)
  const tk = touchButtonAt(x, y);
  if (tk) {
    touchPointers.set(e.pointerId, tk);
    refreshTouchState();
    if (cv.setPointerCapture) { try { cv.setPointerCapture(e.pointerId); } catch (err) { } }
    return;
  }
  if (clickHot(x, y)) return;
  // generic click: cutscene
  if (game.screen === 'cutscene' && !game.overlay) {
    const doneT = CUT_TEXT.length / 42;
    if (game.cutT < doneT) game.cutT = doneT;
    else startLevel(1, true);
  }
});
cv.addEventListener('pointermove', e => {
  const { x, y } = toCanvas(e);
  mouse.x = x; mouse.y = y; mouse.active = true;
  if (draggingSlider) {
    const s = sliderRects.find(s => s.id === draggingSlider);
    if (s) setSlider(s.id, clamp((x - s.x) / s.w, 0, 1));
  }
  if (touchPointers.has(e.pointerId)) {
    const tk = touchButtonAt(x, y);
    if (tk) touchPointers.set(e.pointerId, tk); else touchPointers.delete(e.pointerId);
    refreshTouchState();
  }
});
function endPointer(e) {
  if (touchPointers.has(e.pointerId)) {
    touchPointers.delete(e.pointerId);
    refreshTouchState();
  }
}
cv.addEventListener('pointerup', e => { endPointer(e); mouse.down = false; draggingSlider = null; });
cv.addEventListener('pointercancel', e => { endPointer(e); mouse.down = false; draggingSlider = null; });
window.addEventListener('pointerup', e => { endPointer(e); mouse.down = false; draggingSlider = null; });
window.addEventListener('blur', () => { touchPointers.clear(); refreshTouchState(); });
cv.addEventListener('pointerleave', () => { mouse.active = false; });
""")

# keydown: unlock music on first gesture, level select escape
rep("window.addEventListener('keydown', e => {\n  Sound.init(); Sound.resume();",
    "window.addEventListener('keydown', e => {\n  Sound.init(); Sound.resume(); ensureMusic();")
rep("    else if (game.screen === 'cutscene') { game.screen = 'menu'; }",
    "    else if (game.screen === 'cutscene') { game.screen = 'menu'; }\n"
    "    else if (game.screen === 'levelselect') { game.screen = 'menu'; game.menuSel = 0; }")

# ---------- 13. render / update dispatch ----------
rep("  else if (game.screen === 'game') drawGame();\n  else if (game.screen === 'loading') drawLoading();",
    "  else if (game.screen === 'game') drawGame();\n  else if (game.screen === 'levelselect') drawLevelSelect(game.t);\n  else if (game.screen === 'loading') drawLoading();")
rep("  else if (game.screen === 'game') updateGame(dt);\n  else if (game.screen === 'loading') updateLoading(dt);",
    "  else if (game.screen === 'game') updateGame(dt);\n  else if (game.screen === 'levelselect') updateLevelSelect();\n  else if (game.screen === 'loading') updateLoading(dt);")
rep("  update(dt);\n  render();", "  update(dt);\n  syncMusic();\n  render();")

open(HTML, 'w', encoding='utf-8', newline='\r\n').write(s)
print('patched, size MB', round(len(s.encode('utf-8')) / 1024 / 1024, 2))

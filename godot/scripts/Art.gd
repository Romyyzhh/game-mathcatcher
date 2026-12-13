class_name Art
extends RefCounted

## Kumpulan fungsi gambar prosedural (tinta + cat air) untuk seluruh game.
## Semua fungsi ini HANYA boleh dipanggil dari dalam _draw() sebuah CanvasItem.
## Jika PNG asli tersedia di res://assets, node pemanggil dapat memakai tekstur
## tersebut; fungsi di sini adalah pengganti sementara yang aman.

const INK := Color("#1b221e")
const PAPER := Color("#f6efdc")
const GRASS := Color("#8fae6a")
const GRASS_LIGHT := Color("#b9cf8a")
const GRASS_DARK := Color("#5f7f49")
const DIRT := Color("#7b6350")
const DIRT_DARK := Color("#57463a")
const STONE := Color("#76767f")
const STONE_LIGHT := Color("#9a9aa4")
const STONE_DARK := Color("#4c4c56")
const WOOD := Color("#b08050")
const WOOD_DARK := Color("#7d5632")
const GOLD := Color("#f2c14e")
const GOLD_LIGHT := Color("#ffe9a6")
const CYAN := Color("#6fe0ea")
const CYAN_DEEP := Color("#1f8fa8")
const PURPLE := Color("#8b5cc7")
const PURPLE_DARK := Color("#4c2a72")
const RED := Color("#d9534f")
const SKIN := Color("#f0c9a0")
const SKIN_DARK := Color("#d6a97c")
const HAIR := Color("#5b3a24")
const TUNIC := Color("#3f6ea8")
const TUNIC_DARK := Color("#2d5182")
const SCARF := Color("#c94f3d")


static func hashf(n: float) -> float:
	var s := sin(n * 127.1 + 311.7) * 43758.5453
	return s - floor(s)


static func tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var r: Resource = load(path)
		if r is Texture2D:
			return r
	return null


static func ell(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, seg := 18) -> void:
	var pts := PackedVector2Array()
	for i in seg:
		var a := TAU * float(i) / float(seg)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)


static func poly(ci: CanvasItem, pts: PackedVector2Array, col: Color, ow := 0.0, ink: Color = INK) -> void:
	ci.draw_colored_polygon(pts, col)
	if ow > 0.0:
		var closed := pts.duplicate()
		closed.append(pts[0])
		ci.draw_polyline(closed, ink, ow, true)


static func rrect(ci: CanvasItem, r: Rect2, col: Color, rad := 6.0, ow := 0.0) -> void:
	ci.draw_rect(r, col)
	if rad > 0.0:
		for corner in [
			[r.position, Vector2(-1, -1)],
			[Vector2(r.end.x, r.position.y), Vector2(1, -1)],
			[r.end, Vector2(1, 1)],
			[Vector2(r.position.x, r.end.y), Vector2(-1, 1)],
		]:
			ci.draw_circle(corner[0], rad, col)
	if ow > 0.0:
		ci.draw_rect(r, INK, false, ow)


static func text(ci: CanvasItem, pos: Vector2, s: String, size: int, col: Color, shadow := true) -> void:
	var f: Font = ThemeDB.fallback_font
	if shadow:
		ci.draw_string(f, pos + Vector2(1.5, 2.0), s, HORIZONTAL_ALIGNMENT_CENTER, -1, size, Color(0, 0, 0, 0.45))
	ci.draw_string(f, pos, s, HORIZONTAL_ALIGNMENT_CENTER, -1, size, col)


static func text_left(ci: CanvasItem, pos: Vector2, s: String, size: int, col: Color) -> void:
	var f: Font = ThemeDB.fallback_font
	ci.draw_string(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


# ---------------------------------------------------------------- HATI / IKON

static func draw_heart(ci: CanvasItem, c: Vector2, r: float, filled := true, t := 0.0) -> void:
	var col := RED if filled else Color(0.35, 0.32, 0.32, 0.85)
	if filled:
		ell(ci, c + Vector2(0, 0), r * 1.35, r * 1.30, Color(0.95, 0.35, 0.30, 0.18))
	var pts := PackedVector2Array([
		c + Vector2(0, r * 0.95),
		c + Vector2(-r * 1.05, -r * 0.15),
		c + Vector2(-r * 0.9, -r * 0.75),
		c + Vector2(-r * 0.42, -r * 1.0),
		c + Vector2(0, -r * 0.62),
		c + Vector2(r * 0.42, -r * 1.0),
		c + Vector2(r * 0.9, -r * 0.75),
		c + Vector2(r * 1.05, -r * 0.15),
	])
	poly(ci, pts, col, r * 0.22)
	# kilau cat air
	ell(ci, c + Vector2(-r * 0.42, -r * 0.42), r * 0.24, r * 0.17, Color(1, 1, 1, 0.55))


static func draw_star(ci: CanvasItem, c: Vector2, r: float, col: Color = GOLD) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + float(i) * PI / 5.0
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(a) * rr, sin(a) * rr))
	poly(ci, pts, col, 2.0)


static func draw_hourglass_icon(ci: CanvasItem, c: Vector2, r: float) -> void:
	var wood := Color("#c9a26b")
	ci.draw_rect(Rect2(c + Vector2(-r * 0.75, -r), Vector2(r * 1.5, r * 0.26)), wood)
	ci.draw_rect(Rect2(c + Vector2(-r * 0.75, r * 0.74), Vector2(r * 1.5, r * 0.26)), wood)
	poly(ci, PackedVector2Array([
		c + Vector2(-r * 0.55, -r * 0.8),
		c + Vector2(r * 0.55, -r * 0.8),
		c + Vector2(0, r * 0.05),
	]), Color(0.85, 0.95, 1.0, 0.55), 2.0)
	poly(ci, PackedVector2Array([
		c + Vector2(-r * 0.55, r * 0.8),
		c + Vector2(r * 0.55, r * 0.8),
		c + Vector2(0, -r * 0.05),
	]), Color(0.95, 0.78, 0.35, 0.75), 2.0)
	ell(ci, c + Vector2(0, r * 0.5), r * 0.28, r * 0.14, GOLD)


static func draw_shield_icon(ci: CanvasItem, c: Vector2, r: float) -> void:
	var pts := PackedVector2Array([
		c + Vector2(0, -r),
		c + Vector2(r * 0.85, -r * 0.6),
		c + Vector2(r * 0.65, r * 0.45),
		c + Vector2(0, r),
		c + Vector2(-r * 0.65, r * 0.45),
		c + Vector2(-r * 0.85, -r * 0.6),
	])
	poly(ci, pts, CYAN, 2.5)
	poly(ci, PackedVector2Array([
		c + Vector2(0, -r * 0.72),
		c + Vector2(r * 0.38, -r * 0.1),
		c + Vector2(0, r * 0.7),
		c + Vector2(-r * 0.38, -r * 0.1),
	]), Color(1, 1, 1, 0.5))


static func draw_crystal(ci: CanvasItem, c: Vector2, r: float, col: Color = CYAN, t := 0.0) -> void:
	ell(ci, c, r * 1.5, r * 1.5, Color(col.r, col.g, col.b, 0.07 + 0.03 * sin(t * 2.0)))
	ell(ci, c, r * 1.05, r * 1.05, Color(col.r, col.g, col.b, 0.12))
	var pts := PackedVector2Array([
		c + Vector2(0, -r * 1.5),
		c + Vector2(r * 0.55, -r * 0.35),
		c + Vector2(r * 0.38, r * 1.1),
		c + Vector2(-r * 0.38, r * 1.1),
		c + Vector2(-r * 0.55, -r * 0.35),
	])
	poly(ci, pts, col, 2.5)
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -r * 1.5),
		c + Vector2(r * 0.55, -r * 0.35),
		c + Vector2(0, r * 1.1),
	]), Color(1, 1, 1, 0.28))
	ci.draw_line(c + Vector2(0, -r * 1.4), c + Vector2(0, r * 0.9), Color(1, 1, 1, 0.35), 1.5)


# ---------------------------------------------------------------- NARA

static func draw_nara(ci: CanvasItem, feet: Vector2, s: float, state: String, t: float,
		aim := 0.0, face := 1.0, hurt := 0.0, shield := 0.0) -> void:
	ci.draw_set_transform(feet, 0.0, Vector2(s * face, s))
	ell(ci, Vector2(0, 2), 24, 6, Color(0, 0, 0, 0.22))

	var run := state == "run"
	var airborne := state == "jump" or state == "fall"
	var phase := t * 11.0
	var bob := 0.0
	if run:
		bob = abs(sin(phase)) * 2.4
	elif airborne:
		bob = 0.0
	else:
		bob = sin(t * 2.4) * 1.4

	var hip := Vector2(0, -36 + bob)
	var lean := 0.10 if run else 0.0
	if state == "hurt":
		lean = -0.18

	# kaki
	var front := 0.0
	var back := 0.0
	if run:
		front = sin(phase) * 0.75
		back = -front
	elif airborne:
		front = 0.62 if state == "jump" else 0.3
		back = -0.5
	else:
		front = 0.08
		back = -0.08
	_limb(ci, hip, hip + Vector2(sin(front) * 24, cos(front) * 34), 6.0, Color("#4a3a30"))
	_limb(ci, hip, hip + Vector2(sin(back) * 24, cos(back) * 34), 6.0, Color("#3a2d26"))
	# sepatu
	ell(ci, hip + Vector2(sin(front) * 24 + 3, cos(front) * 34 + 1), 8, 4, Color("#2f2a28"))
	ell(ci, hip + Vector2(sin(back) * 24 - 2, cos(back) * 34 + 1), 8, 4, Color("#2f2a28"))

	var shoulder := Vector2(0, -60 + bob)
	# tunic
	var body_pts := PackedVector2Array([
		shoulder + Vector2(-13, 0),
		shoulder + Vector2(13, 0),
		hip + Vector2(15, 6),
		hip + Vector2(-15, 6),
	])
	poly(ci, body_pts, TUNIC, 2.5)
	poly(ci, PackedVector2Array([
		shoulder + Vector2(-13, 4),
		shoulder + Vector2(-4, 4),
		hip + Vector2(-5, 4),
		hip + Vector2(-15, 4),
	]), Color(0, 0, 0, 0.10))
	# sabuk + tas
	ci.draw_line(hip + Vector2(-15, 0), hip + Vector2(15, 0), WOOD_DARK, 4.0)
	ell(ci, hip + Vector2(-11, -2), 7, 8, Color("#8a5a34"))
	ci.draw_line(hip + Vector2(-11, -3), hip + Vector2(6, -24), Color("#6b4526"), 2.0)
	# syal
	poly(ci, PackedVector2Array([
		shoulder + Vector2(-12, -2),
		shoulder + Vector2(12, -2),
		shoulder + Vector2(12, 4),
		shoulder + Vector2(-12, 4),
	]), SCARF, 2.0)
	var flow := sin(t * 6.0) * 6.0
	poly(ci, PackedVector2Array([
		shoulder + Vector2(-10, 1),
		shoulder + Vector2(-16, 8),
		shoulder + Vector2(-24 - abs(flow) * 0.6, 4 + flow),
		shoulder + Vector2(-15, 2),
	]), SCARF, 1.5)

	# lengan kiri (ayun)
	var swing := sin(phase + PI) * 0.5 if run else 0.12 * sin(t * 2.4)
	var lhand := shoulder + Vector2(-13 + sin(swing) * 10, 16 + cos(swing) * 8)
	_limb(ci, shoulder + Vector2(-11, 2), lhand, 5.0, TUNIC_DARK)
	ell(ci, lhand, 3.5, 3.5, SKIN)

	# kepala
	var head := Vector2(0, -72 + bob)
	ell(ci, head, 12.5, 12.5, SKIN)
	ci.draw_circle(head, 12.5, SKIN)
	# rambut
	poly(ci, PackedVector2Array([
		head + Vector2(-13, 2),
		head + Vector2(-11, -11),
		head + Vector2(-2, -15),
		head + Vector2(10, -11),
		head + Vector2(13, -1),
		head + Vector2(6, -7),
		head + Vector2(-2, -12),
		head + Vector2(-8, -6),
	]), HAIR, 2.0)
	# kaca mata di dahi
	ci.draw_line(head + Vector2(-11, -3), head + Vector2(11, -3), Color("#4b3b2c"), 3.5)
	ell(ci, head + Vector2(-6, -4), 4.2, 3.4, Color("#d7e8ef"))
	ell(ci, head + Vector2(4, -4), 4.2, 3.4, Color("#d7e8ef"))
	# mata + mulut
	ci.draw_circle(head + Vector2(3, 4), 1.6, INK)
	ci.draw_circle(head + Vector2(-3.5, 4), 1.6, INK)
	ci.draw_line(head + Vector2(-1.5, 8), head + Vector2(2, 8.5), INK, 1.4)

	# jaring (tangan kanan)
	var hand := shoulder + Vector2(14, 14)
	var dir := Vector2(cos(aim), sin(aim))
	var pole_end := hand + dir * 42.0
	_limb(ci, shoulder + Vector2(11, 2), hand, 5.0, TUNIC_DARK)
	ell(ci, hand, 3.5, 3.5, SKIN)
	ci.draw_line(hand, pole_end, Color("#c9a26b"), 3.4)
	ci.draw_line(hand, pole_end, Color(0, 0, 0, 0.25), 1.0)
	var hoop_c := pole_end + dir * 12.0
	var perp := Vector2(-dir.y, dir.x)
	var hoop := PackedVector2Array()
	for i in 22:
		var a := TAU * float(i) / 22.0
		hoop.append(hoop_c + dir * cos(a) * 17.0 + perp * sin(a) * 13.0)
	ci.draw_polyline(hoop, Color(0.92, 0.92, 0.86, 0.35), 6.0, true)
	ci.draw_polyline(hoop, Color("#e8e2cf"), 2.0, true)
	for i in 5:
		var a2 := TAU * float(i) / 5.0
		ci.draw_line(hoop_c, hoop_c + dir * cos(a2) * 16.0 + perp * sin(a2) * 12.0, Color(1, 1, 1, 0.35), 1.0)

	if hurt > 0.0:
		ell(ci, Vector2(0, -44), 26, 42, Color(1, 0.2, 0.2, 0.35 * hurt))
	if shield > 0.0:
		ell(ci, Vector2(0, -44), 42, 50, Color(CYAN.r, CYAN.g, CYAN.b, 0.12 + 0.06 * sin(t * 8.0)))
		ci.draw_arc(Vector2(0, -44), 40, 0, TAU, 40, Color(CYAN.r, CYAN.g, CYAN.b, 0.8), 2.5, true)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _limb(ci: CanvasItem, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	ci.draw_line(a, b, INK, w + 2.4, true)
	ci.draw_line(a, b, col, w, true)


# ---------------------------------------------------------------- MUSUH

static func draw_bat(ci: CanvasItem, c: Vector2, s: float, wing: float, face := 1.0, t := 0.0) -> void:
	ci.draw_set_transform(c, 0.0, Vector2(s * face, s))
	var flap := sin(wing) * 14.0
	# sayap
	poly(ci, PackedVector2Array([
		Vector2(-6, -2),
		Vector2(-30, -14 - flap * 0.6),
		Vector2(-44, 4 - flap),
		Vector2(-26, 10 - flap * 0.3),
		Vector2(-8, 8),
	]), Color("#5f3f96"), 2.0)
	poly(ci, PackedVector2Array([
		Vector2(6, -2),
		Vector2(30, -14 - flap * 0.6),
		Vector2(44, 4 - flap),
		Vector2(26, 10 - flap * 0.3),
		Vector2(8, 8),
	]), Color("#5f3f96"), 2.0)
	# badan
	ell(ci, Vector2(0, 2), 13, 15, Color("#8b5cc7"))
	ell(ci, Vector2(0, 6), 8, 8, Color("#a97fe0"))
	# telinga
	poly(ci, PackedVector2Array([Vector2(-8, -9), Vector2(-4, -22), Vector2(-1, -8)]), Color("#7a4fb5"), 1.6)
	poly(ci, PackedVector2Array([Vector2(8, -9), Vector2(4, -22), Vector2(1, -8)]), Color("#7a4fb5"), 1.6)
	# mata
	ell(ci, Vector2(-4.5, -1), 3.4, 3.2, Color("#ffe066"))
	ell(ci, Vector2(4.5, -1), 3.4, 3.2, Color("#ffe066"))
	ci.draw_circle(Vector2(-4.5, -1), 1.5, INK)
	ci.draw_circle(Vector2(4.5, -1), 1.5, INK)
	# gading
	poly(ci, PackedVector2Array([Vector2(-3, 8), Vector2(0, 12), Vector2(1, 8)]), Color("#f6efdc"))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_boss(ci: CanvasItem, c: Vector2, s: float, t: float, state := "idle", flash := 0.0) -> void:
	ci.draw_set_transform(c, 0.0, Vector2(s, s))
	var float_y := sin(t * 1.6) * 10.0
	ci.draw_set_transform(c + Vector2(0, float_y), 0.0, Vector2(s, s))
	# aura
	ell(ci, Vector2(0, 10), 95, 105, Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.10 + 0.04 * sin(t * 3.0)))
	ell(ci, Vector2(0, 10), 70, 80, Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.10))
	# jubah
	var cloak := PackedVector2Array([
		Vector2(-4, -110),
		Vector2(30, -96),
		Vector2(56, 20 + sin(t * 2.0) * 5),
		Vector2(40, 78),
		Vector2(0, 92),
		Vector2(-40, 78),
		Vector2(-56, 20 - sin(t * 2.0) * 5),
		Vector2(-30, -96),
	])
	poly(ci, cloak, Color("#241333"), 3.5)
	poly(ci, PackedVector2Array([
		Vector2(-30, -96),
		Vector2(-14, -40),
		Vector2(-6, 78),
		Vector2(-40, 78),
		Vector2(-56, 20),
	]), Color("#311a45"))
	# kerah
	poly(ci, PackedVector2Array([
		Vector2(-28, -100),
		Vector2(0, -84),
		Vector2(28, -100),
		Vector2(18, -72),
		Vector2(0, -64),
		Vector2(-18, -72),
	]), Color("#4c2a72"), 2.5)
	# wajah bayangan
	ell(ci, Vector2(0, -72), 23, 24, Color("#120a1c"))
	# mahkota
	poly(ci, PackedVector2Array([
		Vector2(-26, -94),
		Vector2(-20, -116),
		Vector2(-10, -102),
		Vector2(0, -124),
		Vector2(10, -102),
		Vector2(20, -116),
		Vector2(26, -94),
	]), GOLD, 2.5)
	for i in 3:
		ci.draw_circle(Vector2(-16 + i * 16, -123 + abs(i - 1) * 10), 3.0, Color("#c0392b"))
	# mata
	var eye_glow := 0.75 + 0.25 * sin(t * 5.0)
	ell(ci, Vector2(-9, -74), 5.5, 3.6, Color(1, 0.12, 0.12, eye_glow))
	ell(ci, Vector2(9, -74), 5.5, 3.6, Color(1, 0.12, 0.12, eye_glow))
	ci.draw_circle(Vector2(-9, -74), 1.8, Color("#ffd0c0"))
	ci.draw_circle(Vector2(9, -74), 1.8, Color("#ffd0c0"))
	# tangan + bola sihir
	for side in [-1.0, 1.0]:
		var h := Vector2(52 * side, -36 + sin(t * 2.0 + side) * 4)
		_limb(ci, Vector2(24 * side, -70), h, 6.0, Color("#3a2050"))
		ell(ci, h, 9, 9, Color("#2a1538"))
		if state == "cast":
			ell(ci, h + Vector2(0, -6), 20, 20, Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.30))
			ell(ci, h + Vector2(0, -6), 11, 11, Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.85))
			ci.draw_arc(h + Vector2(0, -6), 15, 0, TAU, 20, Color(0.95, 0.8, 1.0, 0.7), 2.0, true)
	if flash > 0.0:
		ell(ci, Vector2(0, -20), 70, 100, Color(1, 0.9, 0.5, 0.45 * flash))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_dark_orb(ci: CanvasItem, c: Vector2, r: float, t := 0.0) -> void:
	ell(ci, c, r * 1.9, r * 1.9, Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.16))
	ell(ci, c, r * 1.3, r * 1.3, Color(0.45, 0.2, 0.7, 0.45))
	ell(ci, c, r, r, Color("#3a1f52"))
	ci.draw_arc(c, r * 1.15, t * 2.0, t * 2.0 + 4.2, 16, Color(0.85, 0.55, 1.0, 0.9), 2.0, true)
	ci.draw_circle(c + Vector2(-r * 0.3, -r * 0.3), r * 0.25, Color(1, 1, 1, 0.45))


static func draw_light_beam(ci: CanvasItem, a: Vector2, b: Vector2, t := 0.0) -> void:
	var dir := (b - a).normalized()
	var perp := Vector2(-dir.y, dir.x)
	ci.draw_line(a, b, Color(GOLD.r, GOLD.g, GOLD.b, 0.25), 22.0, true)
	ci.draw_line(a, b, Color(GOLD.r, GOLD.g, GOLD.b, 0.55), 10.0, true)
	ci.draw_line(a, b, Color(1, 0.97, 0.85, 0.95), 3.0, true)
	for i in 5:
		var tt := fmod(t * 2.0 + float(i) * 0.2, 1.0)
		var p := a.lerp(b, tt)
		ell(ci, p, 5, 5, Color(1, 0.95, 0.7, 0.6))


# ---------------------------------------------------------------- MEDAN / PLATFORM

static func draw_ground(ci: CanvasItem, rect: Rect2, kind := "forest", seed := 0.0) -> void:
	var top := rect.position.y
	var x0 := rect.position.x
	var x1 := rect.end.x
	var base := DIRT if kind == "forest" else (STONE if kind == "cave" else Color("#6a6270"))
	if kind == "castle":
		base = Color("#655c6b")
	# badan
	ci.draw_rect(rect, base)
	# tepi bawah lebih gelap
	ci.draw_rect(Rect2(x0, rect.end.y - 10, rect.size.x, 10), base.darkened(0.25))
	# pola bata / batu
	var rows := int(rect.size.y / 34.0)
	for r in rows:
		var y := top + 24 + r * 34
		if y > rect.end.y - 6:
			break
		var off := 0.0 if r % 2 == 0 else 34.0
		var x := x0 + off
		while x < x1 - 8:
			var w: float = minf(64.0, x1 - x - 2)
			var shade := 0.06 + 0.06 * hashf(x * 0.13 + r * 3.1 + seed)
			ci.draw_rect(Rect2(x + 1, y, w - 3, 30), base.darkened(shade))
			ci.draw_rect(Rect2(x + 1, y, w - 3, 30), Color(0, 0, 0, 0.18), false, 1.0)
			x += 68.0
	# permukaan
	if kind == "forest":
		var wave := PackedVector2Array()
		var x := x0
		while x <= x1:
			wave.append(Vector2(x, top + sin(x * 0.05 + seed) * 2.0))
			x += 12.0
		wave.append(Vector2(x1, top + 18))
		wave.append(Vector2(x0, top + 18))
		poly(ci, wave, GRASS, 0.0)
		ci.draw_rect(Rect2(x0, top + 14, rect.size.x, 8), GRASS_DARK)
		# rumput liar
		var gx := x0 + 6.0
		while gx < x1 - 4:
			var h := 5.0 + hashf(gx * 0.7 + seed) * 6.0
			ci.draw_line(Vector2(gx, top + 2), Vector2(gx + 2.5, top - h), GRASS_LIGHT, 1.8)
			ci.draw_line(Vector2(gx + 4, top + 2), Vector2(gx + 4, top - h * 0.7), GRASS_DARK, 1.6)
			gx += 15.0
		# akar menggantung
		for i in 3:
			var rx: float = x0 + 30 + hashf(seed + i * 5.3) * maxf(1.0, rect.size.x - 60)
			var y0: float = top + 24
			var yy: float = y0 + 18 + hashf(rx) * 26
			ci.draw_line(Vector2(rx, y0), Vector2(rx + sin(rx) * 6, yy), Color(0.25, 0.2, 0.16, 0.5), 2.0)
		# batu kecil
		for i in 4:
			var bx: float = x0 + 20 + hashf(seed * 1.7 + i) * maxf(1.0, rect.size.x - 40)
			ell(ci, Vector2(bx, top + 34 + (i % 2) * 24), 7, 5, base.darkened(0.12))
	else:
		ci.draw_rect(Rect2(x0, top, rect.size.x, 10), STONE_LIGHT if kind == "cave" else Color("#857a8c"))
		ci.draw_rect(Rect2(x0, top + 10, rect.size.x, 6), Color(0, 0, 0, 0.25))
		# lumut batu
		var mx := x0
		while mx < x1:
			if hashf(mx) > 0.6:
				ell(ci, Vector2(mx, top + 4), 10, 4, Color(0.45, 0.6, 0.45, 0.55))
			mx += 46.0
	ci.draw_rect(Rect2(x0, top - 1, rect.size.x, rect.size.y), INK, false, 2.5)


static func draw_grass_platform(ci: CanvasItem, rect: Rect2, seed := 0.0) -> void:
	# pulau tanah melayang dengan akar
	var r := rect
	ci.draw_rect(r, DIRT)
	var pts := PackedVector2Array([
		r.position + Vector2(0, -3),
		Vector2(r.end.x, r.position.y - 3),
		Vector2(r.end.x - 8, r.end.y),
		Vector2(r.position.x + 10, r.end.y),
	])
	poly(ci, pts, DIRT, 2.5)
	var wave := PackedVector2Array()
	var x := r.position.x
	while x <= r.end.x:
		wave.append(Vector2(x, r.position.y + sin(x * 0.08 + seed) * 2.0))
		x += 10.0
	wave.append(Vector2(r.end.x, r.position.y + 14))
	wave.append(Vector2(r.position.x, r.position.y + 14))
	poly(ci, wave, GRASS, 0.0)
	ci.draw_rect(Rect2(r.position.x, r.position.y + 10, r.size.x, 6), GRASS_DARK)
	ci.draw_rect(Rect2(r.position.x, r.position.y - 3, r.size.x, r.size.y + 3), INK, false, 2.0)
	# akar
	for i in 3:
		var rx := r.position.x + 16 + i * (r.size.x / 4.0)
		var len := 14.0 + hashf(rx + seed) * 26.0
		ci.draw_line(Vector2(rx, r.end.y - 2), Vector2(rx + sin(rx) * 5, r.end.y + len), Color(0.22, 0.17, 0.13, 0.75), 2.4)


static func draw_bridge(ci: CanvasItem, rect: Rect2) -> void:
	var y := rect.position.y
	# tali
	ci.draw_arc(Vector2(rect.position.x, y - 18), rect.size.x * 0.5, 0.15, PI - 0.15, 24, Color("#6b4a2c"), 2.0, true)
	# papan
	var x := rect.position.x + 4
	while x < rect.end.x - 6:
		ci.draw_rect(Rect2(x, y + sin(x * 0.05) * 2.5, 12, 8), WOOD)
		ci.draw_rect(Rect2(x, y + sin(x * 0.05) * 2.5, 12, 8), INK, false, 1.5)
		x += 16.0
	# tiang penopang
	for px in [rect.position.x + 10, rect.end.x - 10]:
		ci.draw_line(Vector2(px, y), Vector2(px, rect.end.y), WOOD_DARK, 6.0)


static func draw_spikes(ci: CanvasItem, rect: Rect2) -> void:
	var base_y := rect.end.y - 6
	ci.draw_rect(Rect2(rect.position.x, base_y, rect.size.x, 6), STONE_DARK)
	var x := rect.position.x + 2
	var i := 0
	while x < rect.end.x - 4:
		var h := rect.size.y - 8
		var pts := PackedVector2Array([
			Vector2(x, base_y),
			Vector2(x + 9, base_y - h),
			Vector2(x + 18, base_y),
		])
		poly(ci, pts, Color("#c7c9d2") if i % 2 == 0 else Color("#a8abb6"), 1.8)
		ci.draw_line(Vector2(x + 9, base_y - h + 3), Vector2(x + 9, base_y - 2), Color(1, 1, 1, 0.4), 1.4)
		x += 18.0
		i += 1


static func draw_portal(ci: CanvasItem, c: Vector2, active: bool, t := 0.0, scale := 1.0) -> void:
	ci.draw_set_transform(c, 0.0, Vector2(scale, scale))
	# lengkungan batu
	var arch := PackedVector2Array()
	arch.append(Vector2(-56, 60))
	arch.append(Vector2(-56, -30))
	for i in 13:
		var a := PI + PI * float(i) / 12.0
		arch.append(Vector2(cos(a) * 56, sin(a) * 56 - 30))
	arch.append(Vector2(56, 60))
	arch.append(Vector2(38, 60))
	arch.append(Vector2(38, -30))
	for i in 13:
		var a2 := PI + PI * float(1.0 - float(i) / 12.0)
		arch.append(Vector2(cos(a2) * 38, sin(a2) * 38 - 30))
	arch.append(Vector2(-38, 60))
	poly(ci, arch, Color("#7d7f88"), 3.0)
	# ukiran rune
	for i in 5:
		var a3 := PI + PI * (0.18 + 0.16 * i)
		var p := Vector2(cos(a3) * 47, sin(a3) * 47 - 30)
		ci.draw_rect(Rect2(p - Vector2(3, 5), Vector2(6, 10)), CYAN if active else Color("#4d6a70"))
	if active:
		ell(ci, Vector2(0, 10), 34, 48, Color(CYAN.r, CYAN.g, CYAN.b, 0.18 + 0.06 * sin(t * 4.0)))
		ell(ci, Vector2(0, 10), 26, 40, Color(CYAN.r, CYAN.g, CYAN.b, 0.35))
		for i in 3:
			ci.draw_arc(Vector2(0, 10), 12 + i * 7, t * (1.0 + i * 0.4), t * (1.0 + i * 0.4) + 4.4, 20, Color(0.85, 1.0, 1.0, 0.6), 2.0, true)
	else:
		ell(ci, Vector2(0, 10), 28, 40, Color(0.1, 0.15, 0.17, 0.55))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_orb(ci: CanvasItem, c: Vector2, r: float, label: String, correct: bool, t := 0.0) -> void:
	var col := GOLD if correct else Color("#e08a3c")
	if correct:
		ell(ci, c, r * 2.2, r * 2.2, Color(GOLD.r, GOLD.g, GOLD.b, 0.10 + 0.04 * sin(t * 3.0)))
		ell(ci, c, r * 1.45, r * 1.45, Color(GOLD.r, GOLD.g, GOLD.b, 0.22))
		ci.draw_arc(c, r * 1.7, t * 1.4, t * 1.4 + 5.0, 30, Color(1, 0.96, 0.75, 0.55), 2.0, true)
	else:
		ell(ci, c, r * 1.7, r * 1.7, Color(col.r, col.g, col.b, 0.14))
		ell(ci, c, r * 1.3, r * 1.3, Color(0.6, 0.35, 0.75, 0.20))
	ell(ci, c, r, r, col)
	ell(ci, c + Vector2(-r * 0.25, -r * 0.3), r * 0.55, r * 0.5, Color(1, 1, 1, 0.28))
	ci.draw_arc(c, r, 0, TAU, 28, INK, 2.0, true)
	text(ci, c + Vector2(0, r * 0.36), label, int(r * 1.05), Color("#3a2b16"))


static func draw_item(ci: CanvasItem, c: Vector2, kind: String, t := 0.0) -> void:
	ell(ci, c, 22, 22, Color(1, 1, 1, 0.08))
	match kind:
		"heart":
			draw_heart(ci, c, 13)
		"hourglass":
			draw_hourglass_icon(ci, c, 15)
		"shield":
			draw_shield_icon(ci, c, 16)
		_:
			draw_orb(ci, c, 14, "?", true, t)


# ---------------------------------------------------------------- LATAR

static func draw_menu(ci: CanvasItem, size: Vector2, t: float) -> void:
	# gradasi ruang kuil
	for i in 24:
		var k := float(i) / 23.0
		var col := Color("#0a1215").lerp(Color("#1b3034"), k)
		ci.draw_rect(Rect2(0, size.y * k, size.x, size.y / 22.0 + 2), col)
	# cahaya volumetrik
	for i in 4:
		var x := size.x * (0.58 + i * 0.09)
		var w := 90.0 + i * 30.0
		poly(ci, PackedVector2Array([
			Vector2(x, -20),
			Vector2(x + w, -20),
			Vector2(x + w * 0.4 + 260, size.y),
			Vector2(x + 60, size.y),
		]), Color(0.55, 0.85, 0.9, 0.035 + i * 0.008))
	# pilar kuil kiri
	for i in 4:
		var x := 30.0 + i * 150.0
		var h := size.y * (0.62 + 0.1 * hashf(i))
		ci.draw_rect(Rect2(x, size.y - h, 54, h), Color("#101b1d"))
		ci.draw_rect(Rect2(x - 10, size.y - h - 18, 74, 20), Color("#0c1618"))
		# sulur
		for j in 3:
			var yy := size.y - h + 30 + j * 70
			ci.draw_line(Vector2(x + 50, yy), Vector2(x + 50 + sin(yy * 0.05) * 26, yy + 40), Color(0.18, 0.34, 0.24, 0.8), 3.0)
	# lantai
	ci.draw_rect(Rect2(0, size.y * 0.86, size.x, size.y * 0.14), Color("#131e1d"))
	# cahaya kristal
	var cc := Vector2(size.x * 0.66, size.y * 0.56)
	ell(ci, cc, 230, 220, Color(CYAN.r, CYAN.g, CYAN.b, 0.07 + 0.02 * sin(t * 1.6)))
	ell(ci, cc, 120, 120, Color(CYAN.r, CYAN.g, CYAN.b, 0.10))
	# kristal besar retak
	var pts := PackedVector2Array([
		cc + Vector2(-8, -170),
		cc + Vector2(62, -96),
		cc + Vector2(52, 26),
		cc + Vector2(6, 130),
		cc + Vector2(-48, 34),
		cc + Vector2(-58, -92),
	])
	poly(ci, pts, CYAN, 3.0)
	ci.draw_colored_polygon(PackedVector2Array([
		cc + Vector2(-8, -170), cc + Vector2(62, -96), cc + Vector2(-2, 130),
	]), Color(1, 1, 1, 0.16))
	ci.draw_line(cc + Vector2(-8, -168), cc + Vector2(-14, -20), Color(1, 1, 1, 0.5), 2.0)
	ci.draw_line(cc + Vector2(-14, -20), cc + Vector2(30, 90), Color(0.4, 0.9, 1.0, 0.65), 2.0)
	ci.draw_line(cc + Vector2(-14, -20), cc + Vector2(24, -70), Color(0.4, 0.9, 1.0, 0.5), 2.0)
	# angka melayang
	var nums := ["3", "5", "8", "12", "+", "×"]
	var f: Font = ThemeDB.fallback_font
	for i in nums.size():
		var a := t * 0.5 + TAU * float(i) / nums.size()
		var p := cc + Vector2(cos(a) * (150 + i * 4), sin(a) * (120 + i * 6))
		ci.draw_string(f, p, nums[i], HORIZONTAL_ALIGNMENT_CENTER, -1, 30 + (i % 3) * 4, Color(0.75, 0.98, 1.0, 0.9))
	# Nara di tebing kanan
	var ledge := Rect2(size.x * 0.78, size.y * 0.78, size.x * 0.24, size.y * 0.24)
	ci.draw_rect(ledge, Color("#1a2523"))
	ci.draw_rect(Rect2(ledge.position.x, ledge.position.y, ledge.size.x, 12), Color("#233330"))
	draw_nara(ci, Vector2(size.x * 0.86, size.y * 0.80), 1.5, "idle", t, -1.15, -1.0)


static func draw_backdrop(ci: CanvasItem, theme: String, cam: Vector2, size: Vector2, t: float) -> void:
	match theme:
		"cave":
			_backdrop_cave(ci, cam, size, t)
		"castle":
			_backdrop_castle(ci, cam, size, t)
		_:
			_backdrop_forest(ci, cam, size, t)


static func _backdrop_forest(ci: CanvasItem, cam: Vector2, size: Vector2, t: float) -> void:
	for i in 22:
		var k := float(i) / 21.0
		var col := Color("#dfe6bd").lerp(Color("#9fbb84"), k)
		ci.draw_rect(Rect2(0, size.y * k, size.x, size.y / 20.0 + 2), col)
	# matahari
	ell(ci, Vector2(size.x * 0.72, size.y * 0.2), 190, 190, Color(1, 0.98, 0.82, 0.30))
	ell(ci, Vector2(size.x * 0.72, size.y * 0.2), 90, 90, Color(1, 0.99, 0.9, 0.55))
	# berkas cahaya
	for i in 4:
		poly(ci, PackedVector2Array([
			Vector2(size.x * (0.6 + i * 0.08), -30),
			Vector2(size.x * (0.66 + i * 0.08), -30),
			Vector2(size.x * (0.25 + i * 0.12), size.y),
			Vector2(size.x * (0.05 + i * 0.12), size.y),
		]), Color(1, 0.98, 0.8, 0.055))
	# lapisan pohon jauh
	_forest_trees(ci, cam, size, 0.18, Color("#a9c194"), 330.0, 0.75)
	_forest_trees(ci, cam, size, 0.36, Color("#8caa79"), 400.0, 0.95)
	# kabut
	ci.draw_rect(Rect2(0, size.y * 0.6, size.x, 90), Color(0.95, 0.98, 0.85, 0.13))
	# pohon dekat
	_forest_trees(ci, cam, size, 0.62, Color("#5d7e52"), 470.0, 1.25)
	# daun terbang
	for i in 14:
		var px := fmod(hashf(i * 3.7) * size.x - cam.x * 0.5 + t * (16 + i * 2), size.x + 100) - 50
		var py := fmod(hashf(i * 9.1) * size.y + t * (20 + i * 3), size.y)
		ell(ci, Vector2(px, py), 4, 2.5, Color(0.9, 0.85, 0.5, 0.55), 8)


static func _forest_trees(ci: CanvasItem, cam: Vector2, size: Vector2, factor: float, col: Color, base_y: float, scale: float) -> void:
	var spacing := 340.0 * scale
	var par := cam.x * factor
	var start := -spacing - fmod(par, spacing)
	var i := int(floor(par / spacing)) - 1
	var x := start
	while x < size.x + spacing:
		var h := (330.0 + hashf(i * 2.3) * 200.0) * scale
		var w := (22.0 + hashf(i * 5.1) * 12.0) * scale
		var by := base_y + hashf(i * 7.7) * 70.0
		# batang
		poly(ci, PackedVector2Array([
			Vector2(x, by), Vector2(x + w, by), Vector2(x + w * 0.72, by - h), Vector2(x + w * 0.3, by - h),
		]), col.darkened(0.18))
		# kanopi
		for k in 4:
			var cx := x + w * 0.5 + (hashf(i + k * 3.3) - 0.5) * 150.0 * scale
			var cy := by - h + (hashf(i * 4.4 + k) - 0.4) * 70.0
			ell(ci, Vector2(cx, cy), (80 + hashf(i + k) * 60) * scale, (55 + hashf(i * 2 + k) * 35) * scale, col, 12)
		x += spacing
		i += 1
	# semak bawah
	ci.draw_rect(Rect2(0, size.y * 0.87, size.x, size.y * 0.13), Color("#6c8a58"))


static func _backdrop_cave(ci: CanvasItem, cam: Vector2, size: Vector2, t: float) -> void:
	for i in 22:
		var k := float(i) / 21.0
		var col := Color("#0d1a1c").lerp(Color("#1d3336"), k)
		ci.draw_rect(Rect2(0, size.y * k, size.x, size.y / 20.0 + 2), col)
	# cahaya kristal jauh
	ell(ci, Vector2(size.x * 0.3, size.y * 0.55), 240, 200, Color(CYAN.r, CYAN.g, CYAN.b, 0.07))
	ell(ci, Vector2(size.x * 0.75, size.y * 0.5), 200, 180, Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.08))
	# stalaktit jauh
	var par := cam.x * 0.2
	var start := -fmod(par, 240.0) - 240.0
	var x := start
	var i := int(floor(par / 240.0)) - 1
	while x < size.x + 240:
		var h := 120.0 + hashf(i * 3.1) * 190.0
		var w := 38.0 + hashf(i * 5.7) * 34.0
		poly(ci, PackedVector2Array([
			Vector2(x, -10), Vector2(x + w, -10), Vector2(x + w * 0.5, h),
		]), Color("#16282b"), 0.0)
		x += 240.0
		i += 1
	# dinding batu
	for j in 3:
		var bx := fmod(hashf(j * 7.1) * 2000.0 - cam.x * 0.35, 2400.0) - 500
		poly(ci, PackedVector2Array([
			Vector2(bx, size.y * 0.72),
			Vector2(bx + 260, size.y * 0.66),
			Vector2(bx + 420, size.y),
			Vector2(bx - 60, size.y),
		]), Color("#1b2f31"))
	# stalaktit dekat
	par = cam.x * 0.5
	start = -fmod(par, 300.0) - 300.0
	x = start
	i = int(floor(par / 300.0)) - 1
	while x < size.x + 300:
		var h := 60.0 + hashf(i * 8.3) * 140.0
		poly(ci, PackedVector2Array([
			Vector2(x, -10), Vector2(x + 60, -10), Vector2(x + 30, h),
		]), Color("#0f1f21"))
		x += 300.0
		i += 1
	# kristal
	for j in 10:
		var px := fmod(hashf(j * 2.9) * size.x - cam.x * 0.45 + j * 120.0, size.x + 200) - 100
		var py := 180.0 + hashf(j * 4.4) * 380.0
		var col := CYAN if j % 2 == 0 else PURPLE
		var amp := 0.35 + 0.12 * sin(t * 2.0 + j)
		ell(ci, Vector2(px, py), 46, 46, Color(col.r, col.g, col.b, 0.10 * amp * 3.0))
		draw_crystal(ci, Vector2(px, py), 13 + hashf(j) * 8, col, t + j)


static func _backdrop_castle(ci: CanvasItem, cam: Vector2, size: Vector2, t: float) -> void:
	for i in 22:
		var k := float(i) / 21.0
		var col := Color("#0f0d18").lerp(Color("#241d2e"), k)
		ci.draw_rect(Rect2(0, size.y * k, size.x, size.y / 20.0 + 2), col)
	# jendela gotik dengan senja
	var par := cam.x * 0.25
	for i in 4:
		var wx := fmod(i * 380.0 - par, size.x + 380) - 160
		var wy := 110.0
		var w := 150.0
		var h := 300.0
		var win := PackedVector2Array([
			Vector2(wx, wy + h), Vector2(wx, wy + 70),
			Vector2(wx + w * 0.5, wy), Vector2(wx + w, wy + 70), Vector2(wx + w, wy + h),
		])
		poly(ci, win, Color("#2d3550"), 3.0)
		poly(ci, PackedVector2Array([
			Vector2(wx + 8, wy + h - 8), Vector2(wx + 8, wy + 76),
			Vector2(wx + w * 0.5, wy + 10), Vector2(wx + w - 8, wy + 76), Vector2(wx + w - 8, wy + h - 8),
		]), Color("#4a4a72"))
		ci.draw_line(Vector2(wx + w * 0.5, wy + 6), Vector2(wx + w * 0.5, wy + h), Color("#171522"), 4.0)
		ci.draw_line(Vector2(wx, wy + 170), Vector2(wx + w, wy + 170), Color("#171522"), 4.0)
	# pilar
	for i in 5:
		var px := fmod(i * 300.0 - par * 1.4, size.x + 300) - 120
		ci.draw_rect(Rect2(px, 40, 46, size.y * 0.78), Color("#1a1424"))
		ci.draw_rect(Rect2(px - 8, 28, 62, 22), Color("#221a30"))
	# obor
	for i in 3:
		var px2 := fmod(i * 420.0 - par * 1.1, size.x + 420) - 100
		var py := 300.0
		ci.draw_line(Vector2(px2, py), Vector2(px2, py + 46), Color("#3a2a1e"), 5.0)
		var fl := 12 + sin(t * 9.0 + i) * 3
		ell(ci, Vector2(px2, py - 6), fl * 0.7, fl, Color(1, 0.6, 0.2, 0.85))
		ell(ci, Vector2(px2, py - 10), fl * 0.4, fl * 0.7, Color(1, 0.95, 0.6, 0.9))
		ell(ci, Vector2(px2, py - 6), 60, 60, Color(1, 0.55, 0.2, 0.10))
	# rantai
	for i in 6:
		var cx := fmod(i * 230.0 - par * 1.7, size.x + 230) - 80
		var cl := 90.0 + hashf(i * 3.9) * 130.0
		for j in int(cl / 14.0):
			ci.draw_rect(Rect2(cx, j * 14.0, 7, 9), Color("#2a2434"))
	# lantai
	ci.draw_rect(Rect2(0, size.y * 0.86, size.x, size.y * 0.14), Color("#161020"))

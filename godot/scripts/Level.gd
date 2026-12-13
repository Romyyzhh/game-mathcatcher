extends Node2D

## Pembangun level memanjang ke kanan. Satu skrip untuk 3 level;
## level_index menentukan tata letak, tema, dan mekanik khusus.

@export var level_index := 1

const PLAYER_SCENE := preload("res://scenes/entities/Player.tscn")
const ORB_SCENE := preload("res://scenes/entities/MathOrb.tscn")
const BAT_SCENE := preload("res://scenes/entities/FlyingBat.tscn")
const ITEM_SCENE := preload("res://scenes/entities/PickupItem.tscn")
const BOSS_SCENE := preload("res://scenes/entities/BossRajaKacau.tscn")
const SPIKE_SCENE := preload("res://scenes/obstacles/SpikeHazard.tscn")
const PIT_SCENE := preload("res://scenes/obstacles/PitKillzone.tscn")
const MOVING_SCENE := preload("res://scenes/obstacles/MovingPlatform.tscn")
const CRUMBLE_SCENE := preload("res://scenes/obstacles/CrumblingPlatform.tscn")
const PORTAL_SCENE := preload("res://scenes/obstacles/LevelPortal.tscn")
const HUD_SCENE := preload("res://scenes/ui/HUD.tscn")
const NARRATIVE_SCENE := preload("res://scenes/ui/NarrativeOverlay.tscn")

var cfg: Dictionary = {}
var theme := "forest"
var level_length := 5000.0
var segments: Array = []
var floats: Array = []
var bridges: Array = []
var spikes: Array = []
var bats: Array = []
var items: Array = []
var moving_defs: Array = []
var crumble_defs: Array = []
var zones: Array = []
var player: Player
var portal: Node = null
var boss: Node2D = null
var gate := false
var arena_started := false
var arena_respawn := 0.0
var arena_zone: Dictionary = {}
var backup_zone: Dictionary = {}
var backup_timer := 0.0
var overlay: CanvasLayer
var rng := RandomNumberGenerator.new()
var portal_locked_clock := 0.0
var epilogue_running := false
var gate_body: StaticBody2D


func _ready() -> void:
	rng.randomize()
	GameManager.current_level = level_index
	cfg = GameManager.LEVELS[level_index - 1]
	if GameManager.level_name != cfg.name:
		GameManager.setup_state(level_index)
	theme = cfg.theme
	level_length = float(cfg.length)
	AudioManager.set_music(theme)

	var bd := preload("res://scripts/Backdrop.gd").new()
	bd.theme = theme
	add_child(bd)

	_build_layout()
	_build_terrain()
	_build_physics_props()
	_spawn_player()
	_build_entities()
	_build_zones()
	_build_walls()
	_build_hud()
	_set_question_for_player()
	call_deferred("_play_intro")


# ------------------------------------------------------------------ TATA LETAK
func _seg(x: float, w: float, top: float) -> Dictionary:
	return {"x": x, "w": w, "top": top}


func _build_layout() -> void:
	match level_index:
		1:
			segments = [
				_seg(0, 780, 560), _seg(950, 500, 560), _seg(1620, 400, 560),
				_seg(2180, 500, 500), _seg(2880, 380, 560), _seg(3460, 440, 500),
				_seg(4060, 940, 560),
			]
			bridges = [
				{"x": 780, "w": 170, "y": 556},
				{"x": 2020, "w": 160, "y": 556},
			]
			floats = [
				{"x": 1180, "w": 170, "y": 440}, {"x": 1500, "w": 150, "y": 452},
				{"x": 2500, "w": 180, "y": 430}, {"x": 3280, "w": 170, "y": 420},
				{"x": 3720, "w": 160, "y": 436},
			]
			spikes = [
				{"x": 1200, "y": 560, "w": 96}, {"x": 2330, "y": 500, "w": 96},
				{"x": 3600, "y": 500, "w": 96}, {"x": 4180, "y": 560, "w": 96},
				{"x": 4440, "y": 560, "w": 96},
			]
			bats = [
				{"x0": 1060, "x1": 1420, "y": 370},
				{"x0": 2900, "x1": 3240, "y": 380},
				{"x0": 4080, "x1": 4400, "y": 340},
			]
			items = [
				{"x": 2550, "y": 470, "kind": "heart"},
				{"x": 3700, "y": 452, "kind": "hourglass"},
				{"x": 1350, "y": 470, "kind": "heart"},
			]
			moving_defs = []
			crumble_defs = []
		2:
			segments = [
				_seg(0, 820, 560), _seg(990, 500, 560), _seg(1660, 380, 520),
				_seg(2220, 420, 500), _seg(2820, 460, 560), _seg(3480, 400, 520),
				_seg(4080, 460, 560), _seg(4720, 880, 560),
			]
			bridges = [
				{"x": 4540, "w": 180, "y": 556},
			]
			floats = [
				{"x": 1150, "w": 170, "y": 424}, {"x": 2700, "w": 180, "y": 404},
				{"x": 3600, "w": 160, "y": 424}, {"x": 5000, "w": 170, "y": 430},
			]
			spikes = [
				{"x": 1100, "y": 560, "w": 120}, {"x": 2320, "y": 500, "w": 100},
				{"x": 2940, "y": 560, "w": 110}, {"x": 3720, "y": 520, "w": 100},
				{"x": 4160, "y": 560, "w": 110},
			]
			bats = [
				{"x0": 860, "x1": 980, "y": 330}, {"x0": 2060, "x1": 2200, "y": 350},
				{"x0": 3300, "x1": 3460, "y": 330}, {"x0": 3900, "x1": 4060, "y": 340},
				{"x0": 4760, "x1": 4980, "y": 330},
			]
			items = [
				{"x": 1750, "y": 470, "kind": "heart"},
				{"x": 3150, "y": 500, "kind": "heart"},
				{"x": 2500, "y": 470, "kind": "hourglass"},
				{"x": 4380, "y": 500, "kind": "hourglass"},
			]
			moving_defs = [
				{"ax": 1490, "ay": 500, "bx": 1660, "by": 500, "w": 150},
				{"ax": 2100, "ay": 480, "bx": 2100, "by": 330, "w": 130},
				{"ax": 3280, "ay": 496, "bx": 3480, "by": 496, "w": 150},
				{"ax": 4000, "ay": 520, "bx": 4000, "by": 360, "w": 130},
			]
			crumble_defs = [
				{"x": 2620, "y": 440, "w": 150}, {"x": 4420, "y": 440, "w": 150},
			]
		_:
			segments = [
				_seg(0, 900, 560), _seg(1070, 520, 560), _seg(1790, 470, 520),
				_seg(2440, 420, 500), _seg(3040, 420, 560), _seg(3630, 1570, 560),
			]
			bridges = []
			floats = [
				{"x": 1200, "w": 170, "y": 436}, {"x": 1900, "w": 150, "y": 424},
				{"x": 2500, "w": 160, "y": 420}, {"x": 3200, "w": 170, "y": 420},
				{"x": 4100, "w": 220, "y": 470}, {"x": 4380, "w": 200, "y": 430},
				{"x": 4650, "w": 180, "y": 480}, {"x": 4870, "w": 150, "y": 392},
			]
			spikes = [
				{"x": 1150, "y": 560, "w": 110}, {"x": 1950, "y": 520, "w": 120},
				{"x": 2550, "y": 500, "w": 100}, {"x": 3140, "y": 560, "w": 110},
				{"x": 3700, "y": 560, "w": 120},
			]
			bats = [
				{"x0": 950, "x1": 1060, "y": 330},
				{"x0": 2280, "x1": 2430, "y": 330},
				{"x0": 3470, "x1": 3620, "y": 340},
				{"x0": 4200, "x1": 4500, "y": 320},
			]
			items = [
				{"x": 1480, "y": 440, "kind": "shield"},
				{"x": 2150, "y": 470, "kind": "heart"},
				{"x": 2900, "y": 450, "kind": "hourglass"},
				{"x": 3300, "y": 440, "kind": "shield"},
			]
			moving_defs = [
				{"ax": 2260, "ay": 490, "bx": 2440, "by": 490, "w": 150},
				{"ax": 3460, "ay": 480, "bx": 3460, "by": 330, "w": 130},
			]
			crumble_defs = [
				{"x": 3130, "y": 470, "w": 150}, {"x": 3340, "y": 410, "w": 140},
				{"x": 4200, "y": 380, "w": 150}, {"x": 4500, "y": 350, "w": 140},
			]

	var kind := "forest"
	if theme == "cave":
		kind = "cave"
	elif theme == "castle":
		kind = "castle"
	for s in segments:
		s["kind"] = kind


func _build_terrain() -> void:
	for s in segments:
		_solid(Rect2(s.x, s.top, s.w, 760.0 - s.top))
	for b in bridges:
		_solid(Rect2(b.x, b.y, b.w, 14.0))
	for f in floats:
		_solid(Rect2(f.x, f.y, f.w, 26.0))
	# killzone tiap jurang
	for i in range(segments.size() - 1):
		var a = segments[i]
		var b = segments[i + 1]
		var gx: float = a.x + a.w
		var gw: float = b.x - gx
		if gw > 40.0:
			var pit = PIT_SCENE.instantiate()
			pit.setup(Vector2(gx - 10, 700), Vector2(gw + 20, 200))
			add_child(pit)
	queue_redraw()


func _solid(r: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = r.position
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = r.size
	cs.shape = sh
	cs.position = r.size * 0.5
	body.add_child(cs)
	add_child(body)


func _build_physics_props() -> void:
	for sp in spikes:
		var node = SPIKE_SCENE.instantiate()
		node.setup(Vector2(sp.x, sp.y - 36.0), Vector2(sp.w, 36))
		add_child(node)
	for b in bats:
		var bat = BAT_SCENE.instantiate()
		bat.setup(b.x0, b.x1, b.y, 70.0 + randf() * 30.0)
		add_child(bat)
	for m in moving_defs:
		var mp = MOVING_SCENE.instantiate()
		mp.setup(Vector2(m.ax, m.ay), Vector2(m.bx, m.by), Vector2(m.w, 26), 0.8, theme)
		add_child(mp)
	for c in crumble_defs:
		var cp = CRUMBLE_SCENE.instantiate()
		cp.setup(Vector2(c.x, c.y), Vector2(c.w, 26))
		add_child(cp)


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	var start_x := 120.0
	if level_index == 3:
		start_x = 160.0
	player.position = Vector2(start_x, 500)
	add_child(player)
	player.z_index = 5
	player.set_camera_limits(0, level_length, -200, 760)
	GameManager.hearts_changed.emit(GameManager.hearts, GameManager.max_hearts)
	GameManager.score_changed.emit(GameManager.score)
	GameManager.correct_changed.emit(GameManager.correct, GameManager.target)
	GameManager.timer_changed.emit(GameManager.time_left)


func _build_entities() -> void:
	for it in items:
		var item = ITEM_SCENE.instantiate()
		item.setup(it.kind, Vector2(it.x, it.y), self)
		add_child(item)

	match level_index:
		1:
			portal = PORTAL_SCENE.instantiate()
			portal.setup(Vector2(4800, 440), self)
			portal.label = "PORTAL LEVEL 2"
			add_child(portal)
		2:
			portal = PORTAL_SCENE.instantiate()
			portal.setup(Vector2(5400, 440), self)
			portal.label = "PORTAL LEVEL 3"
			add_child(portal)
		3:
			boss = BOSS_SCENE.instantiate()
			boss.position = Vector2(4950, 330)
			boss.setup(self, player)
			add_child(boss)


func _build_zones() -> void:
	var defs: Array = []
	match level_index:
		1:
			defs = [
				{"x": 560.0, "y": 470.0}, {"x": 1280.0, "y": 402.0},
				{"x": 1960.0, "y": 470.0}, {"x": 2650.0, "y": 410.0},
				{"x": 3400.0, "y": 402.0}, {"x": 4320.0, "y": 470.0},
			]
		2:
			defs = [
				{"x": 600.0, "y": 470.0}, {"x": 1250.0, "y": 402.0},
				{"x": 1950.0, "y": 412.0}, {"x": 2600.0, "y": 470.0},
				{"x": 3300.0, "y": 402.0}, {"x": 4300.0, "y": 470.0},
			]
		_:
			defs = [
				{"x": 620.0, "y": 470.0}, {"x": 1450.0, "y": 402.0},
				{"x": 2100.0, "y": 470.0}, {"x": 2800.0, "y": 412.0},
			]
	for d in defs:
		_spawn_zone(d.x, d.y, false)


func _spawn_zone(x: float, y: float, is_backup: bool) -> Dictionary:
	var q := GameManager.make_question(cfg.op)
	var z := {
		"x": x, "q": q, "answered": false, "orbs": [], "backup": is_backup, "arena": false,
	}
	var zid := zones.size()
	var correct := ORB_SCENE.instantiate()
	correct.setup(int(q.answer), true, zid, self, Vector2(x, y))
	add_child(correct)
	z.orbs.append(correct)
	var decoy_y := y - 105.0
	var d1 := ORB_SCENE.instantiate()
	d1.setup(int(q.decoys[0]), false, zid, self, Vector2(x + 195.0, decoy_y))
	add_child(d1)
	z.orbs.append(d1)
	var d2 := ORB_SCENE.instantiate()
	d2.setup(int(q.decoys[1]), false, zid, self, Vector2(maxf(100.0, x - 195.0), decoy_y))
	add_child(d2)
	z.orbs.append(d2)
	zones.append(z)
	return z


func _build_walls() -> void:
	_solid(Rect2(-40, -400, 40, 1200))
	_solid(Rect2(level_length, -400, 40, 1200))


func _build_hud() -> void:
	var hud = HUD_SCENE.instantiate()
	add_child(hud)


# ------------------------------------------------------------------ NARASI
func _play_intro() -> void:
	overlay = NARRATIVE_SCENE.instantiate()
	add_child(overlay)
	overlay.play(GameManager.INTROS[level_index], _on_intro_done)


func _on_intro_done() -> void:
	GameManager.begin_play()
	_set_question_for_player()


func _play_epilogue() -> void:
	if epilogue_running:
		return
	epilogue_running = true
	overlay = NARRATIVE_SCENE.instantiate()
	add_child(overlay)
	overlay.play(GameManager.EPILOGUE, _on_epilogue_done)


func _on_epilogue_done() -> void:
	GameManager.finish_level()


# ------------------------------------------------------------------ SOAL & BOLA
func _zone_of(orb: Node) -> Dictionary:
	for z in zones:
		if (z.orbs as Array).has(orb):
			return z
	return {}


func on_orb_caught(orb: Node) -> void:
	var z := _zone_of(orb)
	if z.is_empty():
		return
	if z.answered:
		return
	z.answered = true
	GameManager.register_correct()
	AudioManager.play_sfx("catch")
	spawn_popup("+10", orb.global_position + Vector2(0, -34), Art.GOLD)
	for o in z.orbs:
		if is_instance_valid(o) and o != orb:
			o._vanish(false)
	if z.backup:
		backup_zone = {}
	if z.arena:
		arena_respawn = 1.3
	if level_index == 3:
		_damage_boss()
	_update_question()
	if portal != null and GameManager.is_portal_ready():
		if not portal.active:
			portal.set_active(true)
			spawn_popup("PORTAL AKTIF!", player.global_position + Vector2(0, -90), Art.CYAN)


func on_decoy_caught(orb: Node) -> void:
	AudioManager.play_sfx("wrong")
	spawn_popup("-1 HATI", orb.global_position + Vector2(0, -34), Art.RED)


func _damage_boss() -> void:
	if boss == null or not is_instance_valid(boss) or boss.defeated:
		return
	player.fire_beam(boss.global_position)
	GameManager.damage_boss(1)
	boss.take_hit()


func _zone_nearest_unanswered() -> Dictionary:
	var best := {}
	var best_d := 1e9
	for z in zones:
		if z.answered or z.arena:
			continue
		var d: float = absf(player.global_position.x - float(z.x))
		if d < best_d:
			best_d = d
			best = z
	return best


func _set_question_for_player() -> void:
	if player == null:
		return
	if arena_started and not arena_zone.is_empty():
		GameManager.set_question(arena_zone.q.text)
		return
	var z := _zone_nearest_unanswered()
	if z.is_empty():
		if GameManager.is_portal_ready():
			GameManager.set_question("SEMUA BENAR - PORTAL TERBUKA!")
		else:
			GameManager.set_question("CARI BOLA ANGKA EMAS!")
	else:
		GameManager.set_question(z.q.text)


func _update_question() -> void:
	_set_question_for_player()


# ------------------------------------------------------------------ LOOP LEVEL
func _process(delta: float) -> void:
	portal_locked_clock = max(0.0, portal_locked_clock - delta)
	if player == null or not is_instance_valid(player):
		return

	if portal != null and is_instance_valid(portal):
		portal.set_active(GameManager.is_portal_ready())

	_set_question_for_player()

	if level_index == 3:
		_process_arena(delta)
	else:
		_process_backup(delta)
	queue_redraw()


func _process_backup(delta: float) -> void:
	if GameManager.is_portal_ready() or not GameManager.running:
		return
	if player.global_position.x < level_length - 780.0:
		return
	if not backup_zone.is_empty():
		return
	backup_timer -= delta
	if backup_timer > 0.0:
		return
	backup_timer = 3.0
	var bx: float = level_length - 520.0
	if level_index == 2:
		bx = level_length - 560.0
	backup_zone = _spawn_zone(bx, 470.0, true)
	spawn_popup("BOLA CADANGAN!", player.global_position + Vector2(0, -100), Art.GOLD)


func _process_arena(delta: float) -> void:
	if arena_started:
		if not arena_zone.is_empty():
			GameManager.set_question(arena_zone.q.text)
		arena_respawn -= delta
		if arena_respawn <= 0.0 and not arena_zone.is_empty() and arena_zone.answered and GameManager.boss_hp > 0:
			_spawn_arena_bundle()
	elif player.global_position.x > 3940.0 and GameManager.running:
		_start_arena()


func _start_arena() -> void:
	arena_started = true
	gate = true
	var g := StaticBody2D.new()
	g.position = Vector2(3890, 60)
	g.collision_layer = 1
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(30, 500)
	cs.shape = sh
	cs.position = Vector2(15, 250)
	g.add_child(cs)
	add_child(g)
	gate_body = g
	player.set_camera_limits(3860, level_length, -200, 760)
	if boss != null and is_instance_valid(boss):
		boss.activate()
	spawn_popup("GERBANG TERKUNCI!", player.global_position + Vector2(0, -110), Art.RED)
	AudioManager.play_sfx("boss_hurt")
	_spawn_arena_bundle()
	queue_redraw()


func _spawn_arena_bundle() -> void:
	var q := GameManager.make_question(cfg.op)
	var positions := [
		Vector2(4150, 468), Vector2(4500, 468), Vector2(4800, 470), Vector2(4380, 372),
	]
	var base: Vector2 = positions[rng.randi_range(0, positions.size() - 1)]
	var z := {
		"x": base.x, "q": q, "answered": false, "orbs": [], "backup": false, "arena": true,
	}
	var zid := zones.size()
	var correct := ORB_SCENE.instantiate()
	correct.setup(int(q.answer), true, zid, self, base)
	add_child(correct)
	z.orbs.append(correct)
	var i := 0
	for p in positions:
		if p == base:
			continue
		var d := ORB_SCENE.instantiate()
		d.setup(int(q.decoys[i % 2]), false, zid, self, p)
		add_child(d)
		z.orbs.append(d)
		i += 1
		if i >= 2:
			break
	arena_zone = z
	zones.append(z)
	arena_respawn = 0.0
	GameManager.set_question(q.text)


# ------------------------------------------------------------------ EVENT LEVEL
func on_portal_locked() -> void:
	if portal_locked_clock > 0.0:
		return
	portal_locked_clock = 2.0
	spawn_popup("KUMPULKAN %d JAWABAN BENAR!" % GameManager.target, player.global_position + Vector2(0, -100), Art.GOLD)


func on_portal_entered() -> void:
	if level_index >= 3:
		return
	GameManager.game_clean_stop()
	AudioManager.play_sfx("portal")
	GameManager.start_level(level_index + 1)


func on_boss_defeated() -> void:
	GameManager.game_clean_stop()
	_play_epilogue()


func spawn_popup(text: String, pos: Vector2, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.z_index = 60
	lbl.add_theme_font_size_override("font_size", 26)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.position = pos - Vector2(60, 20)
	lbl.size = Vector2(120, 40)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(lbl)
	var tw := lbl.create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 55.0, 1.1)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.7).set_delay(0.4)
	tw.chain().tween_callback(lbl.queue_free)


# ------------------------------------------------------------------ GAMBAR
func _draw() -> void:
	var kind := "forest"
	if theme == "cave":
		kind = "cave"
	elif theme == "castle":
		kind = "castle"

	for b in bridges:
		Art.draw_bridge(self, Rect2(b.x, b.y - 6, b.w, 22))

	for s in segments:
		Art.draw_ground(self, Rect2(s.x, s.top, s.w, 760.0 - s.top), kind, s.x * 0.017)

	for f in floats:
		Art.draw_grass_platform(self, Rect2(f.x, f.y, f.w, 26), f.x * 0.01)

	# papan petunjuk
	_draw_sign(Vector2(96, 500), "TANGKAP ANGKA\nYANG BENAR!")
	if level_index == 1:
		_draw_sign(Vector2(4620, 500), "PORTAL\nLEVEL 2", true)
	elif level_index == 2:
		_draw_sign(Vector2(5220, 500), "PORTAL\nLEVEL 3", true)
	else:
		_draw_sign(Vector2(3760, 500), "AULA TAKHTA\nRAJA KACAU", true)

	# gerbang arena
	if gate:
		draw_rect(Rect2(3884, 40, 44, 520), Color("#1b1524"))
		for i in 7:
			draw_rect(Rect2(3890 + i * 6, 40, 3, 520), Color("#4c4560"))
		draw_rect(Rect2(3878, 40, 56, 26), Art.INK)
		draw_rect(Rect2(3878, 534, 56, 26), Art.INK)

	# ukiran di lantai arena
	if level_index == 3:
		for i in 6:
			var cx := 4020.0 + i * 190.0
			draw_arc(Vector2(cx, 548), 60, PI, TAU, 20, Color(0.55, 0.45, 0.65, 0.35), 2.0, true)
		# tangga menuju takhta
		draw_rect(Rect2(5040, 470, 140, 90), Color("#3a3145"))
		draw_rect(Rect2(5060, 420, 110, 50), Color("#443a52"))
		draw_rect(Rect2(4830, 120, 20, 320), Color("#241c30"))


func _draw_sign(pos: Vector2, txt: String, flip := false) -> void:
	var w := 128.0
	var p := pos + Vector2(-w * 0.5, 0)
	if flip:
		p -= Vector2(60, 0)
	draw_rect(Rect2(p, Vector2(w, 58)), Color("#c9a26b"))
	draw_rect(Rect2(p, Vector2(w, 58)), Art.INK, false, 2.5)
	draw_rect(Rect2(p + Vector2(4, 4), Vector2(w - 8, 50)), Color(0, 0, 0, 0.08))
	draw_line(p + Vector2(18, 58), p + Vector2(18, 96), Art.WOOD_DARK, 5.0)
	var lines := txt.split("\n")
	for i in lines.size():
		Art.text_left(self, p + Vector2(12, 24 + i * 18), lines[i], 13, Art.INK)

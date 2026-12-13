extends CanvasLayer

## HUD gameplay: hati, bintang, soal, timer, pause, home, boss HP.

const PAUSE_SCENE := preload("res://scenes/ui/PauseMenu.tscn")

var hearts_ctl: Control
var star_ctl: Control
var benar_label: Label
var skor_label: Label
var level_label: Label
var question_label: Label
var timer_label: Label
var boss_panel: Panel
var boss_fill: ColorRect
var boss_label: Label
var boss_wrap: Control
var pause_menu: Node = null
var touch_root: Control


func _ready() -> void:
	layer = 10
	_build()
	GameManager.hearts_changed.connect(_on_hearts)
	GameManager.score_changed.connect(_on_score)
	GameManager.correct_changed.connect(_on_correct)
	GameManager.question_changed.connect(_on_question)
	GameManager.timer_changed.connect(_on_timer)
	GameManager.boss_hp_changed.connect(_on_boss)
	_on_hearts(GameManager.hearts, GameManager.max_hearts)
	_on_score(GameManager.score)
	_on_correct(GameManager.correct, GameManager.target)
	_on_question(GameManager.current_question)
	_on_timer(GameManager.time_left)


func _panel_style(bg: Color, border: Color, radius := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 6
	return sb


func _build() -> void:
	var ui := Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)

	# --- kiri atas
	hearts_ctl = Control.new()
	hearts_ctl.position = Vector2(24, 16)
	hearts_ctl.size = Vector2(150, 40)
	hearts_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hearts_ctl)
	hearts_ctl.draw.connect(_draw_hearts)

	star_ctl = Control.new()
	star_ctl.position = Vector2(26, 62)
	star_ctl.size = Vector2(28, 28)
	star_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(star_ctl)
	star_ctl.draw.connect(_draw_star)

	benar_label = _make_label(Vector2(52, 58), 19, Art.PAPER)
	ui.add_child(benar_label)
	skor_label = _make_label(Vector2(26, 84), 19, Color(1, 1, 1, 0.9))
	ui.add_child(skor_label)

	# --- tengah atas
	var mid := Panel.new()
	mid.position = Vector2(400, 10)
	mid.size = Vector2(480, 100)
	mid.add_theme_stylebox_override("panel", _panel_style(Color(0.075, 0.085, 0.095, 0.94), Color(0.72, 0.6, 0.38, 0.95), 8))
	ui.add_child(mid)
	level_label = _make_label(Vector2(0, 10), 15, Color(0.95, 0.85, 0.65))
	level_label.size = Vector2(480, 22)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mid.add_child(level_label)
	question_label = _make_label(Vector2(0, 32), 38, Art.PAPER)
	question_label.size = Vector2(480, 58)
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	question_label.add_theme_constant_override("shadow_offset_x", 2)
	question_label.add_theme_constant_override("shadow_offset_y", 2)
	mid.add_child(question_label)
	level_label.text = GameManager.level_name

	# --- kanan atas
	var badge := Panel.new()
	badge.position = Vector2(1000, 14)
	badge.size = Vector2(108, 44)
	badge.add_theme_stylebox_override("panel", _panel_style(Color(0.075, 0.085, 0.095, 0.94), Color(0.55, 0.65, 0.7, 0.8), 22))
	ui.add_child(badge)
	var clock_ctl := Control.new()
	clock_ctl.position = Vector2(10, 11)
	clock_ctl.size = Vector2(24, 24)
	clock_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(clock_ctl)
	clock_ctl.draw.connect(_draw_clock.bind(clock_ctl))
	timer_label = _make_label(Vector2(38, 8), 22, Art.PAPER)
	timer_label.size = Vector2(64, 30)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_child(timer_label)

	var pause_btn := _small_button(Vector2(1116, 16), "II")
	pause_btn.pressed.connect(_open_pause)
	ui.add_child(pause_btn)
	var home_btn := _small_button(Vector2(1168, 16), "⌂")
	home_btn.pressed.connect(_go_home)
	ui.add_child(home_btn)

	# --- boss bar (khusus Level 3)
	boss_wrap = Control.new()
	boss_wrap.position = Vector2(950, 66)
	boss_wrap.size = Vector2(300, 40)
	boss_wrap.visible = GameManager.current_level == 3
	ui.add_child(boss_wrap)
	var bp := Panel.new()
	bp.position = Vector2.ZERO
	bp.size = Vector2(280, 28)
	bp.add_theme_stylebox_override("panel", _panel_style(Color(0.09, 0.05, 0.06, 0.95), Color(0.75, 0.35, 0.35, 0.9), 5))
	boss_wrap.add_child(bp)
	boss_fill = ColorRect.new()
	boss_fill.position = Vector2(3, 3)
	boss_fill.size = Vector2(274, 22)
	boss_fill.color = Color(0.78, 0.18, 0.2, 0.85)
	bp.add_child(boss_fill)
	boss_label = _make_label(Vector2(0, 2), 14, Color(1, 0.93, 0.9))
	boss_label.size = Vector2(280, 24)
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bp.add_child(boss_label)

	if GameManager.touch_controls:
		_build_touch(ui)


func _make_label(pos: Vector2, size: int, col: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _small_button(pos: Vector2, txt: String) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = Vector2(42, 42)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", Art.PAPER)
	b.add_theme_stylebox_override("normal", _panel_style(Color(0.075, 0.085, 0.095, 0.94), Color(0.55, 0.65, 0.7, 0.8), 8))
	b.add_theme_stylebox_override("hover", _panel_style(Color(0.15, 0.18, 0.2, 0.98), Color(0.8, 0.9, 0.95, 0.9), 8))
	b.add_theme_stylebox_override("pressed", _panel_style(Color(0.2, 0.25, 0.28, 1), Color(0.8, 0.9, 0.95, 0.9), 8))
	b.add_theme_stylebox_override("focus", _panel_style(Color(0.075, 0.085, 0.095, 0.94), Color(0.55, 0.65, 0.7, 0.8), 8))
	return b


func _build_touch(ui: Control) -> void:
	touch_root = Control.new()
	touch_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	touch_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(touch_root)
	var left := _touch_button(Vector2(40, 604), "◀", 74)
	left.button_down.connect(func(): Input.action_press("move_left"))
	left.button_up.connect(func(): Input.action_release("move_left"))
	touch_root.add_child(left)
	var right := _touch_button(Vector2(140, 604), "▶", 74)
	right.button_down.connect(func(): Input.action_press("move_right"))
	right.button_up.connect(func(): Input.action_release("move_right"))
	touch_root.add_child(right)
	var jump := _touch_button(Vector2(1080, 586), "LOMPAT", 92)
	jump.add_theme_font_size_override("font_size", 16)
	jump.button_down.connect(func(): Input.action_press("jump"))
	jump.button_up.connect(func(): Input.action_release("jump"))
	touch_root.add_child(jump)


func _touch_button(pos: Vector2, txt: String, size: float) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	b.modulate.a = 0.6
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	b.add_theme_stylebox_override("normal", _panel_style(Color(0.05, 0.07, 0.08, 0.6), Color(0.8, 0.9, 0.9, 0.5), 37))
	b.add_theme_stylebox_override("hover", _panel_style(Color(0.1, 0.14, 0.16, 0.7), Color(0.8, 0.9, 0.9, 0.7), 37))
	b.add_theme_stylebox_override("pressed", _panel_style(Color(0.2, 0.3, 0.32, 0.8), Color(0.8, 0.9, 0.9, 0.8), 37))
	b.add_theme_stylebox_override("focus", _panel_style(Color(0.05, 0.07, 0.08, 0.6), Color(0.8, 0.9, 0.9, 0.5), 37))
	return b


# ------------------------------------------------------------------ GAMBAR
func _draw_hearts() -> void:
	for i in GameManager.max_hearts:
		var c := Vector2(20 + i * 38, 20)
		Art.draw_heart(hearts_ctl, c, 13.0, i < GameManager.hearts)


func _draw_star() -> void:
	Art.draw_star(star_ctl, Vector2(14, 14), 11.0, Art.GOLD)


func _draw_clock(ctl: Control) -> void:
	ctl.draw_circle(Vector2(12, 12), 10, Color(0.85, 0.9, 0.95))
	ctl.draw_circle(Vector2(12, 12), 8, Color(0.1, 0.13, 0.15))
	ctl.draw_line(Vector2(12, 12), Vector2(12, 7), Color(0.85, 0.95, 1), 1.6)
	ctl.draw_line(Vector2(12, 12), Vector2(16, 13), Color(0.85, 0.95, 1), 1.6)


# ------------------------------------------------------------------ UPDATE
func _on_hearts(_h: int, _m: int) -> void:
	hearts_ctl.queue_redraw()


func _on_score(s: int) -> void:
	skor_label.text = "SKOR: %d" % s


func _on_correct(c: int, t: int) -> void:
	benar_label.text = "BENAR: %02d / %02d" % [c, t]
	if c >= t:
		benar_label.add_theme_color_override("font_color", Art.GOLD_LIGHT)


func _on_question(q: String) -> void:
	if q != "":
		question_label.text = q


func _on_timer(t: float) -> void:
	timer_label.text = "%ds" % int(ceil(t))
	if t <= 10.0:
		timer_label.add_theme_color_override("font_color", Color(1, 0.45, 0.4))
	else:
		timer_label.add_theme_color_override("font_color", Art.PAPER)


func _on_boss(hp: int, mx: int) -> void:
	boss_label.text = "RAJA KACAU HP: %d / %d" % [hp, mx]
	var ratio := float(hp) / float(mx)
	var tw := create_tween()
	tw.tween_property(boss_fill, "size:x", 274.0 * maxf(ratio, 0.0), 0.25)


# ------------------------------------------------------------------ TOMBOL
func _open_pause() -> void:
	if get_tree().paused:
		return
	AudioManager.play_sfx("click")
	pause_menu = PAUSE_SCENE.instantiate()
	add_child(pause_menu)
	get_tree().paused = true


func _go_home() -> void:
	AudioManager.play_sfx("click")
	GameManager.go_main_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and GameManager.running:
		get_viewport().set_input_as_handled()
		_open_pause()

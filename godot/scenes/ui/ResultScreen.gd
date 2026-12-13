extends Control

## Layar hasil akhir Level 3 dengan rating bintang.

var t := 0.0
var stars_ctl: Control
var rating := ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	t = 0.0
	match GameManager.stars:
		3:
			rating = "TINGKAT KEBERHASILAN: SEMPURNA!"
		2:
			rating = "TINGKAT KEBERHASILAN: HEBAT!"
		_:
			rating = "TINGKAT KEBERHASILAN: BERTAHAN!"
	_build()


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if stars_ctl != null:
		stars_ctl.queue_redraw()


func _draw() -> void:
	for i in 20:
		var k := float(i) / 19.0
		draw_rect(Rect2(0, 720 * k, 1280, 40), Color("#080d10").lerp(Color("#16262a"), k))
	Art.draw_crystal(self, Vector2(1090, 300), 90, Art.CYAN, t)
	for i in 6:
		var a := t * 0.4 + TAU * i / 6.0
		Art.text(self, Vector2(1090, 300) + Vector2(cos(a) * 160, sin(a) * 120), "◆", 22, Color(0.7, 0.95, 1, 0.4))
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.04, 0.05, 0.35))


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(190, 66)
	panel.size = Vector2(760, 590)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.065, 0.08, 0.085, 0.97)
	sb.border_color = Color(0.72, 0.58, 0.34, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 24
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var ttl := _label("KEBERHASILAN LEVEL 3", Vector2(0, 26), 30, Art.GOLD_LIGHT)
	ttl.size = Vector2(760, 42)
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(ttl)
	var sub := _label("HASIL AKHIR", Vector2(0, 68), 16, Color(1, 1, 1, 0.6))
	sub.size = Vector2(760, 24)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(sub)

	stars_ctl = Control.new()
	stars_ctl.position = Vector2(0, 100)
	stars_ctl.size = Vector2(760, 90)
	stars_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(stars_ctl)
	stars_ctl.draw.connect(_draw_stars)

	var rate := _label(rating, Vector2(0, 190), 22, Art.GOLD)
	rate.size = Vector2(760, 34)
	rate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(rate)

	var lines := [
		"JAWABAN BENAR:  %d / %d" % [GameManager.correct, GameManager.target],
		"SKOR:  %d" % GameManager.final_score,
		"BONUS SISA WAKTU:  +%d" % GameManager.time_bonus,
		"SISA NYAWA (HATI):  %d / %d" % [GameManager.hearts, GameManager.max_hearts],
		"SISA WAKTU:  %d detik" % int(GameManager.time_left),
	]
	for i in lines.size():
		var l := _label(lines[i], Vector2(120, 248 + i * 44), 20, Art.PAPER if i != 1 else Art.GOLD_LIGHT)
		l.size = Vector2(520, 30)
		panel.add_child(l)
	# hati
	var hearts_ctl := Control.new()
	hearts_ctl.position = Vector2(574, 424)
	hearts_ctl.size = Vector2(130, 40)
	hearts_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hearts_ctl)
	hearts_ctl.draw.connect(_draw_hearts.bind(hearts_ctl))

	var again := _button("MAIN LAGI", Vector2(150, 502), _restart)
	panel.add_child(again)
	var menu := _button("MENU", Vector2(430, 502), _menu)
	panel.add_child(menu)
	again.grab_focus()

	var hint := _label("Enter = Main Lagi     Esc = Menu", Vector2(0, 562), 13, Color(1, 1, 1, 0.4))
	hint.size = Vector2(760, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(hint)


func _label(txt: String, pos: Vector2, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _button(txt: String, pos: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = Vector2(180, 50)
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", Art.PAPER)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.14, 0.15, 1)
	sb.border_color = Color(0.5, 0.65, 0.65, 0.6)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.2, 0.28, 0.3, 1)
	sbh.border_color = Art.CYAN
	b.add_theme_stylebox_override("hover", sbh)
	b.add_theme_stylebox_override("focus", sbh)
	b.pressed.connect(cb)
	return b


func _draw_stars() -> void:
	for i in 3:
		var c := Vector2(300 + i * 80, 42)
		var filled := i < GameManager.stars
		var pulse := 1.0
		if filled:
			pulse = 1.0 + sin(t * 3.0 + i * 0.7) * 0.04
		Art.draw_star(stars_ctl, c, 27 * pulse, Art.GOLD if filled else Color(0.3, 0.33, 0.35))
		if not filled:
			stars_ctl.draw_arc(c, 27, 0, TAU, 30, Color(1, 1, 1, 0.15), 2.0, true)


func _draw_hearts(ctl: Control) -> void:
	for i in GameManager.max_hearts:
		Art.draw_heart(ctl, Vector2(16 + i * 38, 20), 12, i < GameManager.hearts)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_menu()
	elif event.is_action_pressed("ui_accept") and not get_viewport().gui_get_focus_owner() is BaseButton:
		_restart()


func _restart() -> void:
	AudioManager.play_sfx("click")
	GameManager.start_level(1)


func _menu() -> void:
	GameManager.go_main_menu()

extends Control

## Layar Game Over.

var t := 0.0
var reason := "NYAWA HABIS"


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	reason = GameManager.game_over_reason if GameManager.game_over_reason != "" else "NYAWA HABIS"
	_build()


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	for i in 20:
		var k := float(i) / 19.0
		draw_rect(Rect2(0, 720 * k, 1280, 40), Color("#0a0809").lerp(Color("#22141a"), k))
	# pecahan kristal redup
	for i in 7:
		var c := Vector2(180 + Art.hashf(i * 3.3) * 920, 140 + Art.hashf(i * 7.1) * 420)
		draw_set_transform(c, Art.hashf(i) * TAU, Vector2.ONE)
		Art.draw_crystal(self, Vector2.ZERO, 16 + Art.hashf(i * 2.0) * 18, Color(0.35, 0.5, 0.55), t + i)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.06, 0.01, 0.02, 0.35))


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(290, 120)
	panel.size = Vector2(700, 500)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.055, 0.06, 0.97)
	sb.border_color = Color(0.72, 0.3, 0.3, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 24
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var ttl := _label("GAME OVER", Vector2(0, 34), 58, Color("#e0605c"))
	ttl.size = Vector2(700, 74)
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	ttl.add_theme_constant_override("shadow_offset_x", 3)
	ttl.add_theme_constant_override("shadow_offset_y", 3)
	panel.add_child(ttl)

	var rsn := _label("ALASAN: %s" % reason, Vector2(0, 122), 22, Art.GOLD)
	rsn.size = Vector2(700, 30)
	rsn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(rsn)

	var score := _label("SKOR TERAKHIR:  %d" % GameManager.score, Vector2(0, 204), 26, Art.PAPER)
	score.size = Vector2(700, 34)
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(score)

	var corr := _label("JAWABAN BENAR:  %d / %d" % [GameManager.correct, GameManager.target], Vector2(0, 250), 22, Color(1, 1, 1, 0.85))
	corr.size = Vector2(700, 30)
	corr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(corr)

	var lvl := _label(GameManager.level_name, Vector2(0, 294), 15, Color(1, 1, 1, 0.5))
	lvl.size = Vector2(700, 22)
	lvl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(lvl)

	var again := _button("ULANGI", Vector2(170, 372), _retry)
	panel.add_child(again)
	var menu := _button("MENU", Vector2(390, 372), _menu)
	panel.add_child(menu)
	again.grab_focus()

	var hint := _label("Enter = Ulangi     Esc = Menu", Vector2(0, 446), 13, Color(1, 1, 1, 0.4))
	hint.size = Vector2(700, 20)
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
	sb.bg_color = Color(0.12, 0.1, 0.1, 1)
	sb.border_color = Color(0.6, 0.4, 0.4, 0.6)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.26, 0.14, 0.15, 1)
	sbh.border_color = Color(0.95, 0.55, 0.5)
	b.add_theme_stylebox_override("hover", sbh)
	b.add_theme_stylebox_override("focus", sbh)
	b.pressed.connect(cb)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_menu()


func _retry() -> void:
	AudioManager.play_sfx("click")
	GameManager.retry_level()


func _menu() -> void:
	GameManager.go_main_menu()

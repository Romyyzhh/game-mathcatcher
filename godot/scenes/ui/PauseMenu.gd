extends CanvasLayer

## Menu jeda: volume, lanjutkan, menu utama.

var first_button: Button


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.035, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := Panel.new()
	panel.position = Vector2(440, 150)
	panel.size = Vector2(400, 430)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.085, 0.09, 0.97)
	sb.border_color = Color(0.72, 0.58, 0.34, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 16
	panel.add_theme_stylebox_override("panel", sb)
	root.add_child(panel)

	var title := Label.new()
	title.text = "J E D A"
	title.position = Vector2(0, 24)
	title.size = Vector2(400, 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Art.GOLD_LIGHT)
	panel.add_child(title)

	var bgm_lbl := _label("VOLUME MUSIK", Vector2(40, 84), 14, Color(1, 1, 1, 0.8))
	panel.add_child(bgm_lbl)
	var bgm := HSlider.new()
	bgm.position = Vector2(40, 106)
	bgm.size = Vector2(320, 24)
	bgm.min_value = 0.0
	bgm.max_value = 1.0
	bgm.step = 0.05
	bgm.value = GameManager.bgm_volume
	bgm.value_changed.connect(func(v: float):
		GameManager.bgm_volume = v
		GameManager.save_settings())
	panel.add_child(bgm)

	var sfx_lbl := _label("VOLUME EFEK", Vector2(40, 146), 14, Color(1, 1, 1, 0.8))
	panel.add_child(sfx_lbl)
	var sfx := HSlider.new()
	sfx.position = Vector2(40, 168)
	sfx.size = Vector2(320, 24)
	sfx.min_value = 0.0
	sfx.max_value = 1.0
	sfx.step = 0.05
	sfx.value = GameManager.sfx_volume
	sfx.value_changed.connect(func(v: float):
		GameManager.sfx_volume = v
		GameManager.save_settings()
		AudioManager.play_sfx("click"))
	panel.add_child(sfx)

	first_button = _button("LANJUTKAN", Vector2(60, 230), _resume)
	panel.add_child(first_button)
	var menu_btn := _button("MENU UTAMA", Vector2(60, 298), _to_menu)
	panel.add_child(menu_btn)
	var hint := _label("ESC untuk lanjut", Vector2(0, 384), 13, Color(1, 1, 1, 0.45))
	hint.size = Vector2(400, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(hint)

	first_button.grab_focus()


func _label(txt: String, pos: Vector2, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _button(txt: String, pos: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = Vector2(280, 52)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", Art.PAPER)
	b.add_theme_color_override("font_focus_color", Color(1, 0.97, 0.85))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.13, 0.14, 0.95)
	sb.border_color = Color(0.5, 0.65, 0.65, 0.5)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.2, 0.28, 0.3, 1)
	sbh.border_color = Art.CYAN
	b.add_theme_stylebox_override("hover", sbh)
	b.add_theme_stylebox_override("focus", sbh)
	b.add_theme_stylebox_override("pressed", sbh)
	b.pressed.connect(cb)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_resume()


func _resume() -> void:
	AudioManager.play_sfx("click")
	get_tree().paused = false
	queue_free()


func _to_menu() -> void:
	get_tree().paused = false
	GameManager.go_main_menu()

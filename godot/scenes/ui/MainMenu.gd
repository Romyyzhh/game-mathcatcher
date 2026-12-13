extends Control

## Menu utama MATH CATCHER.

const NARRATIVE_SCENE := preload("res://scenes/ui/NarrativeOverlay.tscn")

var bg: Control
var bg_texture: Texture2D
var modal_layer: Control
var t := 0.0
var menu_buttons: Array[Button] = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.set_music("menu")
	bg_texture = Art.tex("res://assets/backgrounds/main_menu_bg.png")
	_build()
	get_tree().paused = false


func _process(delta: float) -> void:
	t += delta
	if bg != null:
		bg.queue_redraw()


func _build() -> void:
	bg = Control.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.draw.connect(_draw_bg)

	# judul
	var math := _label("MATH", Vector2(82, 52), 60, Color("#f2f6f7"))
	math.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	math.add_theme_constant_override("shadow_offset_x", 3)
	math.add_theme_constant_override("shadow_offset_y", 3)
	add_child(math)
	var f: Font = ThemeDB.fallback_font
	var w := f.get_string_size("MATH", HORIZONTAL_ALIGNMENT_LEFT, -1, 60).x
	var gem := Control.new()
	gem.position = Vector2(82 + w + 16, 66)
	gem.size = Vector2(40, 48)
	gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gem)
	gem.draw.connect(_draw_gem.bind(gem))
	var catcher := _label("CATCHER", Vector2(82 + w + 66, 52), 60, Color("#f2f6f7"))
	catcher.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	catcher.add_theme_constant_override("shadow_offset_x", 3)
	catcher.add_theme_constant_override("shadow_offset_y", 3)
	add_child(catcher)

	var sub := _label("PETUALANGAN MENANGKAP ANGKA", Vector2(86, 128), 21, Color("#9fd8df"))
	add_child(sub)

	# tombol menu
	var labels := ["MAIN", "CARA BERMAIN", "PENGATURAN", "KELUAR"]
	for i in labels.size():
		var b := _menu_button(labels[i], Vector2(100, 344 + i * 58))
		add_child(b)
		menu_buttons.append(b)
		var idx := i
		b.pressed.connect(func(): _on_menu_pressed(idx))

	var foot := _label("◈  Game Edukasi Platformer", Vector2(100, 632), 15, Color(1, 1, 1, 0.45))
	add_child(foot)
	var credit := _label("Godot 4 · Nara & Kristal Angka", Vector2(100, 658), 13, Color(1, 1, 1, 0.28))
	add_child(credit)

	menu_buttons[0].grab_focus()


func _label(txt: String, pos: Vector2, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _menu_button(txt: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = Vector2(300, 46)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 23)
	b.add_theme_color_override("font_color", Color(0.92, 0.95, 0.95))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_focus_color", Color(1, 1, 1))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.border_color = Color(0, 0, 0, 0)
	normal.border_width_left = 3
	normal.content_margin_left = 18
	b.add_theme_stylebox_override("normal", normal)
	var hi := normal.duplicate() as StyleBoxFlat
	hi.bg_color = Color(0.85, 0.95, 0.97, 0.14)
	hi.border_color = Color(0.85, 0.95, 0.97, 0.9)
	b.add_theme_stylebox_override("hover", hi)
	b.add_theme_stylebox_override("focus", hi)
	var pressed := hi.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.85, 0.95, 0.97, 0.26)
	b.add_theme_stylebox_override("pressed", pressed)
	return b


func _draw_bg() -> void:
	var size := Vector2(1280, 720)
	if bg_texture != null:
		bg.draw_texture_rect(bg_texture, Rect2(Vector2.ZERO, size), false)
		bg.draw_rect(Rect2(0, 0, size.x, size.y), Color(0.02, 0.04, 0.05, 0.25))
	else:
		Art.draw_menu(bg, size, t)
	# bayangan kiri agar teks terbaca
	for i in 8:
		bg.draw_rect(Rect2(0, 0, 420 - i * 40, 720), Color(0.02, 0.035, 0.04, 0.05))
	# partikel debu
	for i in 20:
		var px := fmod(Art.hashf(i * 3.1) * size.x + t * (6 + i * 0.7), size.x)
		var py := fmod(Art.hashf(i * 8.7) * size.y + t * (4 + i * 0.4), size.y)
		bg.draw_circle(Vector2(px, py), 1.4, Color(0.8, 0.95, 1, 0.35))


func _draw_gem(ctl: Control) -> void:
	Art.draw_crystal(ctl, Vector2(20, 24), 16, Art.CYAN, t)


# ------------------------------------------------------------------ AKSI MENU
func _on_menu_pressed(idx: int) -> void:
	AudioManager.play_sfx("click")
	match idx:
		0:
			_start_game()
		1:
			_show_howto()
		2:
			_show_settings()
		3:
			get_tree().quit()


func _start_game() -> void:
	var overlay = NARRATIVE_SCENE.instantiate()
	add_child(overlay)
	overlay.play(GameManager.PROLOGUE, func():
		GameManager.start_level(1))


# ------------------------------------------------------------------ MODAL
func _modal(title: String, height := 470) -> Dictionary:
	if modal_layer != null and is_instance_valid(modal_layer):
		modal_layer.queue_free()
	modal_layer = Control.new()
	modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(modal_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.035, 0.8)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_layer.add_child(dim)

	var panel := Panel.new()
	panel.position = Vector2(640 - 370, 360 - height * 0.5)
	panel.size = Vector2(740, height)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.065, 0.08, 0.085, 0.98)
	sb.border_color = Color(0.72, 0.58, 0.34, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 20
	panel.add_theme_stylebox_override("panel", sb)
	modal_layer.add_child(panel)

	var ttl := _label(title, Vector2(0, 22), 28, Art.GOLD_LIGHT)
	ttl.size = Vector2(740, 40)
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(ttl)
	return {"panel": panel, "modal": modal_layer}


func _show_howto() -> void:
	var m := _modal("CARA BERMAIN", 500)
	var panel: Panel = m.panel
	var body := _label("", Vector2(46, 82), 18, Color(0.92, 0.95, 0.95))
	body.size = Vector2(648, 320)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_constant_override("line_spacing", 7)
	body.text = (
		"GERAK      :  A / D  atau  Panah Kiri & Kanan\n" +
		"LOMPAT    :  W / Panah Atas / SPASI\n" +
		"JEDA         :  ESC\n\n" +
		"Tangkap BOLA ANGKA EMAS yang cocok dengan soal di atas.\n" +
		"Bola oranye/ungu adalah PENGECOH: kena = -1 hati.\n" +
		"Jatuh ke jurang = -1 hati, lalu Nara kembali ke pijakan aman.\n" +
		"Portal Rune terbuka setelah semua jawaban benar terkumpul.\n\n" +
		"ITEM  ♥ Hati (+1 nyawa)   ⌛ Jam Pasir (+10 detik)   ✦ Perisai (kebal 5 detik)"
	)
	panel.add_child(body)
	_add_close(panel, Vector2(270, 416))


func _show_settings() -> void:
	var m := _modal("PENGATURAN", 400)
	var panel: Panel = m.panel

	var bl := _label("VOLUME MUSIK", Vector2(70, 92), 16, Color(1, 1, 1, 0.85))
	panel.add_child(bl)
	var bgm := _slider(Vector2(70, 118), GameManager.bgm_volume)
	bgm.value_changed.connect(func(v: float):
		GameManager.bgm_volume = v
		GameManager.save_settings())
	panel.add_child(bgm)

	var sl := _label("VOLUME EFEK", Vector2(70, 160), 16, Color(1, 1, 1, 0.85))
	panel.add_child(sl)
	var sfx := _slider(Vector2(70, 186), GameManager.sfx_volume)
	sfx.value_changed.connect(func(v: float):
		GameManager.sfx_volume = v
		GameManager.save_settings()
		AudioManager.play_sfx("click"))
	panel.add_child(sfx)

	var touch := CheckButton.new()
	touch.text = "  Kontrol Sentuh Layar"
	touch.position = Vector2(66, 234)
	touch.add_theme_font_size_override("font_size", 17)
	touch.button_pressed = GameManager.touch_controls
	touch.toggled.connect(func(on: bool):
		GameManager.touch_controls = on
		GameManager.save_settings())
	panel.add_child(touch)

	_add_close(panel, Vector2(270, 316))


func _slider(pos: Vector2, value: float) -> HSlider:
	var s := HSlider.new()
	s.position = pos
	s.size = Vector2(600, 26)
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	return s


func _add_close(panel: Panel, pos: Vector2) -> void:
	var b := Button.new()
	b.text = "TUTUP"
	b.position = pos
	b.size = Vector2(200, 46)
	b.add_theme_font_size_override("font_size", 19)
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
	b.pressed.connect(func():
		AudioManager.play_sfx("click")
		if modal_layer != null and is_instance_valid(modal_layer):
			modal_layer.queue_free()
		modal_layer = null
		menu_buttons[0].grab_focus())
	panel.add_child(b)
	b.grab_focus()

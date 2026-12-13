extends CanvasLayer

## Kotak narasi sinematik storybook dengan efek mesin tik.

var lines: Array = []
var index := 0
var typing := false
var char_time := 0.0
var total_chars := 0
var on_done: Callable
var active := false
var t := 0.0

var root: Control
var box: PanelContainer
var box_rect: Control
var portrait: Control
var name_label: Label
var text_label: Label
var hint: Label
var skip_btn: Button
var portrait_kind := "nara"
var speaker := ""


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()


func _build() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.035, 0.04, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	# bilah sinematik
	var top := ColorRect.new()
	top.color = Color(0.01, 0.02, 0.025, 0.9)
	top.position = Vector2(0, 0)
	top.size = Vector2(1280, 26)
	root.add_child(top)
	var bottom := ColorRect.new()
	bottom.color = Color(0.01, 0.02, 0.025, 0.9)
	bottom.position = Vector2(0, 694)
	bottom.size = Vector2(1280, 26)
	root.add_child(bottom)

	box_rect = Control.new()
	box_rect.position = Vector2(40, 470)
	box_rect.size = Vector2(1200, 200)
	box_rect.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(box_rect)
	box_rect.draw.connect(_draw_box)

	portrait = Control.new()
	portrait.position = Vector2(54, 484)
	portrait.size = Vector2(150, 172)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(portrait)
	portrait.draw.connect(_draw_portrait)

	name_label = Label.new()
	name_label.position = Vector2(226, 486)
	name_label.size = Vector2(700, 30)
	name_label.add_theme_font_size_override("font_size", 19)
	name_label.add_theme_color_override("font_color", Art.GOLD_LIGHT)
	root.add_child(name_label)

	text_label = Label.new()
	text_label.position = Vector2(226, 522)
	text_label.size = Vector2(930, 96)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_font_size_override("font_size", 21)
	text_label.add_theme_color_override("font_color", Art.PAPER)
	text_label.add_theme_constant_override("line_spacing", 6)
	root.add_child(text_label)

	hint = Label.new()
	hint.position = Vector2(980, 626)
	hint.size = Vector2(230, 30)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	hint.text = "LANJUT [SPASI] ▸"
	root.add_child(hint)

	skip_btn = Button.new()
	skip_btn.text = "LEWATI  >>"
	skip_btn.position = Vector2(1060, 476)
	skip_btn.size = Vector2(150, 34)
	skip_btn.add_theme_font_size_override("font_size", 14)
	skip_btn.add_theme_color_override("font_color", Color(0.95, 0.86, 0.7))
	skip_btn.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.09, 0.08, 0.4)
	sb.border_color = Color(0.72, 0.58, 0.35, 0.8)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	skip_btn.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.2, 0.16, 0.1, 0.8)
	skip_btn.add_theme_stylebox_override("hover", sbh)
	skip_btn.add_theme_stylebox_override("focus", sbh)
	skip_btn.add_theme_stylebox_override("pressed", sbh)
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.pressed.connect(_finish)
	root.add_child(skip_btn)


func play(p_lines: Array, p_done: Callable) -> void:
	lines = p_lines
	on_done = p_done
	index = 0
	active = true
	visible = true
	get_tree().paused = true
	_show_line(0)


func _show_line(i: int) -> void:
	index = i
	var line: Dictionary = lines[i]
	speaker = line.get("who", "NARATOR")
	portrait_kind = line.get("portrait", "nara")
	name_label.text = speaker
	var col := Art.GOLD_LIGHT
	match portrait_kind:
		"nara":
			col = Color("#9fd8ff")
		"boss":
			col = Color("#ff8f8f")
	name_label.add_theme_color_override("font_color", col)
	text_label.text = line.get("text", "")
	total_chars = text_label.text.length()
	text_label.visible_characters = 0
	typing = true
	char_time = 0.0
	hint.text = "LANJUT [SPASI] ▸"
	hint.modulate.a = 0.35
	portrait.queue_redraw()


func _process(delta: float) -> void:
	if not active:
		return
	t += delta
	if typing:
		char_time += delta * 52.0
		text_label.visible_characters = int(char_time)
		if int(char_time) >= total_chars:
			typing = false
			text_label.visible_characters = -1
			hint.modulate.a = 1.0
	else:
		hint.modulate.a = 0.55 + 0.45 * sin(t * 4.0)
	portrait.queue_redraw()
	box_rect.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event.is_action_pressed("interact_next"):
		get_viewport().set_input_as_handled()
		_advance()


func _advance() -> void:
	if typing:
		typing = false
		text_label.visible_characters = -1
		hint.modulate.a = 1.0
		return
	if index + 1 < lines.size():
		_show_line(index + 1)
	else:
		_finish()


func _finish() -> void:
	if not active:
		return
	active = false
	get_tree().paused = false
	hide()
	var cb := on_done
	if cb.is_valid():
		if cb.get_object() != null and is_instance_valid(cb.get_object()):
			cb.call()
	queue_free()


func _draw_box() -> void:
	var ci := box_rect
	var r := Rect2(Vector2.ZERO, box_rect.size)
	ci.draw_rect(r, Color(0.055, 0.075, 0.08, 0.94))
	ci.draw_rect(Rect2(3, 3, r.size.x - 6, r.size.y - 6), Color(0.06, 0.08, 0.085, 1.0))
	# bingkai emas-perunggu tipis
	ci.draw_rect(Rect2(4, 4, r.size.x - 8, r.size.y - 8), Color(0.72, 0.58, 0.34, 0.95), false, 2.0)
	ci.draw_rect(Rect2(9, 9, r.size.x - 18, r.size.y - 18), Color(0.72, 0.58, 0.34, 0.28), false, 1.0)
	# ornamen sudut
	for p in [Vector2(4, 4), Vector2(r.size.x - 4, 4), Vector2(4, r.size.y - 4), Vector2(r.size.x - 4, r.size.y - 4)]:
		ci.draw_circle(p, 4.0, Art.GOLD)
	# pemisah potret
	ci.draw_line(Vector2(214, 22), Vector2(214, r.size.y - 22), Color(0.72, 0.58, 0.34, 0.35), 1.5)
	ci.draw_line(Vector2(40, r.size.y - 46), Vector2(r.size.x - 40, r.size.y - 46), Color(1, 1, 1, 0.07), 1.0)


func _draw_portrait() -> void:
	var ci := portrait
	var c := Vector2(75, 156)
	ci.draw_rect(Rect2(Vector2.ZERO, portrait.size), Color(0.09, 0.11, 0.12, 0.9))
	ci.draw_rect(Rect2(Vector2.ZERO, portrait.size), Color(0.72, 0.58, 0.34, 0.7), false, 2.0)
	ci.draw_rect(Rect2(4, 4, portrait.size.x - 8, portrait.size.y - 8), Color(1, 1, 1, 0.05))
	var glow := Color(0.5, 0.9, 1.0, 0.08 + 0.03 * sin(t * 2.0))
	ci.draw_circle(c + Vector2(0, -40), 66, glow)
	match portrait_kind:
		"nara":
			Art.draw_nara(ci, c, 1.55, "idle", t, -1.2, 1.0)
		"boss":
			Art.draw_boss(ci, c + Vector2(0, -30), 0.72, t)
		_:
			Art.draw_crystal(ci, c + Vector2(0, -50), 34, Art.CYAN, t)

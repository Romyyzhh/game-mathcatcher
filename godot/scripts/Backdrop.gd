extends Node2D

## Latar parallax prosedural per level (hutan / gua / kastil).

var theme := "forest"
var t := 0.0
var bg_texture: Texture2D


func _ready() -> void:
	z_index = -50
	t = randf() * 10.0
	bg_texture = Art.tex("res://assets/backgrounds/lv%s_bg.png" % _theme_suffix())


func _theme_suffix() -> String:
	match theme:
		"cave":
			return "2_cave"
		"castle":
			return "3_castle"
		_:
			return "1_forest"


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var cam := get_viewport().get_camera_2d()
	var size := Vector2(1280, 720)
	var center := Vector2(640, 360)
	if cam != null:
		center = cam.get_screen_center_position()
	var view := Rect2(center - size * 0.5, size)
	draw_set_transform(view.position, 0.0, Vector2.ONE)
	if bg_texture != null:
		var px := view.position.x
		var off := fmod(px * 0.35, size.x * 2.0)
		draw_texture_rect(bg_texture, Rect2(-off, 0, size.x, size.y), false)
		draw_texture_rect(bg_texture, Rect2(-off + size.x, 0, size.x, size.y), false, Color(1, 1, 1, 1))
	else:
		Art.draw_backdrop(self, theme, Vector2(view.position.x, 0), size, t)
	# bayangan tepi atas/bawah agar UI terbaca
	draw_rect(Rect2(0, 0, size.x, 70), Color(0.02, 0.04, 0.05, 0.28))
	draw_rect(Rect2(0, size.y - 60, size.x, 60), Color(0.02, 0.04, 0.05, 0.20))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

extends StaticBody2D

## Platform runtuh: bergetar 0.7 detik, jatuh, lalu muncul lagi setelah 3 detik.

var size := Vector2(160, 24)
var state := "stable"
var timer := 0.0
var shake_off := Vector2.ZERO
var shape_node: CollisionShape2D


func setup(pos: Vector2, sz: Vector2) -> void:
	position = pos
	size = sz


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	z_index = 4
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	add_child(shape)
	shape_node = shape


func on_player_stand() -> void:
	if state == "stable":
		state = "shaking"
		timer = 0.7


func _process(delta: float) -> void:
	match state:
		"shaking":
			timer -= delta
			shake_off = Vector2(randf_range(-3, 3), randf_range(-2, 2))
			if timer <= 0.0:
				state = "gone"
				timer = 3.0
				shake_off = Vector2.ZERO
				shape_node.set_deferred("disabled", true)
				queue_redraw()
		"gone":
			timer -= delta
			if timer <= 0.0:
				state = "stable"
				shape_node.set_deferred("disabled", false)
				queue_redraw()
	queue_redraw()


func _draw() -> void:
	if state == "gone":
		return
	draw_set_transform(shake_off + Vector2(-size.x * 0.5, -size.y * 0.5), 0.0, Vector2.ONE)
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color("#6d6470"))
	draw_rect(Rect2(0, 0, size.x, 8), Color("#8d8494"))
	# retakan
	draw_line(Vector2(size.x * 0.25, 2), Vector2(size.x * 0.35, size.y * 0.7), Art.INK, 2.0)
	draw_line(Vector2(size.x * 0.35, size.y * 0.7), Vector2(size.x * 0.22, size.y), Art.INK, 2.0)
	draw_line(Vector2(size.x * 0.7, 0), Vector2(size.x * 0.62, size.y * 0.8), Art.INK, 2.0)
	draw_rect(r, Art.INK, false, 2.0)
	if state == "shaking":
		for i in 3:
			var p := Vector2(randf_range(0, size.x), randf_range(0, size.y))
			draw_circle(p, 2.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

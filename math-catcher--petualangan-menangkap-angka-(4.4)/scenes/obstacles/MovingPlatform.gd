extends AnimatableBody2D

## Platform rantai/roda gigi yang bergerak bolak-balik.

var start_pos := Vector2.ZERO
var end_pos := Vector2.ZERO
var size := Vector2(180, 24)
var speed := 0.6
var style := "cave"
var t := 0.0


func setup(a: Vector2, b: Vector2, sz: Vector2, spd := 0.6, st := "cave") -> void:
	start_pos = a
	end_pos = b
	size = sz
	speed = spd
	style = st
	position = a


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	z_index = 5
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	add_child(shape)
	if start_pos == Vector2.ZERO and end_pos == Vector2.ZERO:
		start_pos = position
		end_pos = position + Vector2(200, 0)


func _physics_process(delta: float) -> void:
	t += delta
	var k := (sin(t * speed) + 1.0) * 0.5
	position = start_pos.lerp(end_pos, k)
	queue_redraw()


func _draw() -> void:
	var r := Rect2(-size * 0.5, size)
	if style == "wood":
		Art.draw_bridge(self, Rect2(-size.x * 0.5, -8, size.x, 12))
	else:
		Art.rrect(self, r, Art.WOOD, 4.0, 2.5)
		var x := -size.x * 0.5 + 8
		while x < size.x * 0.5 - 6:
			draw_line(Vector2(x, -size.y * 0.5 + 2), Vector2(x, size.y * 0.5 - 2), Art.WOOD_DARK, 2.0)
			x += 18.0
		# rantai / roda gigi
		for side in [-1.0, 1.0]:
			var c := Vector2(side * (size.x * 0.5 - 14), -size.y * 0.5 - 14)
			draw_circle(c, 9, Color("#8a8f99"))
			draw_arc(c, 9, 0, TAU, 12, Art.INK, 2.0)
			for i in 6:
				var a := TAU * float(i) / 6.0 + t
				draw_line(c, c + Vector2(cos(a), sin(a)) * 12.0, Color("#6b7078"), 3.0)
			draw_line(c + Vector2(0, -10), c + Vector2(0, -120), Color(0.35, 0.33, 0.36), 2.0)

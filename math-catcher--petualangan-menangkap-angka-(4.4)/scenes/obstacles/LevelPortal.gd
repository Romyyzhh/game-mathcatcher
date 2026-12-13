extends Area2D

## Portal Rune di ujung level. Aktif setelah target jawaban benar terpenuhi.

var active := false
var t := 0.0
var level_ref: Node = null
var triggered := false
var label := "PORTAL"


func setup(pos: Vector2, level: Node) -> void:
	position = pos
	level_ref = level


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	z_index = 3
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(80, 140)
	shape.shape = rect
	shape.position = Vector2(0, -10)
	add_child(shape)
	body_entered.connect(_on_body_entered)


func set_active(v: bool) -> void:
	if v != active:
		active = v
		if v:
			AudioManager.play_sfx("portal")
	queue_redraw()


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	Art.draw_portal(self, Vector2(0, 60), active, t)
	# papan petunjuk
	draw_rect(Rect2(56, 6, 92, 28), Color("#c9a26b"))
	draw_rect(Rect2(56, 6, 92, 28), Art.INK, false, 2.0)
	draw_line(Vector2(64, 34), Vector2(64, 52), Art.WOOD_DARK, 4.0)
	Art.text_left(self, Vector2(66, 27), label, 12, Art.INK)


func _on_body_entered(body: Node) -> void:
	if triggered:
		return
	if not active:
		if body is Player and level_ref != null and level_ref.has_method("on_portal_locked"):
			level_ref.on_portal_locked()
		return
	if body is Player:
		triggered = true
		if level_ref != null and level_ref.has_method("on_portal_entered"):
			level_ref.on_portal_entered()

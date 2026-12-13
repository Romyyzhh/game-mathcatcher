extends Area2D

## Bola angka. Yang benar berpendar emas, pengecoh oranye/ungu.

var value := 0
var is_correct := false
var zone_index := 0
var level_ref: Node = null
var caught := false
var cooldown := 0.0
var base_pos := Vector2.ZERO
var bob_phase := 0.0
var t := 0.0
var spawn_anim := 1.0


func setup(v: int, correct: bool, zone: int, level: Node, pos: Vector2) -> void:
	value = v
	is_correct = correct
	zone_index = zone
	level_ref = level
	base_pos = pos
	position = pos
	bob_phase = randf() * TAU


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	z_index = 8
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 30.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	if base_pos == Vector2.ZERO:
		base_pos = position


func _process(delta: float) -> void:
	t += delta
	cooldown = max(0.0, cooldown - delta)
	spawn_anim = max(0.0, spawn_anim - delta * 2.0)
	position = base_pos + Vector2(0, sin(t * 2.0 + bob_phase) * 11.0)
	queue_redraw()


func _draw() -> void:
	var r := 24.0 * (1.0 + spawn_anim * 0.4)
	if cooldown > 0.0:
		modulate.a = 0.45
	else:
		modulate.a = 1.0
	Art.draw_orb(self, Vector2.ZERO, r, str(value), is_correct, t)


func _on_body_entered(body: Node) -> void:
	if caught or cooldown > 0.0:
		return
	if not (body is Player):
		return
	var player := body as Player
	if is_correct:
		caught = true
		player.swing_net()
		if level_ref != null and level_ref.has_method("on_orb_caught"):
			level_ref.on_orb_caught(self)
		else:
			GameManager.register_correct()
		_vanish(true)
	else:
		player.swing_net()
		player.take_damage(1)
		cooldown = 1.6
		if level_ref != null and level_ref.has_method("on_decoy_caught"):
			level_ref.on_decoy_caught(self)


func _vanish(success: bool) -> void:
	monitoring = false
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.7, 1.7), 0.22)
	tw.tween_property(self, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(queue_free)

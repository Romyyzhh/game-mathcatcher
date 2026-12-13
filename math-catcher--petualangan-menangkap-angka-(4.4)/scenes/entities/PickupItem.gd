extends Area2D

## Item bantuan: hati (+1 nyawa), jam pasir (+10 detik), perisai (kebal 5 detik).

var kind := "heart"
var t := 0.0
var base_pos := Vector2.ZERO
var level_ref: Node = null
var taken := false


func setup(k: String, pos: Vector2, level: Node) -> void:
	kind = k
	position = pos
	base_pos = pos
	level_ref = level


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	z_index = 7
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 26.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	if base_pos == Vector2.ZERO:
		base_pos = position


func _process(delta: float) -> void:
	t += delta
	position = base_pos + Vector2(0, sin(t * 2.2) * 8.0)
	queue_redraw()


func _draw() -> void:
	Art.draw_item(self, Vector2.ZERO, kind, t)


func _on_body_entered(body: Node) -> void:
	if taken or not (body is Player):
		return
	taken = true
	var p := body as Player
	match kind:
		"heart":
			p.heal()
			AudioManager.play_sfx("item_heart")
		"hourglass":
			GameManager.add_time(10.0)
			AudioManager.play_sfx("item_hourglass")
		"shield":
			p.give_shield()
			AudioManager.play_sfx("item_shield")
	if level_ref != null and level_ref.has_method("spawn_popup"):
		var txt := "+1 HATI"
		var col := Art.RED
		if kind == "hourglass":
			txt = "+10 DETIK"
			col = Art.GOLD
		elif kind == "shield":
			txt = "PERISAI!"
			col = Art.CYAN
		level_ref.spawn_popup(txt, global_position + Vector2(0, -40), col)
	monitoring = false
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.6, 1.6), 0.2)
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	tw.chain().tween_callback(queue_free)

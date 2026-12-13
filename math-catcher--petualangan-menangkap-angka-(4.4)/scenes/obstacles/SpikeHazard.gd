extends Area2D

## Jebakan duri. Menyakiti Nara sekali per sentuhan (dengan jeda).

var size := Vector2(96, 34)
var cooldown := 0.0


func setup(pos: Vector2, sz: Vector2) -> void:
	position = pos
	size = sz


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	z_index = 6
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(size.x, size.y * 0.7)
	shape.shape = rect
	shape.position = Vector2(size.x * 0.5, size.y * 0.5)
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	cooldown = max(0.0, cooldown - delta)
	if cooldown <= 0.0:
		# cek ulang jika pemain berdiri di atas duri
		for b in get_overlapping_bodies():
			if b is Player:
				_hurt(b)
				break
	queue_redraw()


func _draw() -> void:
	Art.draw_spikes(self, Rect2(0, 0, size.x, size.y))


func _on_body_entered(body: Node) -> void:
	if body is Player:
		_hurt(body)


func _hurt(body: Node) -> void:
	if cooldown > 0.0:
		return
	cooldown = 1.2
	(body as Player).take_damage(1)

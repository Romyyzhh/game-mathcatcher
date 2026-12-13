extends Area2D

## Bola Kegelapan milik Raja Kacau.

var velocity := Vector2.ZERO
var t := 0.0
var cooldown := 0.0
var life := 6.0
var level_ref: Node = null


func setup(pos: Vector2, dir: Vector2, speed := 260.0) -> void:
	position = pos
	velocity = dir.normalized() * speed


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	z_index = 12
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	t += delta
	life -= delta
	cooldown = max(0.0, cooldown - delta)
	position += velocity * delta
	if life <= 0.0 or position.x < -300.0 or position.y > 1000.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	Art.draw_dark_orb(self, Vector2.ZERO, 15.0, t)


func _on_body_entered(body: Node) -> void:
	if cooldown > 0.0:
		return
	if body is Player:
		cooldown = 1.0
		(body as Player).take_damage(1)
		queue_free()

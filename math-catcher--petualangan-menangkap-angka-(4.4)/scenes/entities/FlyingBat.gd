extends Area2D

## Kelelawar patroli: terbang bolak-balik, menyakiti Nara saat tersentuh.

var x_min := 0.0
var x_max := 0.0
var base_y := 360.0
var speed := 80.0
var dir := 1.0
var t := 0.0
var cooldown := 0.0
var home := Vector2.ZERO


func setup(x0: float, x1: float, y: float, spd := 80.0) -> void:
	x_min = minf(x0, x1)
	x_max = maxf(x0, x1)
	base_y = y
	speed = spd
	position = Vector2((x_min + x_max) * 0.5, y)
	home = position


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	z_index = 9
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 22.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	if x_max <= x_min:
		x_min = position.x - 160.0
		x_max = position.x + 160.0


func _physics_process(delta: float) -> void:
	t += delta
	cooldown = max(0.0, cooldown - delta)
	position.x += dir * speed * delta
	if position.x > x_max:
		position.x = x_max
		dir = -1.0
	elif position.x < x_min:
		position.x = x_min
		dir = 1.0
	position.y = base_y + sin(t * 2.4) * 16.0
	queue_redraw()


func _draw() -> void:
	Art.draw_bat(self, Vector2.ZERO, 0.8, t * 12.0, -dir, t)


func _on_body_entered(body: Node) -> void:
	if cooldown > 0.0:
		return
	if body is Player:
		(body as Player).take_damage(1)
		cooldown = 1.0

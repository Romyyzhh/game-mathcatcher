extends Node2D

## Serangan Cahaya emas dari jaring Nara menuju Raja Kacau.

var from := Vector2.ZERO
var to := Vector2.ZERO
var k := 0.0
var speed := 2200.0
var done := false
var life := 0.6
var t := 0.0


func setup(start: Vector2, target: Vector2) -> void:
	from = start
	to = target
	position = start


func _ready() -> void:
	z_index = 30
	life = maxf(0.12, from.distance_to(to) / speed)


func _process(delta: float) -> void:
	t += delta
	life -= delta
	k = clampf(1.0 - life / maxf(0.12, from.distance_to(to) / speed), 0.0, 1.0)
	queue_redraw()
	if life <= 0.0:
		queue_free()


func _draw() -> void:
	var head := from.lerp(to, ease(k, 0.55))
	var tail := from.lerp(head, 0.45)
	Art.draw_light_beam(self, tail, head, t)
	var dir := (to - from).normalized()
	var perp := Vector2(-dir.y, dir.x)
	for i in 3:
		var p := head - dir * 26.0 * i
		Art.ell(self, p + perp * sin(t * 20.0 + i) * 8.0, 5.0, 5.0, Color(1, 0.95, 0.7, 0.55))
	Art.ell(self, head, 16, 16, Color(1, 0.95, 0.7, 0.35))

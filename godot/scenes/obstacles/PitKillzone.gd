extends Area2D

## Area di dasar jurang: Nara kehilangan 1 hati lalu teleport ke pijakan aman terakhir.

var size := Vector2(200, 120)


func setup(pos: Vector2, sz: Vector2) -> void:
	position = pos
	size = sz


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = size * 0.5
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body is Player:
		(body as Player).fall_in_pit()

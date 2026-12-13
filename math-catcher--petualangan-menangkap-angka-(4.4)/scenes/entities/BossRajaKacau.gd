extends Node2D

## Raja Kacau - boss akhir Level 3.

var active := false
var defeated := false
var shoot_clock := 1.2
var t := 0.0
var flash := 0.0
var cast := 0.0
var burst := 0
var player_ref: Node2D = null
var level_ref: Node = null
var orb_scene: PackedScene = preload("res://scenes/entities/DarkOrbProjectile.tscn")


func setup(level: Node, player: Node2D) -> void:
	level_ref = level
	player_ref = player


func _ready() -> void:
	z_index = 12


func activate() -> void:
	active = true
	shoot_clock = 1.4


func _process(delta: float) -> void:
	t += delta
	flash = max(0.0, flash - delta * 2.0)
	cast = max(0.0, cast - delta)
	queue_redraw()
	if not active or defeated or not GameManager.running:
		return
	shoot_clock -= delta
	if shoot_clock <= 0.0:
		shoot_clock = 2.1 if burst % 3 != 2 else 1.5
		_shoot()
		burst += 1


func _shoot() -> void:
	if player_ref == null or not is_instance_valid(player_ref):
		return
	cast = 0.5
	var origin := global_position + Vector2(-60, -30)
	var dir := (player_ref.global_position + Vector2(0, -20) - origin).normalized()
	var spread := 0.0
	if burst % 3 == 2:
		for i in 3:
			var o := orb_scene.instantiate()
			o.setup(origin, dir.rotated((i - 1) * 0.22), 280.0)
			get_parent().add_child(o)
	else:
		var o := orb_scene.instantiate()
		o.setup(origin, dir.rotated(spread), 250.0)
		get_parent().add_child(o)
	AudioManager.play_sfx("beam")


func take_hit() -> void:
	if defeated:
		return
	flash = 0.6
	AudioManager.play_sfx("boss_hurt")
	if GameManager.boss_hp <= 0:
		_defeat()


func _defeat() -> void:
	defeated = true
	active = false
	AudioManager.play_sfx("boss_defeat")
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "rotation", -0.5, 1.4)
	tw.tween_property(self, "modulate:a", 0.0, 1.4)
	tw.tween_property(self, "position:y", position.y + 80.0, 1.4)
	tw.chain().tween_callback(_on_gone)


func _on_gone() -> void:
	if level_ref != null and level_ref.has_method("on_boss_defeated"):
		level_ref.on_boss_defeated()
	queue_free()


func _draw() -> void:
	Art.draw_boss(self, Vector2.ZERO, 1.0, t, "cast" if cast > 0.0 else "idle", flash)

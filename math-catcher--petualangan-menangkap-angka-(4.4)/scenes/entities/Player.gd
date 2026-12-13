class_name Player
extends CharacterBody2D

## Nara - karakter pemain.

const SPEED := 300.0
const ACCEL := 2400.0
const ACCEL_AIR := 1700.0
const FRICTION := 2600.0
const JUMP_VELOCITY := -600.0
const GRAVITY := 1600.0
const COYOTE_TIME := 0.12
const JUMP_BUFFER := 0.12

var facing := 1.0
var anim_state := "idle"
var anim_t := 0.0
var net_anim := 0.0
var coyote := 0.0
var jump_buffer := 0.0
var invuln := 0.0
var shield_time := 0.0
var hurt_flash := 0.0
var last_safe_position := Vector2.ZERO
var safe_clock := 0.0
var shake := 0.0
var spawn_point := Vector2.ZERO

var camera: Camera2D
var sheet: Texture2D
var beam_scene: PackedScene = preload("res://scenes/entities/LightBeamProjectile.tscn")


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 10.0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 56)
	shape.shape = rect
	shape.position = Vector2(0, 0)
	add_child(shape)

	camera = Camera2D.new()
	camera.position = Vector2(0, -40)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	add_child(camera)
	camera.make_current()

	sheet = Art.tex("res://assets/sprites/nara_spritesheet.png")
	if spawn_point == Vector2.ZERO:
		spawn_point = global_position
	last_safe_position = spawn_point


func _physics_process(delta: float) -> void:
	anim_t += delta

	# input horizontal
	var input_axis := 0.0
	if GameManager.running and not get_tree().paused:
		input_axis = Input.get_axis("move_left", "move_right")
	if input_axis != 0.0:
		facing = signf(input_axis)
		var acc := ACCEL if is_on_floor() else ACCEL_AIR
		velocity.x = move_toward(velocity.x, input_axis * SPEED, acc * delta)
	else:
		var fr := FRICTION if is_on_floor() else FRICTION * 0.25
		velocity.x = move_toward(velocity.x, 0.0, fr * delta)

	# gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		coyote = max(0.0, coyote - delta)
	else:
		coyote = COYOTE_TIME

	# jump buffer + coyote time
	if GameManager.running and not get_tree().paused:
		if Input.is_action_just_pressed("jump"):
			jump_buffer = JUMP_BUFFER
	if jump_buffer > 0.0 and coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer = 0.0
		coyote = 0.0
		AudioManager.play_sfx("jump")
	jump_buffer = max(0.0, jump_buffer - delta)
	if Input.is_action_just_released("jump") and velocity.y < -220.0:
		velocity.y *= 0.55

	move_and_slide()

	# platform runtuh / bergerak
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var other := c.get_collider()
		if other != null and other.has_method("on_player_stand"):
			other.on_player_stand()

	# simpan posisi aman terakhir di atas tanah statis
	if is_on_floor() and global_position.y < 800.0:
		safe_clock += delta
		if safe_clock > 0.30:
			safe_clock = 0.0
			last_safe_position = global_position
	else:
		safe_clock = 0.0

	# state animasi
	if hurt_flash > 0.0:
		anim_state = "hurt"
	elif net_anim > 0.0:
		anim_state = "catch"
	elif not is_on_floor():
		anim_state = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 20.0:
		anim_state = "run"
	else:
		anim_state = "idle"

	# timer
	invuln = max(0.0, invuln - delta)
	shield_time = max(0.0, shield_time - delta)
	hurt_flash = max(0.0, hurt_flash - delta)
	net_anim = max(0.0, net_anim - delta)

	# kamera look-ahead ke kanan
	if camera != null:
		var target_look := facing * 130.0
		camera.position.x = lerpf(camera.position.x, target_look, 1.0 - exp(-3.0 * delta))
		if shake > 0.0:
			shake = max(0.0, shake - delta * 2.2)
			camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 14.0
		else:
			camera.offset = Vector2.ZERO
	modulate.a = 1.0
	if invuln > 0.0 and shield_time <= 0.0 and int(invuln * 12.0) % 2 == 0:
		modulate.a = 0.45

	if global_position.y > 900.0:
		fall_in_pit()

	queue_redraw()


func _draw() -> void:
	var feet := Vector2(0, 28)
	if sheet != null:
		var row := 0
		if anim_state == "run":
			row = 1
		elif anim_state == "jump" or anim_state == "fall":
			row = 2
		elif anim_state == "catch" or anim_state == "hurt":
			row = 3
		var col := 0
		match anim_state:
			"run":
				col = int(anim_t * 10.0) % 4
			"catch":
				col = 0
			"hurt":
				col = 1
			"jump":
				col = 0
			"fall":
				col = 1
			_:
				col = int(anim_t * 3.0) % 4
		var src := Rect2(col * 128, row * 128, 128, 128)
		var dst := Rect2(feet + Vector2(-64, -116), Vector2(128, 128))
		draw_texture_rect_region(sheet, dst, src)
		if shield_time > 0.0:
			Art.ell(self, Vector2(0, -30), 46, 52, Color(Art.CYAN.r, Art.CYAN.g, Art.CYAN.b, 0.12))
			draw_arc(Vector2(0, -30), 44, 0, TAU, 40, Color(Art.CYAN.r, Art.CYAN.g, Art.CYAN.b, 0.8), 2.5, true)
		return

	var aim := -1.15
	if anim_state == "run":
		aim = -1.0 + sin(anim_t * 9.0) * 0.10
	if net_anim > 0.0:
		var k := 1.0 - net_anim / 0.35
		aim = lerpf(-1.5, 0.35, ease(k, 0.4))
	if anim_state == "catch":
		aim = lerpf(aim, 0.2, clampf(1.0 - net_anim * 2.0, 0.0, 1.0))
	Art.draw_nara(self, feet, 1.0, anim_state, anim_t, aim, facing,
			clampf(hurt_flash * 3.0, 0.0, 1.0),
			shield_time)


# ------------------------------------------------------------------ AKSI
func swing_net() -> void:
	net_anim = 0.35


func take_damage(amount := 1) -> void:
	if invuln > 0.0 or shield_time > 0.0:
		return
	if not GameManager.running:
		return
	AudioManager.play_sfx("hurt")
	hurt_flash = 0.5
	invuln = 1.2
	shake = 1.0
	velocity.y = -260.0
	velocity.x = -facing * 220.0
	GameManager.lose_heart()


func fall_in_pit() -> void:
	if not GameManager.running:
		return
	if invuln <= 0.0 and shield_time <= 0.0:
		GameManager.lose_heart()
		invuln = 1.2
		shake = 1.0
	if not is_inside_tree() or not GameManager.running:
		return
	global_position = last_safe_position + Vector2(0, -10)
	velocity = Vector2.ZERO
	invuln = 1.2


func give_shield() -> void:
	shield_time = 5.0


func heal() -> void:
	GameManager.hearts = mini(GameManager.max_hearts, GameManager.hearts + 1)
	GameManager.hearts_changed.emit(GameManager.hearts, GameManager.max_hearts)


func set_spawn(p: Vector2) -> void:
	spawn_point = p
	global_position = p
	last_safe_position = p


func set_camera_limits(left: float, right: float, top := -200.0, bottom := 800.0) -> void:
	if camera == null:
		return
	camera.limit_left = int(left)
	camera.limit_right = int(right)
	camera.limit_top = int(top)
	camera.limit_bottom = int(bottom)


func fire_beam(target: Vector2) -> void:
	if not is_inside_tree():
		return
	var beam := beam_scene.instantiate()
	beam.setup(global_position + Vector2(facing * 30, -40), target)
	get_parent().add_child(beam)
	AudioManager.play_sfx("beam")

extends Node

## Alat sementara: ambil screenshot tiap layar untuk verifikasi visual.

var dir := ""


func _ready() -> void:
	dir = ProjectSettings.globalize_path("res://.build/shots/")
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(45)
	await _shot("01_menu")

	GameManager.start_level(1)
	await _wait(30)
	await _shot("02_narrative_l1")
	_skip_overlay()
	await _wait(45)
	await _shot("03_level1_play")

	_player().global_position = Vector2(2050, 470)
	await _wait(70)
	await _shot("04_level1_mid")

	GameManager.start_level(2)
	await _wait(25)
	_skip_overlay()
	await _wait(45)
	_player().global_position = Vector2(2350, 450)
	await _wait(70)
	await _shot("05_level2_play")

	GameManager.start_level(3)
	await _wait(25)
	_skip_overlay()
	await _wait(40)
	_player().global_position = Vector2(4050, 480)
	await _wait(90)
	await _shot("06_level3_arena")

	GameManager.correct = 8
	GameManager.target = 8
	GameManager.hearts = 3
	GameManager.final_score = 1320
	GameManager.time_bonus = 120
	GameManager.time_left = 42.0
	GameManager.stars = 3
	get_tree().change_scene_to_file("res://scenes/ui/ResultScreen.tscn")
	await _wait(40)
	await _shot("07_result")

	GameManager.game_over_reason = "WAKTU HABIS"
	GameManager.score = 140
	GameManager.correct = 3
	GameManager.target = 5
	get_tree().change_scene_to_file("res://scenes/ui/GameOverScreen.tscn")
	await _wait(40)
	await _shot("08_gameover")

	get_tree().quit()


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := dir + name + ".png"
	var err := img.save_png(path)
	print("SHOT ", path, " err=", err)


func _overlay() -> Node:
	return get_tree().get_root().find_child("NarrativeOverlay", true, false)


func _skip_overlay() -> void:
	var ov := _overlay()
	if ov != null and ov.has_method("_finish"):
		ov._finish()


func _player() -> Node:
	return get_tree().get_root().find_child("Player", true, false)

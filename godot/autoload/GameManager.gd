extends Node

## State global game: nyawa, skor, timer, soal, progres level, narasi, pengaturan.

signal hearts_changed(hearts: int, max_hearts: int)
signal score_changed(score: int)
signal correct_changed(correct: int, target: int)
signal question_changed(question: String)
signal timer_changed(time_left: float)
signal boss_hp_changed(hp: int, max_hp: int)
signal portal_ready(ready: bool)
signal game_over(reason: String)

const MAIN_MENU := "res://scenes/ui/MainMenu.tscn"
const RESULT_SCENE := "res://scenes/ui/ResultScreen.tscn"
const GAME_OVER_SCENE := "res://scenes/ui/GameOverScreen.tscn"

const LEVELS := [
	{
		"id": 1,
		"name": "LEVEL 1: HUTAN PENJUMLAHAN",
		"scene": "res://scenes/levels/Level1_Hutan.tscn",
		"length": 5000,
		"time": 90.0,
		"target": 5,
		"op": "add",
		"theme": "forest",
	},
	{
		"id": 2,
		"name": "LEVEL 2: GUA PERKALIAN",
		"scene": "res://scenes/levels/Level2_Gua.tscn",
		"length": 5600,
		"time": 100.0,
		"target": 6,
		"op": "mul",
		"theme": "cave",
	},
	{
		"id": 3,
		"name": "LEVEL 3: KASTIL RAJA KACAU",
		"scene": "res://scenes/levels/Level3_Kastil.tscn",
		"length": 5200,
		"time": 120.0,
		"target": 8,
		"op": "mixed",
		"theme": "castle",
	},
]

const PROLOGUE := [
	{
		"who": "NARATOR",
		"portrait": "crystal",
		"text": "Raja Kacau memecahkan Kristal Angka Ajaib dan seluruh pecahan angka berhamburan ke penjuru Negeri Angka!",
	},
	{
		"who": "NARA",
		"portrait": "nara",
		"text": "Jangan khawatir! Dengan jaring penangkap ini, aku akan mengumpulkan semua jawaban yang benar dan memulihkan Negeri Angka!",
	},
	{
		"who": "NARATOR",
		"portrait": "crystal",
		"text": "Bantu Nara menangkap angka yang benar agar Negeri Angka pulih. Tekan SPASI atau klik untuk memulai petualangan.",
	},
]

const INTROS := {
	1: [
		{
			"who": "NARATOR",
			"portrait": "crystal",
			"text": "Babak 1: Hutan Penjumlahan. Energi hutan mulai meredup karena pecahan angka dasar tersebar di antara pepohonan.",
		},
		{
			"who": "NARA",
			"portrait": "nara",
			"text": "Perhatikan soal penjumlahan di atas! Aku harus melompati jurang, menghindari angka pengecoh, dan menangkap 5 jawaban benar untuk membuka Portal Rune!",
		},
	],
	2: [
		{
			"who": "NARATOR",
			"portrait": "crystal",
			"text": "Babak 2: Gua Perkalian. Jauh di bawah tanah, gema kristal menarik kelelawar penjaga dan mengaktifkan jebakan duri kuno.",
		},
		{
			"who": "NARA",
			"portrait": "nara",
			"text": "Tantangannya meningkat menjadi perkalian! Manfaatkan platform rantai bergerak, ambil Hati atau Jam Pasir jika butuh bantuan, dan kumpulkan 6 jawaban benar!",
		},
	],
	3: [
		{
			"who": "RAJA KACAU",
			"portrait": "boss",
			"text": "Hahaha! Kau berani menginjakkan kaki di kastilku, bocah kecil? Operasi campuran ini akan menghancurkan langkahmu!",
		},
		{
			"who": "NARA",
			"portrait": "nara",
			"text": "Aku tidak takut! Setiap jawaban benar akan mengisi jaringku dengan Serangan Cahaya untuk meruntuhkan pertahananmu, Raja Kacau!",
		},
		{
			"who": "NARATOR",
			"portrait": "crystal",
			"text": "Babak Terakhir: Kastil Raja Kacau. Hati-hati terhadap pijakan batu yang mudah runtuh dan Bola Kegelapan. Kalahkan Raja Kacau dengan 8 jawaban benar!",
		},
	],
}

const EPILOGUE := [
	{
		"who": "RAJA KACAU",
		"portrait": "boss",
		"text": "Tidak mungkin... cahaya angka ini terlalu kuat! Kekuatan kacauku sirna...",
	},
	{
		"who": "NARATOR",
		"portrait": "crystal",
		"text": "Berhasil! Semua pecahan angka kembali menyatu membentuk Kristal Angka Ajaib yang utuh. Negeri Angka kini kembali damai berkat keberanian Nara!",
	},
]

# ------------------------------------------------------------------ STATE
var current_level := 1
var hearts := 3
var max_hearts := 3
var score := 0
var correct := 0
var target := 5
var time_left := 90.0
var running := false
var level_name := ""
var level_length := 5000
var theme := "forest"
var op := "add"
var boss_hp := 8
var boss_max := 8
var current_question := ""

var game_over_reason := ""
var final_score := 0
var stars := 0
var time_bonus := 0

# pengaturan
var bgm_volume := 0.7
var sfx_volume := 0.9
var touch_controls := false

var rng := RandomNumberGenerator.new()

const SETTINGS_PATH := "user://mathcatcher.cfg"


func _ready() -> void:
	rng.randomize()
	load_settings()


func _process(delta: float) -> void:
	if not running:
		return
	if get_tree().paused:
		return
	time_left = max(0.0, time_left - delta)
	timer_changed.emit(time_left)
	if time_left <= 0.0:
		game_clean_stop()
		game_over_reason = "WAKTU HABIS"
		AudioManager.play_sfx("gameover")
		game_over.emit(game_over_reason)
		get_tree().paused = false
		get_tree().change_scene_to_file(GAME_OVER_SCENE)


func cfg() -> Dictionary:
	return LEVELS[clampi(current_level - 1, 0, LEVELS.size() - 1)]


func setup_state(index: int) -> void:
	current_level = clampi(index, 1, LEVELS.size())
	var c: Dictionary = LEVELS[current_level - 1]
	level_name = c.name
	level_length = c.length
	time_left = c.time
	target = c.target
	op = c.op
	theme = c.theme
	hearts = max_hearts
	score = 0
	correct = 0
	boss_max = 8
	boss_hp = 8
	stars = 0
	final_score = 0
	time_bonus = 0
	game_over_reason = ""
	current_question = ""
	running = false
	get_tree().paused = false


func start_level(index: int) -> void:
	setup_state(index)
	var c: Dictionary = LEVELS[current_level - 1]
	AudioManager.set_music(theme)
	get_tree().change_scene_to_file(c.scene)


func begin_play() -> void:
	running = true
	timer_changed.emit(time_left)


func game_clean_stop() -> void:
	running = false


# ------------------------------------------------------------------ SOAL
func make_question(level_op := "") -> Dictionary:
	var o: String = level_op if level_op != "" else op
	var answer := 0
	var qtext := ""
	match o:
		"add":
			var a := rng.randi_range(2, 15)
			var b := rng.randi_range(2, 15)
			answer = a + b
			qtext = "%d + %d = ?" % [a, b]
		"mul":
			var a := rng.randi_range(2, 9)
			var b := rng.randi_range(2, 9)
			answer = a * b
			qtext = "%d × %d = ?" % [a, b]
		_:
			var divider := rng.randi_range(2, 9)
			var quot := rng.randi_range(2, 9)
			var add := rng.randi_range(2, 15)
			var dividend := divider * quot
			answer = quot + add
			qtext = "(%d : %d) + %d = ?" % [dividend, divider, add]
	var decoys: Array[int] = []
	var guard := 0
	while decoys.size() < 2 and guard < 60:
		guard += 1
		var d: int = answer + rng.randi_range(-6, 8)
		if d < 1:
			d = answer + rng.randi_range(1, 6)
		if d == answer or decoys.has(d):
			continue
		decoys.append(d)
	return {"text": qtext, "answer": answer, "decoys": decoys}


func set_question(q: String) -> void:
	if q == current_question:
		return
	current_question = q
	question_changed.emit(q)


# ------------------------------------------------------------------ SKOR & NYAWA
func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)
	if score < 0:
		score = 0


func register_correct() -> void:
	if not running:
		return
	correct += 1
	score += 10
	correct_changed.emit(correct, target)
	score_changed.emit(score)


func is_portal_ready() -> bool:
	return correct >= target


func lose_heart() -> void:
	if not running:
		return
	hearts = max(0, hearts - 1)
	hearts_changed.emit(hearts, max_hearts)
	AudioManager.play_sfx("hurt")
	if hearts <= 0:
		game_clean_stop()
		game_over_reason = "NYAWA HABIS"
		AudioManager.play_sfx("gameover")
		game_over.emit(game_over_reason)
		get_tree().paused = false
		get_tree().change_scene_to_file(GAME_OVER_SCENE)


func damage_boss(amount := 1) -> void:
	boss_hp = max(0, boss_hp - amount)
	boss_hp_changed.emit(boss_hp, boss_max)
	AudioManager.play_sfx("beam_hit")


func add_time(seconds: float) -> void:
	time_left = min(999.0, time_left + seconds)
	timer_changed.emit(time_left)


func finish_level() -> void:
	if not running:
		return
	game_clean_stop()
	time_bonus = int(time_left) * 10
	final_score = score + time_bonus
	stars = clampi(hearts, 1, 3)
	AudioManager.play_sfx("victory")
	get_tree().paused = false
	get_tree().change_scene_to_file(RESULT_SCENE)


func go_main_menu() -> void:
	get_tree().paused = false
	running = false
	AudioManager.set_music("menu")
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file(MAIN_MENU)


func retry_level() -> void:
	start_level(current_level)


# ------------------------------------------------------------------ PENGATURAN
func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_PATH) == OK:
		bgm_volume = cf.get_value("audio", "bgm", 0.7)
		sfx_volume = cf.get_value("audio", "sfx", 0.9)
		touch_controls = cf.get_value("input", "touch", false)


func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "bgm", bgm_volume)
	cf.set_value("audio", "sfx", sfx_volume)
	cf.set_value("input", "touch", touch_controls)
	cf.save(SETTINGS_PATH)

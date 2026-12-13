extends Node

## Audio prosedural: seluruh SFX dan musik dihasilkan lewat AudioStreamGenerator,
## jadi game langsung bersuara tanpa file .wav/.ogg eksternal.

const RATE := 22050.0
const MAX_VOICES := 24

var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var voices: Array[Dictionary] = []
var sfx_cache: Dictionary = {}

var music_name := "menu"
var music_notes: Array = []
var music_index := 0
var music_timer := 0.0
var music_step := 0.30
var music_volume := 0.32

# Melodi disimpan sebagai nomor MIDI; 0 berarti istirahat.
const MELODIES := {
	"menu": [57, 0, 60, 64, 57, 0, 64, 60, 55, 0, 59, 62, 55, 0, 62, 59],
	"forest": [60, 64, 67, 72, 64, 67, 72, 76, 62, 65, 69, 74, 62, 65, 69, 65],
	"cave": [48, 51, 55, 51, 48, 55, 58, 55, 46, 49, 53, 49, 46, 53, 56, 53],
	"castle": [38, 0, 44, 0, 41, 0, 44, 0, 36, 0, 43, 0, 40, 0, 43, 0],
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = AudioStreamPlayer.new()
	player.name = "Synth"
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = RATE
	gen.buffer_length = 0.20
	player.stream = gen
	player.volume_db = 0.0
	add_child(player)
	player.play()
	playback = player.get_stream_playback() as AudioStreamGeneratorPlayback
	_build_sfx()
	set_music("menu")


# ------------------------------------------------------------------ MIXER
func _process(_delta: float) -> void:
	_advance_music()
	if player == null:
		return
	if playback == null or not player.playing:
		player.play()
		playback = player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var frames := playback.get_frames_available()
	if frames <= 0:
		return
	frames = mini(frames, 4096)
	var mix := PackedFloat32Array()
	mix.resize(frames)
	for v in voices:
		var i: int = v.i
		var buf: PackedFloat32Array = v.buf
		var vol: float = v.vol
		var n := mini(frames, buf.size() - i)
		for k in n:
			mix[k] += buf[i + k] * vol
		v.i = i + n
	# buang voice yang selesai
	var keep: Array[Dictionary] = []
	for v in voices:
		if v.i < (v.buf as PackedFloat32Array).size():
			keep.append(v)
	voices = keep
	if voices.size() > MAX_VOICES:
		voices = voices.slice(voices.size() - MAX_VOICES)
	for k in frames:
		var s: float = clampf(mix[k], -0.95, 0.95)
		playback.push_frame(Vector2(s, s))


func _advance_music() -> void:
	music_timer += get_process_delta_time()
	while music_timer >= music_step:
		music_timer -= music_step
		if music_notes.is_empty():
			return
		var note: int = music_notes[music_index % music_notes.size()]
		music_index += 1
		if note > 0:
			var freq := 440.0 * pow(2.0, (float(note) - 69.0) / 12.0)
			_play_voice(_tone(freq, music_step * 2.6, 0.22, 0.05, 0.0, 2), music_volume * GameManager.bgm_volume)


func set_music(name: String) -> void:
	music_name = name
	music_notes = MELODIES.get(name, MELODIES["forest"])
	music_index = 0
	music_timer = 0.0
	if name == "castle":
		music_step = 0.34
		music_volume = 0.38
	else:
		music_step = 0.30
		music_volume = 0.32


func _play_voice(buf: PackedFloat32Array, vol: float) -> void:
	if buf.is_empty():
		return
	voices.append({"buf": buf, "i": 0, "vol": vol})


# ------------------------------------------------------------------ SYNTH
func _tone(freq: float, dur: float, vol: float, decay := 2.5, slide := 0.0, harm := 1) -> PackedFloat32Array:
	var n := int(RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	for i in n:
		var k := float(i) / float(n)
		var f := freq * (1.0 + slide * k)
		phase += TAU * f / RATE
		var s := sin(phase)
		if harm >= 2:
			s += 0.35 * sin(phase * 2.0)
		if harm >= 3:
			s += 0.18 * sin(phase * 3.0)
		var atk := minf(1.0, float(i) / (RATE * 0.005))
		var env := atk * pow(1.0 - k, decay)
		buf[i] = s * env * vol
	return buf


func _noise(dur: float, vol: float, lowpass := 0.25) -> PackedFloat32Array:
	var n := int(RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var prev := 0.0
	for i in n:
		var k := float(i) / float(n)
		var white := rng.randf_range(-1.0, 1.0)
		prev = lerpf(prev, white, lowpass)
		buf[i] = prev * pow(1.0 - k, 2.5) * vol
	return buf


func _seq(notes: Array, dur_each: float, vol: float, decay := 2.0, gap := 0.0) -> PackedFloat32Array:
	var total := int(RATE * (dur_each + gap) * notes.size()) + 8
	var buf := PackedFloat32Array()
	buf.resize(total)
	for idx in notes.size():
		var freq: float = notes[idx]
		var start := int(RATE * (dur_each + gap) * idx)
		var one := _tone(freq, dur_each, vol, decay, 0.0, 2)
		for i in one.size():
			if start + i < total:
				buf[start + i] += one[i]
	return buf


func _mix_buffers(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var n := maxi(a.size(), b.size())
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var s := 0.0
		if i < a.size():
			s += a[i]
		if i < b.size():
			s += b[i]
		out[i] = s
	return out


func _build_sfx() -> void:
	sfx_cache["jump"] = _tone(320.0, 0.16, 0.32, 2.0, 0.9, 2)
	sfx_cache["catch"] = _seq([880.0, 1174.0, 1568.0], 0.10, 0.30, 1.6, 0.02)
	sfx_cache["wrong"] = _mix_buffers(_tone(220.0, 0.30, 0.30, 1.6, -0.55, 2), _noise(0.18, 0.12))
	sfx_cache["hurt"] = _mix_buffers(_tone(180.0, 0.26, 0.34, 1.4, -0.5, 3), _noise(0.22, 0.20, 0.15))
	sfx_cache["item_heart"] = _seq([660.0, 990.0], 0.13, 0.30, 1.4)
	sfx_cache["item_hourglass"] = _tone(520.0, 0.36, 0.26, 1.2, 1.4, 2)
	sfx_cache["item_shield"] = _seq([784.0, 1046.0, 1318.0], 0.12, 0.24, 1.2)
	sfx_cache["beam"] = _tone(1300.0, 0.32, 0.26, 1.4, -0.75, 3)
	sfx_cache["beam_hit"] = _mix_buffers(_tone(140.0, 0.30, 0.38, 1.5, -0.4, 3), _noise(0.25, 0.22, 0.2))
	sfx_cache["portal"] = _seq([523.0, 659.0, 784.0, 1046.0], 0.14, 0.28, 1.2)
	sfx_cache["victory"] = _seq([523.0, 659.0, 784.0, 1046.0, 1318.0, 1568.0], 0.16, 0.30, 1.0)
	sfx_cache["gameover"] = _seq([392.0, 330.0, 262.0, 196.0], 0.28, 0.32, 1.4)
	sfx_cache["click"] = _tone(620.0, 0.06, 0.20, 3.0, 0.3, 1)
	sfx_cache["boss_hurt"] = _mix_buffers(_tone(90.0, 0.45, 0.42, 1.2, -0.3, 3), _noise(0.4, 0.18, 0.1))
	sfx_cache["boss_defeat"] = _seq([330.0, 262.0, 196.0, 131.0], 0.30, 0.36, 1.2)


func play_sfx(name: String) -> void:
	if GameManager.sfx_volume <= 0.01:
		return
	var buf: PackedFloat32Array = sfx_cache.get(name, PackedFloat32Array())
	if buf.is_empty():
		return
	_play_voice(buf, GameManager.sfx_volume)


func stop_music() -> void:
	music_notes = []


func start_music() -> void:
	set_music(music_name)

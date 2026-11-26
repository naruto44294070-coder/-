extends Node

var muted: bool = false

var _sfx_player: AudioStreamPlayer
var _laugh_player: AudioStreamPlayer
var _scare_player: AudioStreamPlayer

var _click_stream: AudioStream
var _trap_stream: AudioStream
var _win_stream: AudioStream
var _laugh_stream: AudioStream
var _math_fail_stream: AudioStream
var _scare_stream: AudioStream

func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_laugh_player = AudioStreamPlayer.new()
	_scare_player = AudioStreamPlayer.new()
	add_child(_sfx_player)
	add_child(_laugh_player)
	add_child(_scare_player)

	_click_stream = load("res://assets/audio/click.wav")
	_trap_stream = load("res://assets/audio/trap.wav")
	_win_stream = load("res://assets/audio/win.wav")
	_laugh_stream = load("res://assets/audio/teacher_laugh.ogg")
	_math_fail_stream = load("res://assets/audio/roast_math.ogg")
	_scare_stream = load("res://assets/audio/jumpscare.wav")

func set_muted(value: bool) -> void:
	muted = value
	if muted:
		stop_laugh()
		stop_jumpscare()
		_sfx_player.stop()

func play_click() -> void:
	if muted or _click_stream == null:
		return
	_sfx_player.stream = _click_stream
	_sfx_player.volume_db = -3.0
	_sfx_player.play()

func play_trap() -> void:
	if muted or _trap_stream == null:
		return
	_sfx_player.stream = _trap_stream
	_sfx_player.volume_db = -2.0
	_sfx_player.play()

func play_win() -> void:
	if muted or _win_stream == null:
		return
	_sfx_player.stream = _win_stream
	_sfx_player.volume_db = -2.0
	_sfx_player.play()

func play_laugh(laugh_only: bool = false) -> void:
	if muted:
		return
	stop_laugh()
	var pool: Array[AudioStream] = []
	if laugh_only:
		if _laugh_stream != null:
			pool.append(_laugh_stream)
	else:
		if _math_fail_stream != null:
			pool.append(_math_fail_stream)
		if _laugh_stream != null:
			pool.append(_laugh_stream)
	if pool.is_empty():
		return
	_laugh_player.stream = pool[randi() % pool.size()]
	_laugh_player.volume_db = 0.0
	_laugh_player.play()

func stop_laugh() -> void:
	if _laugh_player != null and _laugh_player.playing:
		_laugh_player.stop()

func play_jumpscare() -> void:
	if muted or _scare_stream == null:
		return
	stop_jumpscare()
	_scare_player.stream = _scare_stream
	_scare_player.volume_db = 2.0
	_scare_player.play()

func stop_jumpscare() -> void:
	if _scare_player != null and _scare_player.playing:
		_scare_player.stop()

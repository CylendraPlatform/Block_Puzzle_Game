extends Node
## Autoload "Audio" — plays original SFX and an optional ambient music loop,
## gated by the Settings autoload. Also fires device haptics.

const DIR := "res://assets/audio/"
const ART08_DIR := "res://assets/audio/art08/"
const SFX_FILES := {
	"tap": ART08_DIR + "ui_tap.wav",
	"slide": ART08_DIR + "piece_slide_end.wav",
	"bump": ART08_DIR + "invalid_move.wav",
	"exit": ART08_DIR + "gate_exit.wav",
	"win": ART08_DIR + "victory.wav",
	"pickup": ART08_DIR + "piece_pickup.wav",
	"undo": ART08_DIR + "undo.wav",
	"hint": ART08_DIR + "hint.wav",
	"freeze": ART08_DIR + "freeze.wav",
	"extra_time": ART08_DIR + "extra_time.wav",
	"coin_credit": ART08_DIR + "coin_credit.wav",
	"star_award": ART08_DIR + "star_award.wav",
	"lock_open": ART08_DIR + "lock_open.wav",
	"counter_tick": ART08_DIR + "counter_tick.wav",
	"blocker_remove": ART08_DIR + "blocker_remove.wav",
	"hidden_reveal": ART08_DIR + "hidden_reveal.wav",
	"timer_warning": ART08_DIR + "timer_warning.wav",
	"challenge_failed": ART08_DIR + "challenge_failed.wav",
}
const COOLDOWN_MS := {
	"tap": 40,
	"slide": 55,
	"bump": 110,
	"counter_tick": 90,
	"timer_warning": 450,
}

var _sfx: Dictionary = {}          ## name -> AudioStream
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last_played_ms: Dictionary = {}
var _music_player: AudioStreamPlayer
var _music_stream: AudioStream

func _ready() -> void:
	for key in SFX_FILES:
		var path: String = SFX_FILES[key]
		var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
		if s:
			_sfx[key] = s
	for i in range(8):                      ## small voice pool for overlap
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Master"
	_music_player.volume_db = -6.0
	add_child(_music_player)
	_music_stream = load(DIR + "music_loop.wav")
	if _music_stream is AudioStreamWAV:
		_music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		_music_stream.loop_begin = 0
	if Settings:
		Settings.changed.connect(_on_settings_changed)
	_apply_music()

func sfx(name: String) -> void:
	if not Settings or not Settings.sfx:
		return
	var s: AudioStream = _sfx.get(name)
	if s == null:
		return
	var cd := int(COOLDOWN_MS.get(name, 0))
	if cd > 0:
		var now := Time.get_ticks_msec()
		if now - int(_last_played_ms.get(name, -999999)) < cd:
			return
		_last_played_ms[name] = now
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = s
	p.play()

func haptic(ms: int = 20) -> void:
	if Settings and Settings.haptics:
		Input.vibrate_handheld(ms)

func _on_settings_changed() -> void:
	_apply_music()

func _apply_music() -> void:
	if Settings and Settings.music:
		if _music_stream and not _music_player.playing:
			_music_player.stream = _music_stream
			_music_player.play()
	else:
		_music_player.stop()

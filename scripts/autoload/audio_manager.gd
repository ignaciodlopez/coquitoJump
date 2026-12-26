extends Node
## Autoload "AudioManager": efectos de sonido y música, cada uno en su bus
## (ver default_bus_layout.tres).

enum Sfx { FLAP, POINT, HIT, GAME_OVER, CLICK, UNLOCK }

const STREAMS: Dictionary[Sfx, AudioStream] = {
	Sfx.FLAP: preload("res://assets/audio/flap.wav"),
	Sfx.POINT: preload("res://assets/audio/point.wav"),
	Sfx.HIT: preload("res://assets/audio/hit.wav"),
	Sfx.GAME_OVER: preload("res://assets/audio/game_over.wav"),
	Sfx.CLICK: preload("res://assets/audio/click.wav"),
	Sfx.UNLOCK: preload("res://assets/audio/unlock.wav"),
}
const MUSIC: AudioStream = preload("res://assets/audio/music.wav")
const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
## Veces que un mismo efecto puede sonar solapado.
const MAX_POLYPHONY := 4

var _players: Dictionary[Sfx, AudioStreamPlayer] = {}
var _music: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for sfx: Sfx in STREAMS:
		var player := _create_player(STREAMS[sfx], SFX_BUS)
		player.max_polyphony = MAX_POLYPHONY
		_players[sfx] = player
	_music = _create_player(MUSIC, MUSIC_BUS)
	SaveData.settings_changed.connect(_apply_settings)
	_apply_settings()


func play(sfx: Sfx) -> void:
	_players[sfx].play()


func stop_all() -> void:
	_music.stop()
	for player: AudioStreamPlayer in _players.values():
		player.stop()


func _create_player(stream: AudioStream, bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = bus
	add_child(player)
	return player


func _apply_settings() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(SFX_BUS), not SaveData.sfx_on)
	if not SaveData.music_on:
		_music.stop()
	elif not _music.playing:
		_music.play()

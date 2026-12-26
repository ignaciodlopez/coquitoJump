extends VBoxContainer
## Botones de música y sonidos, para el menú y la pausa.

@onready var _music_button: Button = $MusicButton
@onready var _sfx_button: Button = $SfxButton


func _ready() -> void:
	_music_button.pressed.connect(
			func() -> void: SaveData.set_music_enabled(not SaveData.music_on))
	_sfx_button.pressed.connect(
			func() -> void: SaveData.set_sfx_enabled(not SaveData.sfx_on))
	SaveData.settings_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_music_button.text = "Música: %s" % ("sí" if SaveData.music_on else "no")
	_sfx_button.text = "Sonidos: %s" % ("sí" if SaveData.sfx_on else "no")

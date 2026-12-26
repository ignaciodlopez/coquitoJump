class_name MainMenu
extends Control
## Menú de inicio. Contiene el selector de aspectos.

signal play_pressed
signal skin_changed
signal skins_toggled(open: bool)

@onready var _main: Control = %Main
@onready var _skin_selector: SkinSelector = %SkinSelector
@onready var _record_label: Label = %RecordLabel
@onready var _play_button: Button = %Main/Column/PlayButton
@onready var _skins_button: Button = %Main/Column/SkinsButton
@onready var _quit_button: Button = %Main/Column/QuitButton


func _ready() -> void:
	_play_button.pressed.connect(func() -> void: play_pressed.emit())
	_skins_button.pressed.connect(_open_skins)
	_quit_button.pressed.connect(func() -> void: get_tree().quit())
	# En web e iOS las aplicaciones no se cierran desde dentro
	_quit_button.visible = not (OS.has_feature("web") or OS.has_feature("ios"))
	_skin_selector.skin_changed.connect(func() -> void: skin_changed.emit())
	_skin_selector.closed.connect(_close_skins)


func open() -> void:
	_record_label.text = "Récord: %d" % SaveData.record if SaveData.record > 0 else ""
	_skin_selector.hide()
	_main.show()
	show()


## true si se ve la portada del menú (y no el selector de aspectos).
func is_on_main_screen() -> bool:
	return visible and _main.visible


func _open_skins() -> void:
	_main.hide()
	_skin_selector.open()
	skins_toggled.emit(true)


func _close_skins() -> void:
	open()
	skins_toggled.emit(false)

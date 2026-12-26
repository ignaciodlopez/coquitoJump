class_name SkinSelector
extends Control
## Selector de aspectos. Los bloqueados se ven apagados y no se pueden elegir.

signal skin_changed
signal closed

const LOCKED_TINT := Color(0.25, 0.22, 0.4)

var _index := 0

@onready var _preview: TextureRect = %Preview
@onready var _name_label: Label = %NameLabel
@onready var _status_label: Label = %StatusLabel
@onready var _previous_button: Button = %PreviousButton
@onready var _next_button: Button = %NextButton
@onready var _done_button: Button = %DoneButton


func _ready() -> void:
	_previous_button.pressed.connect(_move.bind(-1))
	_next_button.pressed.connect(_move.bind(1))
	_done_button.pressed.connect(_close)


func open() -> void:
	_index = SaveData.skin
	_refresh()
	show()


func _close() -> void:
	hide()
	closed.emit()


func _move(step: int) -> void:
	_index = wrapi(_index + step, 0, SaveData.SKINS.size())
	if SaveData.select_skin(_index):
		skin_changed.emit()
	_refresh()


func _refresh() -> void:
	var skin := SaveData.SKINS.get_skin(_index)
	var unlocked := SaveData.is_unlocked(_index)
	_preview.texture = skin.make_preview()
	_preview.modulate = Color.WHITE if unlocked else LOCKED_TINT
	_name_label.text = skin.display_name
	if unlocked:
		_status_label.text = "Elegido"
	else:
		_status_label.text = "Consigue %d puntos en total\nLlevas %d" % [skin.cost, SaveData.total_points]

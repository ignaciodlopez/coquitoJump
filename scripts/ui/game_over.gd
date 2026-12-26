class_name GameOverScreen
extends Control
## Resultado de la partida: puntos, récord, medalla y aspectos nuevos.

signal retry_pressed
signal menu_pressed

@onready var _score_label: Label = %ScoreLabel
@onready var _record_label: Label = %RecordLabel
@onready var medal_icon: TextureRect = %MedalIcon
@onready var _medal_label: Label = %MedalLabel
@onready var _unlock_label: Label = %UnlockLabel
@onready var _retry_button: Button = %RetryButton
@onready var _menu_button: Button = %MenuButton


func _ready() -> void:
	_retry_button.pressed.connect(func() -> void: retry_pressed.emit())
	_menu_button.pressed.connect(func() -> void: menu_pressed.emit())


func open(score: int, result: RunResult, medal: MedalData, first_medal: MedalData) -> void:
	_score_label.text = str(score)
	_record_label.text = "¡Nuevo récord!" if result.new_record else "Récord: %d" % SaveData.record

	medal_icon.visible = medal != null
	if medal != null:
		medal_icon.texture = medal.icon
		_medal_label.text = "Medalla de %s" % medal.display_name
	else:
		_medal_label.text = "Medalla de %s a los %d" % [first_medal.display_name.to_lower(), first_medal.points]

	_unlock_label.visible = not result.unlocked_skins.is_empty()
	_unlock_label.text = "¡Coquito nuevo: %s!" % ", ".join(result.unlocked_skins)
	show()

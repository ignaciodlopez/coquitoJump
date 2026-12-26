class_name Hud
extends Control
## Lo que se ve durante la partida: puntos, aviso inicial, destello y pausa.

signal pause_pressed

const BOUNCE_SCALE := Vector2(1.35, 1.35)
const BOUNCE_SECONDS := 0.18
const FLASH_ALPHA := 0.8
const FLASH_SECONDS := 0.25

var _bounce_tween: Tween
var _flash_tween: Tween

@onready var _score_label: Label = %ScoreLabel
@onready var _message_label: Label = %MessageLabel
@onready var _flash: ColorRect = %Flash
@onready var _pause_button: Button = %PauseButton


func _ready() -> void:
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())


func set_score(score: int) -> void:
	_score_label.text = str(score)


func set_score_visible(shown: bool) -> void:
	_score_label.visible = shown


func set_message_visible(shown: bool) -> void:
	_message_label.visible = shown


func set_pause_button_visible(shown: bool) -> void:
	_pause_button.visible = shown


func bounce_score() -> void:
	if _bounce_tween:
		_bounce_tween.kill()
	_score_label.pivot_offset = _score_label.size * 0.5
	_score_label.scale = BOUNCE_SCALE
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(_score_label, "scale", Vector2.ONE, BOUNCE_SECONDS) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func flash() -> void:
	if _flash_tween:
		_flash_tween.kill()
	_flash.color.a = FLASH_ALPHA
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 0.0, FLASH_SECONDS)

class_name PauseMenu
extends Control
## Menú de pausa. Su process_mode es "Always" para funcionar con el árbol pausado.

signal resume_pressed
signal menu_pressed

@onready var _resume_button: Button = %ResumeButton
@onready var _menu_button: Button = %MenuButton


func _ready() -> void:
	_resume_button.pressed.connect(func() -> void: resume_pressed.emit())
	_menu_button.pressed.connect(func() -> void: menu_pressed.emit())


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		resume_pressed.emit()

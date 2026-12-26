class_name SoundButton
extends Button
## Botón del juego: suena al pulsarlo y no toma el foco, para que la barra
## espaciadora siga sirviendo solo para volar. El aspecto lo da el tema.


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	# Se conecta antes que las acciones de cada pantalla, así el clic suena primero
	pressed.connect(AudioManager.play.bind(AudioManager.Sfx.CLICK))

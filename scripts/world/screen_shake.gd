class_name ScreenShake
extends Camera2D
## Cámara fija que tiembla al recibir un golpe. No afecta a la interfaz.

## Píxeles de intensidad que se pierden por segundo.
const DECAY := 20.0

var _strength := 0.0


func _process(delta: float) -> void:
	if _strength <= 0.0:
		offset = Vector2.ZERO
		return
	_strength = maxf(0.0, _strength - delta * DECAY)
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _strength


func shake(strength: float) -> void:
	_strength = strength

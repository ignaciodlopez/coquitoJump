class_name ScrollingLayer
extends Sprite2D
## Capa de fondo que se repite sin fin. Se desplaza moviendo su región.

## Píxeles por segundo.
@export var speed := 0.0

var _offset := 0.0

@onready var _margin := -region_rect.position.x


func _physics_process(delta: float) -> void:
	_offset = fposmod(_offset + speed * delta, float(texture.get_width()))
	region_rect.position.x = _offset - _margin

class_name Pipe
extends Area2D
## Una mitad de un obstáculo: cuerpo repetido, remate junto al hueco y hitbox.

const CAP_HEIGHT := 12.0

@onready var _body: TextureRect = $Body
@onready var _cap: TextureRect = $Cap
@onready var _shape: CollisionShape2D = $Shape


## Coloca el tramo entre top_y y top_y + height, centrado en x = 0.
## hangs_from_top indica que el remate va abajo y boca abajo.
func setup(top_y: float, height: float, width: float, hangs_from_top: bool,
		body_texture: Texture2D, cap_texture: Texture2D) -> void:
	var rectangle: RectangleShape2D = _shape.shape
	rectangle.size = Vector2(width, height)
	_shape.position = Vector2(0.0, top_y + height * 0.5)

	_body.texture = body_texture
	_body.position = Vector2(-width * 0.5, top_y if hangs_from_top else top_y + CAP_HEIGHT)
	_body.size = Vector2(width, height - CAP_HEIGHT)

	_cap.texture = cap_texture
	_cap.position = Vector2(-width * 0.5, top_y + height - CAP_HEIGHT if hangs_from_top else top_y)
	_cap.size = Vector2(width, CAP_HEIGHT)
	_cap.flip_v = hangs_from_top

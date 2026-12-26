class_name Background
extends Node2D
## Cielo, dos capas de edificios y el tejado (parallax). Cada capa es 16 px
## más ancha que la pantalla para que el temblor no deje huecos.

@export var config: GameConfig

@onready var _far_city: ScrollingLayer = $FarCity
@onready var _near_city: ScrollingLayer = $NearCity
@onready var _ground: ScrollingLayer = $Ground


func _ready() -> void:
	# Los edificios se apoyan sobre el suelo
	_far_city.position.y = config.ground_y - _far_city.texture.get_height()
	_near_city.position.y = config.ground_y - _near_city.texture.get_height()
	_ground.position.y = config.ground_y


func set_scrolling(enabled: bool) -> void:
	for layer: ScrollingLayer in get_children():
		layer.set_physics_process(enabled)


## El tejado va a la misma velocidad que los obstáculos.
func set_ground_speed(speed: float) -> void:
	_ground.speed = speed

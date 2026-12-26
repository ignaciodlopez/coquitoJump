class_name Obstacle
extends Node2D
## Par de obstáculos (arriba y abajo) con un hueco y una zona que da el punto.
## Cada mitad puede ser una chimenea o una antena.

const HAZARD_GROUP := &"hazard"
const SCORE_GROUP := &"score"
const SCORE_ZONE_WIDTH := 6.0
const SCORE_ZONE_CLEARANCE := 2.0
const STYLES: Array[Dictionary] = [
	{
		"body": preload("res://assets/sprites/chimney_body.png"),
		"cap": preload("res://assets/sprites/chimney_cap.png"),
	},
	{
		"body": preload("res://assets/sprites/antenna_body.png"),
		"cap": preload("res://assets/sprites/antenna_cap.png"),
	},
]

@export var config: GameConfig

var speed := 0.0
var gap_center := 0.0
var gap_size := 0.0

@onready var _top: Pipe = $TopPipe
@onready var _bottom: Pipe = $BottomPipe
@onready var _score_zone: Area2D = $ScoreZone
@onready var _score_shape: CollisionShape2D = $ScoreZone/Shape


func _physics_process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -config.obstacle_width * 2.0:
		queue_free()


## Llamar después de añadirlo al árbol.
func setup(center_y: float, size: float) -> void:
	gap_center = center_y
	gap_size = size
	var gap_top := center_y - size * 0.5
	var gap_bottom := center_y + size * 0.5
	_setup_pipe(_top, 0.0, gap_top, true)
	_setup_pipe(_bottom, gap_bottom, config.ground_y - gap_bottom, false)
	_setup_score_zone()


func _setup_pipe(pipe: Pipe, top_y: float, height: float, hangs_from_top: bool) -> void:
	var style: Dictionary = STYLES.pick_random()
	var body: Texture2D = style.body
	var cap: Texture2D = style.cap
	pipe.setup(top_y, height, config.obstacle_width, hangs_from_top, body, cap)


## La zona está pasado el obstáculo, para que el punto se sume solo cuando el
## gatito ya no puede chocar con él. Ocupa todo el alto porque ahí ya puede
## subir o bajar.
func _setup_score_zone() -> void:
	var rectangle: RectangleShape2D = _score_shape.shape
	rectangle.size = Vector2(SCORE_ZONE_WIDTH, config.ground_y)
	_score_zone.position = Vector2(
			config.obstacle_width * 0.5 + config.cat_radius * 2.0
					+ SCORE_ZONE_CLEARANCE + SCORE_ZONE_WIDTH * 0.5,
			config.ground_y * 0.5)

class_name ObstacleSpawner
extends Node2D
## Crea los obstáculos según la distancia recorrida y les aplica la dificultad.
## Sus hijos son los obstáculos en pantalla.

const OBSTACLE_SCENE: PackedScene = preload("res://scenes/obstacle.tscn")

@export var config: GameConfig

var speed := 0.0

var _gap := 0.0
var _distance := 0.0
var _running := false


func _ready() -> void:
	apply_difficulty(0)


func _physics_process(delta: float) -> void:
	if not _running:
		return
	_distance += speed * delta
	if _distance >= config.obstacle_spacing:
		_distance -= config.obstacle_spacing
		_spawn()


func start() -> void:
	_distance = config.obstacle_spacing   # el primero sale enseguida
	_running = true


## Deja todo congelado donde está (al chocar).
func stop() -> void:
	_running = false
	for obstacle: Obstacle in get_children():
		obstacle.set_physics_process(false)


func clear() -> void:
	_running = false
	for obstacle: Obstacle in get_children():
		obstacle.queue_free()
	apply_difficulty(0)


## Cambia todos a la vez, para que no varíe la distancia entre ellos.
func apply_difficulty(score: int) -> void:
	speed = config.speed_for(score)
	_gap = config.gap_for(score)
	for obstacle: Obstacle in get_children():
		obstacle.speed = speed


func _spawn() -> void:
	var lowest_center := config.ground_y - config.gap_margin - _gap * 0.5
	var highest_center := config.gap_margin + _gap * 0.5
	var obstacle: Obstacle = OBSTACLE_SCENE.instantiate()
	obstacle.position.x = get_viewport_rect().size.x + config.obstacle_width
	obstacle.speed = speed
	add_child(obstacle)
	obstacle.setup(randf_range(highest_center, lowest_center), _gap)

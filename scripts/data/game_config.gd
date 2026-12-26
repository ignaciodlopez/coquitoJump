class_name GameConfig
extends Resource
## Parámetros de juego. Se editan en data/game_config.tres desde el inspector.

@export_group("Mundo")
## Altura (y) a la que empieza el suelo.
@export var ground_y := 448.0

@export_group("Gatito")
@export var cat_start := Vector2(80.0, 220.0)
@export var cat_menu := Vector2(144.0, 168.0)
## Distancia del centro a los pies: límite contra el suelo y el techo.
@export var cat_half_height := 10.0
## Radio de la hitbox, un poco más pequeña que el dibujo.
@export var cat_radius := 9.0
@export var gravity := 900.0
## El toque sustituye la velocidad, no se suma.
@export var flap_velocity := -300.0
@export var max_fall_speed := 500.0
@export_range(-90.0, 0.0) var rotation_up_degrees := -25.0
@export_range(0.0, 90.0) var rotation_down_degrees := 70.0

@export_group("Obstáculos")
@export var scroll_speed := 110.0
## Distancia horizontal entre obstáculos.
@export var obstacle_spacing := 160.0
@export var obstacle_width := 40.0
@export var gap_size := 120.0
## Margen mínimo del hueco respecto al techo y al suelo.
@export var gap_margin := 40.0

@export_group("Dificultad")
## Cada cuántos puntos sube un nivel.
@export_range(1, 100) var points_per_level := 10
@export var speed_per_level := 5.0
@export var max_scroll_speed := 140.0
## Hueco que se resta por nivel.
@export var gap_per_level := 3.0
@export var min_gap_size := 95.0

@export_group("Medallas")
## Ordenadas de menor a mayor puntuación.
@export var medals: Array[MedalData] = []


func level_for(score: int) -> int:
	@warning_ignore("integer_division")
	return score / points_per_level


func speed_for(score: int) -> float:
	return minf(scroll_speed + level_for(score) * speed_per_level, max_scroll_speed)


func gap_for(score: int) -> float:
	return maxf(gap_size - level_for(score) * gap_per_level, min_gap_size)


## Mejor medalla conseguida con esa puntuación, o null si no llega a ninguna.
func medal_for(score: int) -> MedalData:
	var best: MedalData = null
	for medal in medals:
		if score >= medal.points:
			best = medal
	return best

class_name Cat
extends Area2D
## El gatito: gravedad, salto, rotación, animación y detección de choques.

signal died
signal scored

const FLAP_FRAMES := 4
const CRASH_FRAME := 4
const IDLE_ANIMATION_FPS := 7.0
const FLAP_ANIMATION_FPS := 16.0
const FLAP_ANIMATION_SECONDS := 0.3
const HOVER_FREQUENCY := 5.0
const HOVER_AMPLITUDE := 6.0
## Forma del dibujo justo al aletear; vuelve sola a la normal.
const FLAP_STRETCH := Vector2(0.82, 1.2)
const FLAP_STRETCH_SECONDS := 0.22
const CRASH_SPIN_SECONDS := 0.4

@export var config: GameConfig

var velocity := 0.0
## false = flotando, esperando el primer toque.
var active := false
var alive := true

var _home := Vector2.ZERO
var _hover_time := 0.0
var _animation_time := 0.0
var _boost_left := 0.0
var _stretch_tween: Tween
var _spin_tween: Tween

@onready var sprite: Sprite2D = $Sprite
@onready var _hitbox: CollisionShape2D = $Hitbox


func _ready() -> void:
	var circle: CircleShape2D = _hitbox.shape
	circle.radius = config.cat_radius
	area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	if not alive:
		return
	_boost_left = maxf(0.0, _boost_left - delta)
	_animation_time += delta * (FLAP_ANIMATION_FPS if _boost_left > 0.0 else IDLE_ANIMATION_FPS)
	sprite.frame = int(_animation_time) % FLAP_FRAMES


func _physics_process(delta: float) -> void:
	if active:
		_fall(delta)
	else:
		_hover(delta)


func reset(at: Vector2) -> void:
	_home = at
	position = at
	rotation = 0.0
	velocity = 0.0
	active = false
	alive = true
	_hover_time = 0.0
	_boost_left = 0.0
	sprite.frame = 0
	_reset_sprite_animations()
	# Es un salto de posición: sin esto se vería deslizarse hasta el sitio
	reset_physics_interpolation()


func set_skin(skin: SkinData) -> void:
	sprite.texture = skin.sheet


func start() -> void:
	active = true


func flap() -> void:
	if not alive:
		return
	velocity = config.flap_velocity
	_boost_left = FLAP_ANIMATION_SECONDS
	_play_flap_stretch()
	AudioManager.play(AudioManager.Sfx.FLAP)


func die() -> void:
	if not alive:
		return
	alive = false
	sprite.frame = CRASH_FRAME
	_play_crash_spin()
	died.emit()


func _play_flap_stretch() -> void:
	if _stretch_tween:
		_stretch_tween.kill()
	sprite.scale = FLAP_STRETCH
	_stretch_tween = _create_sprite_tween()
	_stretch_tween.tween_property(sprite, "scale", Vector2.ONE, FLAP_STRETCH_SECONDS) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Gira solo el dibujo: la rotación del nodo sigue dependiendo de la velocidad.
func _play_crash_spin() -> void:
	_reset_sprite_animations()
	_spin_tween = _create_sprite_tween()
	_spin_tween.tween_property(sprite, "rotation", TAU, CRASH_SPIN_SECONDS) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## En el paso de físicas, para que la interpolación lo suavice igual que al nodo.
func _create_sprite_tween() -> Tween:
	return create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


func _reset_sprite_animations() -> void:
	if _stretch_tween:
		_stretch_tween.kill()
	if _spin_tween:
		_spin_tween.kill()
	sprite.scale = Vector2.ONE
	sprite.rotation = 0.0


func _hover(delta: float) -> void:
	_hover_time += delta
	position.y = _home.y + sin(_hover_time * HOVER_FREQUENCY) * HOVER_AMPLITUDE


func _fall(delta: float) -> void:
	velocity = minf(velocity + config.gravity * delta, config.max_fall_speed)
	position.y += velocity * delta

	# Techo: no se puede salir por arriba
	if position.y < config.cat_half_height:
		position.y = config.cat_half_height
		velocity = maxf(velocity, 0.0)

	# Suelo: choque
	var floor_y := config.ground_y - config.cat_half_height
	if position.y >= floor_y:
		position.y = floor_y
		velocity = 0.0
		die()
		return

	var degrees := remap(velocity, config.flap_velocity, config.max_fall_speed,
			config.rotation_up_degrees, config.rotation_down_degrees)
	rotation_degrees = clampf(degrees, config.rotation_up_degrees, config.rotation_down_degrees)


func _on_area_entered(area: Area2D) -> void:
	if not alive:
		return
	if area.is_in_group(Obstacle.HAZARD_GROUP):
		die()
	elif area.is_in_group(Obstacle.SCORE_GROUP):
		scored.emit()

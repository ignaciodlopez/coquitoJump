class_name Game
extends Node2D
## Control de la partida: estados MENU -> READY -> PLAYING -> DEAD, y pausa.
## Coordina las piezas; cada una se ocupa de lo suyo.

enum State { MENU, READY, PLAYING, DEAD }

const HIT_STOP_TIME_SCALE := 0.05
const SHAKE_STRENGTH := 6.0

@export var config: GameConfig

var state := State.MENU
var score := 0

var _can_restart := false
var _last_result: RunResult

@onready var camera: ScreenShake = %Camera
@onready var background: Background = %Background
@onready var spawner: ObstacleSpawner = %Obstacles
@onready var cat: Cat = %Cat
@onready var sparkles: CPUParticles2D = %Sparkles
@onready var hud: Hud = %Hud
@onready var menu: MainMenu = %Menu
@onready var game_over: GameOverScreen = %GameOver
@onready var pause_menu: PauseMenu = %PauseMenu
@onready var _hit_stop_timer: Timer = %HitStopTimer
@onready var _results_timer: Timer = %ResultsTimer


func _ready() -> void:
	cat.died.connect(_on_cat_died)
	cat.scored.connect(_on_cat_scored)
	menu.play_pressed.connect(start_ready)
	menu.skin_changed.connect(_apply_skin)
	menu.skins_toggled.connect(func(open: bool) -> void: cat.visible = not open)
	game_over.retry_pressed.connect(start_ready)
	game_over.menu_pressed.connect(start_menu)
	pause_menu.resume_pressed.connect(resume)
	pause_menu.menu_pressed.connect(_quit_run)
	hud.pause_pressed.connect(pause)
	_hit_stop_timer.timeout.connect(func() -> void: Engine.time_scale = 1.0)
	_results_timer.timeout.connect(_show_results)
	start_menu()


func _exit_tree() -> void:
	# time_scale es global: que no se quede ralentizado si se sale a medio golpe
	Engine.time_scale = 1.0


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			pause()
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST:
			# Cerrar a media partida no pierde los puntos
			if state == State.PLAYING:
				SaveData.register_run(score)
				state = State.DEAD


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		pause()
	elif event.is_action_pressed(&"flap"):
		_on_flap_pressed(event)


func start_menu() -> void:
	_reset_world()
	state = State.MENU
	cat.reset(config.cat_menu)
	hud.set_score_visible(false)
	hud.set_message_visible(false)
	menu.open()


## Partida preparada: el gatito flota hasta el primer toque.
func start_ready() -> void:
	_reset_world()
	state = State.READY
	cat.reset(config.cat_start)
	menu.hide()
	hud.set_score_visible(true)
	hud.set_message_visible(true)


func start_playing() -> void:
	state = State.PLAYING
	spawner.start()
	cat.start()
	hud.set_message_visible(false)
	hud.set_pause_button_visible(true)


func pause() -> void:
	if state != State.PLAYING or get_tree().paused:
		return
	get_tree().paused = true
	hud.set_pause_button_visible(false)
	pause_menu.show()


func resume() -> void:
	get_tree().paused = false
	pause_menu.hide()
	hud.set_pause_button_visible(true)


## Abandonar la partida desde la pausa: los puntos cuentan igual.
func _quit_run() -> void:
	SaveData.register_run(score)
	start_menu()


func _reset_world() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	_hit_stop_timer.stop()
	_results_timer.stop()
	score = 0
	_can_restart = false
	spawner.clear()
	_apply_skin()
	cat.visible = true
	background.set_scrolling(true)
	background.set_ground_speed(spawner.speed)
	hud.set_score(score)
	hud.set_pause_button_visible(false)
	game_over.hide()
	pause_menu.hide()


func _apply_skin() -> void:
	cat.set_skin(SaveData.current_skin())


func _on_flap_pressed(event: InputEvent) -> void:
	match state:
		State.MENU:
			# En el menú solo arranca el teclado; con ratón están los botones
			if event is InputEventKey and menu.is_on_main_screen():
				start_ready()
		State.READY:
			start_playing()
			cat.flap()
		State.PLAYING:
			cat.flap()
		State.DEAD:
			if _can_restart:
				start_ready()


func _on_cat_scored() -> void:
	if state != State.PLAYING:
		return
	score += 1
	spawner.apply_difficulty(score)
	background.set_ground_speed(spawner.speed)
	hud.set_score(score)
	hud.bounce_score()
	AudioManager.play(AudioManager.Sfx.POINT)
	sparkles.position = cat.position
	sparkles.restart()


func _on_cat_died() -> void:
	if state != State.PLAYING:
		return
	state = State.DEAD
	spawner.stop()
	background.set_scrolling(false)
	hud.set_pause_button_visible(false)
	_last_result = SaveData.register_run(score)

	# Golpe: destello, temblor y una pausa muy corta
	AudioManager.play(AudioManager.Sfx.HIT)
	camera.shake(SHAKE_STRENGTH)
	hud.flash()
	Engine.time_scale = HIT_STOP_TIME_SCALE
	_hit_stop_timer.start()
	_results_timer.start()


func _show_results() -> void:
	hud.set_score_visible(false)
	game_over.open(score, _last_result, config.medal_for(score), config.medals[0])
	var celebrate := _last_result.new_record or not _last_result.unlocked_skins.is_empty()
	AudioManager.play(AudioManager.Sfx.UNLOCK if celebrate else AudioManager.Sfx.GAME_OVER)
	_can_restart = true

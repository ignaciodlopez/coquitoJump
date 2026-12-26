# Prueba automática del juego (no toca tu partida guardada).
#   Godot_console.exe --headless --fixed-fps 60 --path . --script tools/test_game.gd
extends SceneTree

const TEST_SAVE := "user://test_save.cfg"
const GOAL := 55

var fails := 0
# Los autoload no se pueden nombrar desde un script lanzado con --script,
# así que aquí se accede a ellos y a las escenas sin tipo.
var save: Node
var audio: Node
var game: Node


func check(ok: bool, text: String) -> void:
	print(("OK    " if ok else "FALLO ") + text)
	if not ok:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame
		await process_frame


func button(text: String) -> Button:
	for node: Node in game.find_children("*", "Button", true, false):
		var candidate := node as Button
		if candidate.text == text and candidate.is_visible_in_tree():
			return candidate
	return null


func press(text: String) -> void:
	var target := button(text)
	check(target != null, "existe el botón \"%s\"" % text)
	if target:
		target.pressed.emit()


## Centro (x) y tamaño (y) del hueco, medidos sobre las hitboxes reales.
@warning_ignore_start("unsafe_property_access", "unsafe_method_access", "unsafe_call_argument")
func gap_of(obstacle: Node) -> Vector2:
	var top: CollisionShape2D = obstacle.get_node("TopPipe/Shape")
	var bottom: CollisionShape2D = obstacle.get_node("BottomPipe/Shape")
	var top_end: float = top.position.y + (top.shape as RectangleShape2D).size.y * 0.5
	var bottom_start: float = bottom.position.y - (bottom.shape as RectangleShape2D).size.y * 0.5
	return Vector2((top_end + bottom_start) * 0.5, bottom_start - top_end)


func bot() -> void:
	var cat: Node2D = game.cat
	var target := 224.0
	for obstacle: Node2D in game.spawner.get_children():
		if obstacle.position.x + 20.0 > cat.position.x - 11.0:
			target = gap_of(obstacle).x
			break
	var climbing := cat.position.y > target + 45.0
	if cat.position.y > target + 18.0 and game.cat.velocity > (-120.0 if climbing else 0.0):
		game.cat.flap()


func _initialize() -> void:
	run()


func run() -> void:
	await process_frame
	save = root.get_node("SaveData")
	audio = root.get_node("AudioManager")
	save.path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	save.load_data()

	game = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await frames(5)
	check(game.state == game.State.MENU and game.menu.visible, "arranca en el menú")

	await test_menu()
	await test_pause()
	await test_cat_animations()
	await test_bot_run()
	await test_death_and_results()
	await test_quitting_keeps_points()
	test_difficulty()
	test_save_data()

	audio.stop_all()
	game.free()
	await frames(2)
	DirAccess.remove_absolute(TEST_SAVE)
	DirAccess.remove_absolute(TEST_SAVE + ".bak")
	print("FALLOS: %d" % fails)
	quit(1 if fails else 0)


func test_menu() -> void:
	press("Coquitos")
	await frames(2)
	check(not game.cat.visible, "el selector oculta el gatito del fondo")
	await key(KEY_SPACE)
	check(game.state == game.State.MENU, "espacio no empieza partida desde el selector")
	press(">")
	check(save.skin == 0, "no se puede elegir un gatito bloqueado")
	press("Listo")

	var sfx_bus := AudioServer.get_bus_index("SFX")
	check(sfx_bus >= 0 and AudioServer.get_bus_index("Music") >= 0, "existen los buses de audio")
	press("Música: sí")
	press("Sonidos: sí")
	check(not save.music_on and not save.sfx_on, "se pueden apagar música y sonidos")
	check(AudioServer.is_bus_mute(sfx_bus), "apagar sonidos silencia su bus")
	press("Música: no")
	press("Sonidos: no")
	check(not AudioServer.is_bus_mute(sfx_bus), "al encenderlos vuelve a sonar")

	await key(KEY_SPACE)
	check(game.state == game.State.READY, "espacio empieza desde el menú")
	await key(KEY_SPACE)
	check(game.state == game.State.PLAYING, "el primer toque echa a volar")


func test_pause() -> void:
	await key(KEY_ESCAPE)
	check(paused and game.pause_menu.visible, "Esc pausa")
	var y: float = game.cat.position.y
	await frames(20)
	check(game.cat.position.y == y, "en pausa no se mueve nada")
	await key(KEY_ESCAPE)
	check(not paused and not game.pause_menu.visible, "Esc reanuda")
	await key(KEY_P)
	check(paused, "P también pausa")
	press("Continuar")
	check(not paused, "Continuar reanuda")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(paused, "se pausa al perder el foco")
	press("Menú")
	await frames(2)
	check(game.state == game.State.MENU and not paused, "se puede salir al menú desde la pausa")


func test_cat_animations() -> void:
	game.start_ready()
	game.start_playing()
	game.cat.flap()
	var sprite: Sprite2D = game.cat.sprite
	check(sprite.scale.y > 1.0 and sprite.scale.x < 1.0, "el gatito se estira al aletear")
	check(game.sparkles.local_coords and not game.sparkles.is_physics_interpolated(),
			"las estrellas salen junto al gatito")
	await frames(30)
	check(sprite.scale.is_equal_approx(Vector2.ONE), "y recupera su forma")
	game.cat.die()
	await frames(8)
	check(sprite.rotation > 0.0, "da una voltereta al chocar")
	game.start_ready()
	check(sprite.rotation == 0.0 and sprite.scale == Vector2.ONE, "al reintentar empieza derecho")
	game.start_menu()


func test_bot_run() -> void:
	var best := 0
	for attempt in 60:
		game.start_ready()
		await physics_frame
		seed(attempt)
		game.start_playing()
		game.cat.flap()
		var steps := 0
		var early := 0
		var last := 0
		while game.score < GOAL and game.cat.alive and steps < 60 * 120:
			await physics_frame
			steps += 1
			bot()
			if attempt == 0 and steps == 1:
				check_first_obstacle()
			if game.score != last:
				last = game.score
				for obstacle: Node2D in game.spawner.get_children():
					var cat_left: float = game.cat.position.x - 9.0
					if obstacle.position.x + 20.0 >= cat_left and obstacle.position.x - 20.0 <= cat_left:
						early += 1
		if early > 0:
			check(false, "partida %d: puntuó antes de librar el obstáculo" % attempt)
		best = maxi(best, game.score)
		if game.score >= GOAL:
			break
		if not game.cat.alive:
			await frames(60)
	print("      mejor partida del bot: %d" % best)
	check(best >= GOAL, "se puede llegar a %d puntos" % GOAL)


func check_first_obstacle() -> void:
	var first: Node2D = game.spawner.get_child(game.spawner.get_child_count() - 1)
	check(absf(first.position.x - 328.0) < 3.0, "el obstáculo nace fuera de la pantalla")
	check(is_equal_approx(gap_of(first).y, 120.0), "el primer hueco mide 120 px")
	var top: CollisionShape2D = first.get_node("TopPipe/Shape")
	var bottom: CollisionShape2D = first.get_node("BottomPipe/Shape")
	check(top.shape != bottom.shape, "cada tramo tiene su propia hitbox")


func test_death_and_results() -> void:
	var total_before: int = save.total_points
	var final_score: int = game.score
	var record_before: int = save.record
	game.cat.die()
	await frames(2)
	check(game.state == game.State.DEAD, "morir termina la partida")
	check(save.total_points == total_before + final_score, "los puntos se acumulan")
	check(save.record == maxi(record_before, final_score), "el récord se actualiza")
	await key(KEY_SPACE)
	check(game.state == game.State.DEAD, "no se reinicia al instante")
	await frames(60)
	check(game.game_over.visible, "aparece el resultado")
	check(Engine.time_scale == 1.0, "el hit-stop deja el tiempo normal")
	var medal := game.game_over.medal_icon.texture as AtlasTexture
	check(game.game_over.medal_icon.visible and medal.region.position.x == 48.0, "medalla de oro")
	await key(KEY_SPACE)
	check(game.state == game.State.READY and not game.game_over.visible, "espacio reintenta")

	check(save.is_unlocked(1), "se desbloquea un gatito (%d puntos en total)" % save.total_points)
	game.start_menu()
	press("Coquitos")
	press(">")
	press("Listo")
	var texture: Texture2D = game.cat.sprite.texture
	check(save.skin == 1 and texture.resource_path.ends_with("cat_1.png"), "se aplica el gatito elegido")

	var config := ConfigFile.new()
	config.load(TEST_SAVE)
	check(config.get_value("game", "skin") == 1 and config.get_value("game", "record") == save.record,
			"todo queda guardado")


func test_quitting_keeps_points() -> void:
	game.start_ready()
	game.start_playing()
	game.score = 3
	var total: int = save.total_points
	game.pause()
	press("Menú")
	check(save.total_points == total + 3, "salir desde la pausa conserva los puntos")

	game.start_ready()
	game.start_playing()
	game.score = 2
	total = save.total_points
	game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(save.total_points == total + 2, "cerrar el juego apunta los puntos una sola vez")
	game.start_menu()


func test_difficulty() -> void:
	var config: Resource = game.config
	check(config.speed_for(0) == 110.0 and config.gap_for(0) == 120.0, "dificultad inicial")
	check(config.speed_for(10) == 115.0 and config.gap_for(10) == 117.0, "sube cada 10 puntos")
	check(config.speed_for(999) == 140.0 and config.gap_for(999) == 95.0, "tiene un tope")
	check(config.medal_for(9) == null and config.medal_for(25).display_name == "Plata", "medallas")


func test_save_data() -> void:
	var record: int = save.record
	save.record = 0
	save.load_data()
	check(save.record == record and save.skin == 1, "se recupera al volver a cargar")
	check(not FileAccess.file_exists(TEST_SAVE + ".tmp"), "no quedan archivos temporales")

	var config := ConfigFile.new()
	config.set_value("game", "record", "no es un número")
	config.set_value("game", "skin", 99)
	config.set_value("options", "music", 7)
	config.save(TEST_SAVE)
	save.load_data()
	check(save.record == 0 and save.skin == 0 and save.music_on, "tolera valores inválidos")

	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string("[game\nrecord=((( basura")
	file.close()
	print("      (el error de lectura que sigue es el esperado)")
	save.load_data()
	check(save.record == 0, "un archivo dañado no rompe el juego")
	check(FileAccess.file_exists(TEST_SAVE + ".bak"), "se conserva una copia del archivo dañado")

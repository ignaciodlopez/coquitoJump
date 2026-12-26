extends Node
## Autoload "SaveData": récord, puntos acumulados, aspecto elegido y opciones.
## Es el único que escribe en disco: el resto del juego usa sus métodos.

signal settings_changed

const SKINS: SkinCatalog = preload("res://data/skin_catalog.tres")
const DEFAULT_PATH := "user://save.cfg"

## Se puede cambiar para probar sin tocar la partida real.
var path := DEFAULT_PATH

var record := 0
var total_points := 0
var skin := 0
var music_on := true
var sfx_on := true


func _ready() -> void:
	load_data()


func load_data() -> void:
	var config := ConfigFile.new()
	var error := config.load(path)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		_backup_damaged_file(error)
		config.clear()
	record = maxi(0, _read_int(config, "game", "record", 0))
	total_points = maxi(record, _read_int(config, "game", "total_points", record))
	skin = _read_int(config, "game", "skin", 0)
	music_on = _read_bool(config, "options", "music", true)
	sfx_on = _read_bool(config, "options", "sfx", true)
	if not is_unlocked(skin):
		skin = 0
	settings_changed.emit()


## Escribe primero en un archivo temporal y luego lo renombra, para que un
## cierre a medias no deje la partida incompleta.
func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "record", record)
	config.set_value("game", "total_points", total_points)
	config.set_value("game", "skin", skin)
	config.set_value("options", "music", music_on)
	config.set_value("options", "sfx", sfx_on)
	var temp_path := path + ".tmp"
	var error := config.save(temp_path)
	if error == OK:
		error = DirAccess.rename_absolute(temp_path, path)
	if error != OK:
		push_warning("No se pudo guardar la partida: %s" % error_string(error))


func is_unlocked(index: int) -> bool:
	return SKINS.is_unlocked(index, total_points)


func current_skin() -> SkinData:
	return SKINS.get_skin(skin)


## Elige y guarda un aspecto. Devuelve false si está bloqueado.
func select_skin(index: int) -> bool:
	if not is_unlocked(index):
		return false
	skin = index
	save_data()
	return true


func set_music_enabled(enabled: bool) -> void:
	music_on = enabled
	save_data()
	settings_changed.emit()


func set_sfx_enabled(enabled: bool) -> void:
	sfx_on = enabled
	save_data()
	settings_changed.emit()


## Apunta el resultado de una partida y guarda.
func register_run(score: int) -> RunResult:
	var result := RunResult.new()
	result.new_record = score > record
	result.unlocked_skins = SKINS.unlocked_between(total_points, total_points + score)
	record = maxi(record, score)
	total_points += score
	save_data()
	return result


func _backup_damaged_file(error: Error) -> void:
	var backup_path := path + ".bak"
	DirAccess.copy_absolute(path, backup_path)
	push_warning("Partida ilegible (%s). Copia guardada en %s" % [error_string(error), backup_path])


func _read_int(config: ConfigFile, section: String, key: String, fallback: int) -> int:
	var value: Variant = config.get_value(section, key, fallback)
	if value is int or value is float:
		var number: int = value
		return number
	return fallback


func _read_bool(config: ConfigFile, section: String, key: String, fallback: bool) -> bool:
	var value: Variant = config.get_value(section, key, fallback)
	if value is bool:
		var flag: bool = value
		return flag
	return fallback

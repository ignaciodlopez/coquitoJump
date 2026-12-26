class_name SkinCatalog
extends Resource
## Lista de aspectos. El índice es lo que se guarda en la partida,
## así que los nuevos se añaden al final.

@export var skins: Array[SkinData] = []


func size() -> int:
	return skins.size()


func get_skin(index: int) -> SkinData:
	return skins[index]


func is_unlocked(index: int, total_points: int) -> bool:
	return index >= 0 and index < skins.size() and total_points >= skins[index].cost


## Nombres de los aspectos que se desbloquean al pasar de un total a otro.
func unlocked_between(previous_total: int, new_total: int) -> Array[String]:
	var names: Array[String] = []
	for skin in skins:
		if skin.cost > previous_total and skin.cost <= new_total:
			names.append(skin.display_name)
	return names

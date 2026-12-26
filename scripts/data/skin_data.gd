class_name SkinData
extends Resource
## Un aspecto de Coquito.

const FRAME_SIZE := Vector2(32.0, 32.0)

@export var display_name := ""
## Puntos acumulados entre todas las partidas para desbloquearlo.
@export var cost := 0
## Tira de fotogramas: cuatro de aleteo y uno de choque.
@export var sheet: Texture2D


## Primer fotograma, para enseñarlo en el selector.
func make_preview() -> AtlasTexture:
	var preview := AtlasTexture.new()
	preview.atlas = sheet
	preview.region = Rect2(Vector2.ZERO, FRAME_SIZE)
	return preview

class_name WarehouseLevel
extends GameLevel

## Level 1: the warehouse district outside the prison. The player starts unarmed
## in the start alley; the only placed weapon is a katana in the unguarded
## storeroom just south of the start. Eight policemen hold the loading yard,
## warehouse, office and back lot, and the exit is on the back lot's east wall.
## Route: start alley -> storeroom (katana) -> loading yard -> warehouse
## (office to the north) -> back lot -> exit. The start alley also opens
## straight into the loading yard.

const EXIT_THRESHOLD := Rect2(1700, 450, 100, 100)

## Level 2's tile sheet; the tile origins below match assets/tilesets/level_2.tres.
const TILE_SHEET := preload("res://assets/tilesets/Modern Russian TileSet2.png")
const TILE_SIZE := Vector2i(32, 32)
const CONCRETE_TILE := Vector2i(109, 68)
const LIGHT_CONCRETE_TILE := Vector2i(34, 66)
const OFFICE_TILE := Vector2i(25, 137)
const WALL_TILE := Vector2i(550, 58)

## Outdoor areas are dark concrete, the buildings light concrete, the office tiled.
const FLOOR_TILES: Dictionary = {
	&"start_alley": CONCRETE_TILE,
	&"storeroom": LIGHT_CONCRETE_TILE,
	&"loading_yard": CONCRETE_TILE,
	&"warehouse": LIGHT_CONCRETE_TILE,
	&"office": OFFICE_TILE,
	&"back_lot": CONCRETE_TILE,
}

const AREA_RECTS: Dictionary = {
	&"start_alley": Rect2(100.0, 400.0, 300.0, 200.0),
	&"storeroom": Rect2(100.0, 600.0, 300.0, 250.0),
	&"loading_yard": Rect2(400.0, 250.0, 500.0, 500.0),
	&"warehouse": Rect2(900.0, 250.0, 500.0, 500.0),
	&"office": Rect2(900.0, 50.0, 300.0, 200.0),
	&"back_lot": Rect2(1400.0, 250.0, 300.0, 500.0),
}

const WALLS: Array[Dictionary] = [
	{"name": "OfficeTop", "rect": Rect2(900.0, 40.0, 300.0, 20.0)},
	{"name": "OfficeLeft", "rect": Rect2(890.0, 50.0, 20.0, 200.0)},
	{"name": "OfficeRight", "rect": Rect2(1190.0, 50.0, 20.0, 200.0)},
	{"name": "OfficeBottomLeft", "rect": Rect2(900.0, 240.0, 100.0, 20.0)},
	{"name": "OfficeBottomRight", "rect": Rect2(1100.0, 240.0, 100.0, 20.0)},
	{"name": "WarehouseTopRight", "rect": Rect2(1200.0, 240.0, 200.0, 20.0)},
	{"name": "LoadingYardTop", "rect": Rect2(400.0, 240.0, 500.0, 20.0)},
	{"name": "BackLotTop", "rect": Rect2(1400.0, 240.0, 300.0, 20.0)},
	{"name": "LoadingYardLeftUpper", "rect": Rect2(390.0, 250.0, 20.0, 200.0)},
	{"name": "LoadingYardLeftMiddle", "rect": Rect2(390.0, 550.0, 20.0, 100.0)},
	{"name": "StoreroomRightLower", "rect": Rect2(390.0, 750.0, 20.0, 100.0)},
	{"name": "StartAlleyTop", "rect": Rect2(100.0, 390.0, 300.0, 20.0)},
	{"name": "WestWall", "rect": Rect2(90.0, 400.0, 20.0, 450.0)},
	{"name": "StartAlleyBottomLeft", "rect": Rect2(100.0, 590.0, 100.0, 20.0)},
	{"name": "StartAlleyBottomRight", "rect": Rect2(300.0, 590.0, 100.0, 20.0)},
	{"name": "StoreroomBottom", "rect": Rect2(100.0, 840.0, 300.0, 20.0)},
	{"name": "LoadingYardBottom", "rect": Rect2(400.0, 740.0, 500.0, 20.0)},
	{"name": "WarehouseLeftTop", "rect": Rect2(890.0, 250.0, 20.0, 50.0)},
	{"name": "WarehouseLeftMiddle", "rect": Rect2(890.0, 400.0, 20.0, 200.0)},
	{"name": "WarehouseLeftBottom", "rect": Rect2(890.0, 700.0, 20.0, 50.0)},
	{"name": "WarehouseBottom", "rect": Rect2(900.0, 740.0, 500.0, 20.0)},
	{"name": "WarehouseRightUpper", "rect": Rect2(1390.0, 250.0, 20.0, 200.0)},
	{"name": "WarehouseRightLower", "rect": Rect2(1390.0, 550.0, 20.0, 200.0)},
	{"name": "BackLotBottom", "rect": Rect2(1400.0, 740.0, 300.0, 20.0)},
	{"name": "BackLotRightUpper", "rect": Rect2(1690.0, 250.0, 20.0, 200.0)},
	{"name": "BackLotRightLower", "rect": Rect2(1690.0, 550.0, 20.0, 200.0)},
]

## Each door also links the two areas it joins for police navigation.
const DOORS: Array[Dictionary] = [
	{"position": Vector2(400.0, 500.0), "rotation": 0.0, "connects": [&"start_alley", &"loading_yard"]},
	{"position": Vector2(250.0, 600.0), "rotation": 90.0, "connects": [&"start_alley", &"storeroom"]},
	{"position": Vector2(400.0, 700.0), "rotation": 0.0, "connects": [&"storeroom", &"loading_yard"]},
	{"position": Vector2(900.0, 350.0), "rotation": 0.0, "connects": [&"loading_yard", &"warehouse"]},
	{"position": Vector2(900.0, 650.0), "rotation": 0.0, "connects": [&"loading_yard", &"warehouse"]},
	{"position": Vector2(1050.0, 250.0), "rotation": 90.0, "connects": [&"office", &"warehouse"]},
	{"position": Vector2(1400.0, 500.0), "rotation": 0.0, "connects": [&"warehouse", &"back_lot"]},
]

## Eight katana policemen: they must close to melee reach, and one swing
## kills the player. The start alley and the storeroom stay empty so the
## player can reach the katana unseen.
const POLICE_POSTS: Array[Dictionary] = [
	{"name": "YardPolice1", "position": Vector2(600.0, 330.0), "weapon": "katana", "facing": 180.0},
	{"name": "YardPolice2", "position": Vector2(780.0, 640.0), "weapon": "katana", "facing": -90.0},
	{"name": "WarehousePolice1", "position": Vector2(1000.0, 480.0), "weapon": "katana", "facing": 90.0},
	{"name": "WarehousePolice2", "position": Vector2(1250.0, 340.0), "weapon": "katana", "facing": 180.0},
	{"name": "WarehousePolice3", "position": Vector2(1300.0, 660.0), "weapon": "katana", "facing": -90.0},
	{"name": "OfficePolice", "position": Vector2(1100.0, 120.0), "weapon": "katana", "facing": 180.0},
	{"name": "BackLotPolice1", "position": Vector2(1550.0, 340.0), "weapon": "katana", "facing": 180.0},
	{"name": "BackLotPolice2", "position": Vector2(1600.0, 660.0), "weapon": "katana", "facing": -90.0},
]

var _tile_textures: Dictionary = {}


func _world_name() -> String:
	return "Warehouse"


func _area_rects() -> Dictionary:
	return AREA_RECTS


func _walls() -> Array[Dictionary]:
	return WALLS


func _doors() -> Array[Dictionary]:
	return DOORS


func _police_posts() -> Array[Dictionary]:
	return POLICE_POSTS


func _player_spawn() -> Vector2:
	return Vector2(175.0, 500.0)


func _exit_gate_rect() -> Rect2:
	return Rect2(1690.0, 450.0, 20.0, 100.0)


func _exit_threshold() -> Rect2:
	return EXIT_THRESHOLD


func _exit_status_position() -> Vector2:
	return Vector2(1580.0, 560.0)


func _floor_texture(area_id: StringName) -> Texture2D:
	return _tile_texture(FLOOR_TILES[area_id])


func _wall_texture() -> Texture2D:
	return _tile_texture(WALL_TILE)


## Cuts one tile out of the sheet so it can repeat on its own.
func _tile_texture(tile_origin: Vector2i) -> Texture2D:
	if not _tile_textures.has(tile_origin):
		var tile := TILE_SHEET.get_image().get_region(Rect2i(tile_origin, TILE_SIZE))
		_tile_textures[tile_origin] = ImageTexture.create_from_image(tile)
	return _tile_textures[tile_origin]

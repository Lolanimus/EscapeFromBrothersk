class_name FerryTerminalLevel
extends GameLevel

## Level 3: a branching ferry terminal with an early shotgun at arrivals.

## The inside edge of the continuous outer wall rectangle.
const PLAYABLE_BOUNDS := Rect2(80, 100, 1540, 700)
const EXIT_THRESHOLD := Rect2(1535, 450, 60, 100)
const AREA_RECTS: Dictionary = {
	&"arrival_concourse": Rect2(100, 300, 280, 420),
	&"ticket_hall": Rect2(380, 250, 400, 470),
	&"vehicle_ramp": Rect2(780, 480, 380, 240),
	&"customs": Rect2(780, 160, 380, 320),
	&"dockside_exit": Rect2(1160, 250, 440, 470),
}

## The terminal halls are tiled, the vehicle ramp and dockside concrete.
const FLOOR_TILES: Dictionary = {
	&"arrival_concourse": LIGHT_FLOOR_TILE,
	&"ticket_hall": DARK_FLOOR_TILE,
	&"vehicle_ramp": CONCRETE_TILE,
	&"customs": LIGHT_FLOOR_TILE,
	&"dockside_exit": LIGHT_CONCRETE_TILE,
}

const DOORS: Array[Dictionary] = [
	{"position": Vector2(380, 510), "rotation": 0.0, "connects": [&"arrival_concourse", &"ticket_hall"]},
	{"position": Vector2(780, 600), "rotation": 0.0, "connects": [&"ticket_hall", &"vehicle_ramp"]},
	{"position": Vector2(780, 390), "rotation": 0.0, "connects": [&"ticket_hall", &"customs"]},
	{"position": Vector2(1160, 600), "rotation": 0.0, "connects": [&"vehicle_ramp", &"dockside_exit"]},
	{"position": Vector2(1160, 390), "rotation": 0.0, "connects": [&"customs", &"dockside_exit"]},
]

const WALLS: Array[Dictionary] = [
	# One continuous rectangle. The segment ends meet exactly at every corner.
	{"name": "WorldNorthBoundary", "rect": Rect2(60, 80, 1580, 20)},
	{"name": "WorldSouthBoundary", "rect": Rect2(60, 800, 1580, 20)},
	{"name": "WorldWestBoundary", "rect": Rect2(60, 100, 20, 700)},
	{"name": "WorldEastBoundary", "rect": Rect2(1620, 100, 20, 700)},
	{"name": "ArrivalNorth", "rect": Rect2(100, 290, 280, 20)},
	{"name": "ArrivalSouth", "rect": Rect2(100, 710, 280, 20)},
	{"name": "ArrivalWest", "rect": Rect2(90, 300, 20, 420)},
	{"name": "ArrivalEastUpper", "rect": Rect2(370, 300, 20, 160)},
	{"name": "ArrivalEastLower", "rect": Rect2(370, 560, 20, 160)},
	{"name": "TicketNorth", "rect": Rect2(380, 240, 400, 20)},
	{"name": "TicketSouth", "rect": Rect2(380, 710, 400, 20)},
	{"name": "TicketWestUpper", "rect": Rect2(370, 250, 20, 210)},
	{"name": "TicketWestLower", "rect": Rect2(370, 560, 20, 160)},
	{"name": "TicketEastUpper", "rect": Rect2(770, 250, 20, 90)},
	{"name": "TicketEastMiddle", "rect": Rect2(770, 440, 20, 110)},
	{"name": "TicketEastLower", "rect": Rect2(770, 650, 20, 70)},
	{"name": "CustomsNorth", "rect": Rect2(780, 150, 380, 20)},
	{"name": "CustomsWestUpper", "rect": Rect2(770, 160, 20, 180)},
	{"name": "CustomsWestLower", "rect": Rect2(770, 440, 20, 40)},
	{"name": "CustomsEastUpper", "rect": Rect2(1150, 160, 20, 180)},
	{"name": "CustomsEastLower", "rect": Rect2(1150, 440, 20, 40)},
	{"name": "CustomsSouth", "rect": Rect2(780, 470, 380, 20)},
	{"name": "RampWestUpper", "rect": Rect2(770, 480, 20, 70)},
	{"name": "RampWestLower", "rect": Rect2(770, 650, 20, 70)},
	{"name": "RampEastUpper", "rect": Rect2(1150, 480, 20, 70)},
	{"name": "RampEastLower", "rect": Rect2(1150, 650, 20, 70)},
	{"name": "RampSouth", "rect": Rect2(780, 710, 380, 20)},
	{"name": "DockNorth", "rect": Rect2(1160, 240, 440, 20)},
	{"name": "DockSouth", "rect": Rect2(1160, 710, 440, 20)},
	{"name": "DockEast", "rect": Rect2(1600, 250, 20, 470)},
	{"name": "DockWestUpper", "rect": Rect2(1150, 250, 20, 90)},
	{"name": "DockWestMiddle", "rect": Rect2(1150, 440, 20, 110)},
	{"name": "DockWestLower", "rect": Rect2(1150, 650, 20, 70)},
	# The shared exit gate fills the only gap in this internal dock partition.
	{"name": "DockGateUpper", "rect": Rect2(1510, 260, 20, 190)},
	{"name": "DockGateLower", "rect": Rect2(1510, 550, 20, 160)},
]

const POLICE_POSTS: Array[Dictionary] = [
	{"name": "TicketPolice1", "position": Vector2(510, 350), "weapon": "shotgun", "facing": 180.0},
	{"name": "TicketPolice2", "position": Vector2(640, 650), "weapon": "shotgun", "facing": -90.0},
	{"name": "RampPolice1", "position": Vector2(900, 550), "weapon": "shotgun", "facing": 180.0},
	{"name": "RampPolice2", "position": Vector2(1060, 570), "weapon": "shotgun", "facing": -90.0},
	{"name": "RampPolice3", "position": Vector2(950, 680), "weapon": "shotgun", "facing": 0.0},
	{"name": "CustomsPolice1", "position": Vector2(900, 220), "weapon": "shotgun", "facing": 90.0},
	{"name": "CustomsPolice2", "position": Vector2(1060, 320), "weapon": "shotgun", "facing": 180.0},
	{"name": "CustomsPolice3", "position": Vector2(920, 430), "weapon": "shotgun", "facing": -90.0},
	{"name": "DockPolice1", "position": Vector2(1300, 350), "weapon": "shotgun", "facing": 180.0},
	{"name": "DockPolice2", "position": Vector2(1380, 650), "weapon": "shotgun", "facing": -90.0},
]


func _world_name() -> String:
	return "FerryTerminal"


func _area_rects() -> Dictionary:
	return AREA_RECTS


func _walls() -> Array[Dictionary]:
	return WALLS


func _doors() -> Array[Dictionary]:
	return DOORS


func _police_posts() -> Array[Dictionary]:
	return POLICE_POSTS


func _player_spawn() -> Vector2:
	return Vector2(150, 500)


func _exit_gate_rect() -> Rect2:
	return Rect2(1510, 450, 20, 100)


func _exit_threshold() -> Rect2:
	return EXIT_THRESHOLD


func _exit_status_position() -> Vector2:
	return Vector2(1420, 660)


func _floor_texture(area_id: StringName) -> Texture2D:
	return _tile_texture(FLOOR_TILES[area_id])


func _wall_texture() -> Texture2D:
	return _tile_texture(WALL_TILE)

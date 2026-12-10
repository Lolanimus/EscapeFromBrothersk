class_name PrisonLevel
extends GameLevel

## The demo prison. Geometry is documented in intent/demo-level/layout.md.

const EXIT_THRESHOLD := Rect2(1650, 825, 100, 100)

const AREA_RECTS: Dictionary = {
	&"starting_cell": Rect2(100.0, 100.0, 250.0, 250.0),
	&"cell_block": Rect2(350.0, 100.0, 500.0, 500.0),
	&"guard_office": Rect2(850.0, 100.0, 400.0, 300.0),
	&"storage": Rect2(1250.0, 100.0, 400.0, 300.0),
	&"central_corridor": Rect2(850.0, 400.0, 800.0, 200.0),
	&"exercise_yard": Rect2(850.0, 600.0, 600.0, 500.0),
	&"exit": Rect2(1450.0, 600.0, 200.0, 500.0),
	&"alternate_passage": Rect2(350.0, 600.0, 500.0, 200.0),
}

const ROOM_IDS: Array[StringName] = [
	&"starting_cell",
	&"cell_block",
	&"guard_office",
	&"storage",
	&"central_corridor",
	&"exercise_yard",
	&"exit",
]

const WALLS: Array[Dictionary] = [
	{"name": "StartingCellTop", "rect": Rect2(100.0, 90.0, 250.0, 20.0)},
	{"name": "StartingCellLeft", "rect": Rect2(90.0, 100.0, 20.0, 250.0)},
	{"name": "StartingCellBottom", "rect": Rect2(100.0, 340.0, 250.0, 20.0)},
	{"name": "StartingCellRightUpper", "rect": Rect2(340.0, 100.0, 20.0, 75.0)},
	{"name": "StartingCellRightLower", "rect": Rect2(340.0, 275.0, 20.0, 75.0)},
	{"name": "CellBlockTop", "rect": Rect2(350.0, 90.0, 500.0, 20.0)},
	{"name": "CellBlockRightUpper", "rect": Rect2(840.0, 100.0, 20.0, 75.0)},
	{"name": "CellBlockRightMiddle", "rect": Rect2(840.0, 275.0, 20.0, 150.0)},
	{"name": "CellBlockRightLower", "rect": Rect2(840.0, 525.0, 20.0, 75.0)},
	{"name": "CellBlockBottomLeft", "rect": Rect2(350.0, 590.0, 200.0, 20.0)},
	{"name": "CellBlockBottomRight", "rect": Rect2(650.0, 590.0, 200.0, 20.0)},
	{"name": "GuardOfficeTop", "rect": Rect2(850.0, 90.0, 400.0, 20.0)},
	{"name": "GuardOfficeRightUpper", "rect": Rect2(1240.0, 100.0, 20.0, 75.0)},
	{"name": "GuardOfficeRightLower", "rect": Rect2(1240.0, 275.0, 20.0, 125.0)},
	{"name": "GuardOfficeBottomLeft", "rect": Rect2(850.0, 390.0, 175.0, 20.0)},
	{"name": "GuardOfficeBottomRight", "rect": Rect2(1125.0, 390.0, 125.0, 20.0)},
	{"name": "StorageTop", "rect": Rect2(1250.0, 90.0, 400.0, 20.0)},
	{"name": "StorageRight", "rect": Rect2(1640.0, 100.0, 20.0, 300.0)},
	{"name": "StorageBottomLeft", "rect": Rect2(1250.0, 390.0, 200.0, 20.0)},
	{"name": "StorageBottomRight", "rect": Rect2(1550.0, 390.0, 100.0, 20.0)},
	{"name": "CentralCorridorRight", "rect": Rect2(1640.0, 400.0, 20.0, 200.0)},
	{"name": "CentralCorridorBottomLeft", "rect": Rect2(850.0, 590.0, 200.0, 20.0)},
	{"name": "CentralCorridorBottomMiddle", "rect": Rect2(1150.0, 590.0, 370.0, 20.0)},
	{"name": "CentralCorridorBottomRight", "rect": Rect2(1600.0, 590.0, 50.0, 20.0)},
	{"name": "ExerciseYardLeftUpper", "rect": Rect2(840.0, 600.0, 20.0, 75.0)},
	{"name": "ExerciseYardLeftLower", "rect": Rect2(840.0, 775.0, 20.0, 325.0)},
	{"name": "ExerciseYardRightUpper", "rect": Rect2(1440.0, 600.0, 20.0, 200.0)},
	{"name": "ExerciseYardRightLower", "rect": Rect2(1440.0, 900.0, 20.0, 200.0)},
	{"name": "ExerciseYardBottom", "rect": Rect2(850.0, 1090.0, 600.0, 20.0)},
	{"name": "ExitRightUpper", "rect": Rect2(1640.0, 600.0, 20.0, 225.0)},
	{"name": "ExitRightLower", "rect": Rect2(1640.0, 925.0, 20.0, 175.0)},
	{"name": "ExitBottom", "rect": Rect2(1450.0, 1090.0, 200.0, 20.0)},
	{"name": "AlternatePassageLeft", "rect": Rect2(340.0, 600.0, 20.0, 200.0)},
	{"name": "AlternatePassageBottom", "rect": Rect2(350.0, 790.0, 500.0, 20.0)},
]

## Each door also links the two areas it joins for police navigation.
const DOORS: Array[Dictionary] = [
	{"position": Vector2(350.0, 225.0), "rotation": 0.0, "connects": [&"starting_cell", &"cell_block"]},
	{"position": Vector2(850.0, 225.0), "rotation": 0.0, "connects": [&"cell_block", &"guard_office"]},
	{"position": Vector2(1250.0, 225.0), "rotation": 0.0, "connects": [&"guard_office", &"storage"]},
	{"position": Vector2(1075.0, 400.0), "rotation": 90.0, "connects": [&"guard_office", &"central_corridor"]},
	{"position": Vector2(1500.0, 400.0), "rotation": 90.0, "connects": [&"storage", &"central_corridor"]},
	{"position": Vector2(850.0, 475.0), "rotation": 0.0, "connects": [&"cell_block", &"central_corridor"]},
	{"position": Vector2(600.0, 600.0), "rotation": 90.0, "connects": [&"cell_block", &"alternate_passage"]},
	{"position": Vector2(850.0, 725.0), "rotation": 0.0, "connects": [&"alternate_passage", &"exercise_yard"]},
	{"position": Vector2(1100.0, 600.0), "rotation": 90.0, "connects": [&"central_corridor", &"exercise_yard"]},
	{"position": Vector2(1560.0, 600.0), "rotation": 90.0, "connects": [&"central_corridor", &"exit"]},
	{"position": Vector2(1450.0, 850.0), "rotation": 0.0, "connects": [&"exercise_yard", &"exit"]},
]

## Story 16 police roster: 24 policemen (13 pistol, 7 shotgun, 4 AK-47).
## Enemies/Enemy1 (pistol, cell block at 673,490) is placed in main.tscn; the
## other 23 are posted here. "facing" is the vision cone rotation
## in degrees (0 = up, 90 = right, 180 = down, -90 = left). The starting cell
## stays empty so the player always begins unseen.
const POLICE_POSTS: Array[Dictionary] = [
	{"name": "CellBlockPolice2", "position": Vector2(480.0, 150.0), "weapon": "pistol", "facing": 180.0},
	{"name": "CellBlockPolice3", "position": Vector2(780.0, 330.0), "weapon": "pistol", "facing": -90.0},
	{"name": "CellBlockPolice4", "position": Vector2(480.0, 500.0), "weapon": "shotgun", "facing": 0.0},
	{"name": "GuardOfficePolice1", "position": Vector2(950.0, 150.0), "weapon": "pistol", "facing": 180.0},
	{"name": "GuardOfficePolice2", "position": Vector2(1180.0, 320.0), "weapon": "pistol", "facing": -90.0},
	{"name": "GuardOfficePolice3", "position": Vector2(920.0, 340.0), "weapon": "ak47", "facing": 90.0},
	{"name": "StoragePolice1", "position": Vector2(1580.0, 150.0), "weapon": "shotgun", "facing": -90.0},
	{"name": "StoragePolice2", "position": Vector2(1330.0, 330.0), "weapon": "pistol", "facing": 0.0},
	{"name": "StoragePolice3", "position": Vector2(1590.0, 250.0), "weapon": "ak47", "facing": -90.0},
	{"name": "CorridorPolice1", "position": Vector2(1250.0, 450.0), "weapon": "pistol", "facing": -90.0},
	{"name": "CorridorPolice2", "position": Vector2(1400.0, 550.0), "weapon": "shotgun", "facing": -90.0},
	{"name": "CorridorPolice3", "position": Vector2(1600.0, 470.0), "weapon": "pistol", "facing": -90.0},
	{"name": "YardPolice1", "position": Vector2(950.0, 800.0), "weapon": "pistol", "facing": -90.0},
	{"name": "YardPolice2", "position": Vector2(1150.0, 700.0), "weapon": "shotgun", "facing": 0.0},
	{"name": "YardPolice3", "position": Vector2(1300.0, 950.0), "weapon": "ak47", "facing": -90.0},
	{"name": "YardPolice4", "position": Vector2(1000.0, 1000.0), "weapon": "pistol", "facing": 0.0},
	{"name": "YardPolice5", "position": Vector2(1350.0, 700.0), "weapon": "pistol", "facing": 180.0},
	{"name": "YardPolice6", "position": Vector2(1200.0, 1040.0), "weapon": "shotgun", "facing": 0.0},
	{"name": "ExitPolice1", "position": Vector2(1560.0, 740.0), "weapon": "shotgun", "facing": 180.0},
	{"name": "ExitPolice2", "position": Vector2(1500.0, 1000.0), "weapon": "pistol", "facing": 0.0},
	{"name": "ExitPolice3", "position": Vector2(1580.0, 1040.0), "weapon": "ak47", "facing": 0.0},
	{"name": "PassagePolice1", "position": Vector2(450.0, 700.0), "weapon": "shotgun", "facing": 90.0},
	{"name": "PassagePolice2", "position": Vector2(720.0, 700.0), "weapon": "pistol", "facing": -90.0},
]


func _world_name() -> String:
	return "Prison"


func _area_rects() -> Dictionary:
	return AREA_RECTS


func _room_id_list() -> Array[StringName]:
	return ROOM_IDS


func _walls() -> Array[Dictionary]:
	return WALLS


func _doors() -> Array[Dictionary]:
	return DOORS


func _police_posts() -> Array[Dictionary]:
	return POLICE_POSTS


func _player_spawn() -> Vector2:
	return Vector2(225.0, 225.0)


func _exit_gate_rect() -> Rect2:
	return Rect2(1640.0, 825.0, 20.0, 100.0)


func _exit_threshold() -> Rect2:
	return EXIT_THRESHOLD


func _exit_status_position() -> Vector2:
	return Vector2(1460.0, 940.0)

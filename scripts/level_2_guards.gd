extends Node2D

const POLICE := preload("res://scenes/police.tscn")
const MAGAZINE := preload("res://scenes/PistolMagazine.tscn")

func _ready() -> void:
	_post("HallA", [Vector2(1100, 1940), Vector2(845, 1490), Vector2(1100, 1040)], 180)
	_post("HallB", [Vector2(490, 735), Vector2(1360, 740), Vector2(2110, 325)], 90)
	_post("HallC", [Vector2(2910, 390), Vector2(2590, 770), Vector2(2930, 1170)], -90)
	_post("Washroom", [Vector2(410, 1250), Vector2(605, 1350), Vector2(400, 1450)], 45)
	_post("Control", [Vector2(3160, 520), Vector2(3410, 720), Vector2(3290, 990)], -90)
	_post("Cafeteria", [Vector2(1730, 1110), Vector2(2050, 1390), Vector2(1700, 1880)], 90)
	_post("ExitHall", [Vector2(2910, 1910), Vector2(3070, 1680), Vector2(3390, 1870)], -90)

func _post(area: String, positions: Array[Vector2], facing: float) -> void:
	var world := get_node("../World") as Node2D
	for index in positions.size():
		var guard := POLICE.instantiate() as Enemy
		guard.name = "%sGuard%d" % [area, index + 1]
		guard.position = to_local(world.to_global(positions[index]))
		guard.death_pickup = MAGAZINE
		var vision := guard.get_node("Vision") as Node2D
		vision.rotation_degrees = facing
		vision.modulate.a = 0.4
		add_child(guard)

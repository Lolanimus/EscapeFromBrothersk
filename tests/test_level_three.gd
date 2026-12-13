extends SceneTree

const LevelThreePath := "res://scenes/level_3.tscn"
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load(LevelThreePath) as PackedScene
	_expect(packed != null, "Level 3 is a directly loadable scene")
	if packed != null:
		var level := packed.instantiate() as GameLevel
		root.add_child(level)
		current_scene = level
		await process_frame
		_expect(level.get_node_or_null("Player") is Player and level.has_node("Enemies")
			and level.has_node("Pickups"), "Level 3 uses the shared player, enemy, and pickup scene roles")
		var area_rects: Dictionary = FerryTerminalLevel.AREA_RECTS
		var areas_match_their_ids := true
		for area_id: StringName in area_rects:
			areas_match_their_ids = areas_match_their_ids and level.get_area_id_at(area_rects[area_id].get_center()) == area_id
		_expect(areas_match_their_ids and area_rects.size() == 5,
			"Level 3 has distinct arrival, ticket hall, ramp, customs, and dockside areas")
		_expect(level.get_area_id_at(Vector2(200, 200)) == &"",
			"Level 3 does not reuse the demo prison's starting-cell layout")
		var police := get_nodes_in_group("police").filter(func(node: Node) -> bool: return level.is_ancestor_of(node))
		_expect(police.size() == 10 and police.all(func(node: Node) -> bool:
			return (node as Enemy).life_state == &"living" and (node as Enemy).gun.weapon_type == "shotgun"),
			"Level 3 starts with ten living shotgun police and no pistol or AK-47 firearm drops")
		var shotgun := level.get_node_or_null("Pickups/Shotgun") as WeaponPickup
		var player := level.get_node("Player") as Player
		_expect(player.carried_ranged_weapon == &"" and player.carried_melee_weapon == &""
			and player.active_weapon == &"fists" and player.motivation == Player.MAX_MOTIVATION,
			"directly launching Level 3 without incoming state uses the scene's default player loadout")
		_expect(shotgun != null and level.get_area_id_at(shotgun.global_position) == &"arrival_concourse"
			and shotgun.loaded_rounds == 0
			and player.global_position.distance_to(shotgun.global_position) <= player.interaction_distance,
			"the empty shotgun is on the safe arrival concourse within immediate pickup range")
		var placed_magazines := get_nodes_in_group("magazine_pickups").filter(
			func(node: Node) -> bool: return level.is_ancestor_of(node))
		var placed_rounds := 0
		for magazine: MagazinePickup in placed_magazines:
			placed_rounds += magazine.get_magazine_capacity()
		_expect(placed_magazines.size() == 2 and placed_magazines.all(func(node: Node) -> bool:
			return (node as MagazinePickup).weapon_type == "shotgun" and (node as MagazinePickup).get_magazine_capacity() == 6),
			"the level places exactly two guaranteed shotgun magazines, separate from enemy drops")
		_expect(placed_rounds == 12, "the two placed shotgun magazines provide exactly twelve rounds")
		_expect(level.get_area_id_at((level.get_node("Pickups/ShotgunMagazine1") as Node2D).global_position)
			== &"arrival_concourse"
			and level.get_area_id_at((level.get_node("Pickups/ShotgunMagazine2") as Node2D).global_position)
			== &"vehicle_ramp",
			"the first guaranteed magazine is at arrivals before combat and the second is on the ramp")
		Input.action_press("interact")
		await physics_frame
		await physics_frame
		Input.action_release("interact")
		await process_frame
		_expect(player.carried_ranged_weapon == &"shotgun" and player.active_weapon == &"shotgun"
			and player.shotgun_bullet == 0,
		"the player can obtain the shotgun immediately on arrival before required combat (carried=%s active=%s dead=%s)" % [
			player.carried_ranged_weapon, player.active_weapon, player.is_dead])
		if police.size() == 10:
			(police[0] as Enemy).kill_permanently()
			await process_frame
			var drops := get_nodes_in_group("police_drops").filter(
				func(node: Node) -> bool: return level.is_ancestor_of(node))
			_expect(drops.size() == 1 and StringName(drops[0].get("weapon_type")) == &"shotgun"
				and get_nodes_in_group("magazine_pickups").filter(
					func(node: Node) -> bool: return level.is_ancestor_of(node)).size() == 2,
				"a Level 3 police death creates only a shotgun bonus drop and preserves the two placed magazines")
		level.queue_free()
		await process_frame
	await _test_medkits_heal_in_each_guarded_area()
	await _test_exit_requires_permanent_deaths()
	await _test_layout_contract_and_routes()
	await _test_outer_boundary_and_dark_space()
	quit(_failures)


func _test_medkits_heal_in_each_guarded_area() -> void:
	var level := (load(LevelThreePath) as PackedScene).instantiate() as GameLevel
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.get_node("Player") as Player
	for policeman in get_nodes_in_group("police"):
		if level.is_ancestor_of(policeman):
			(policeman as Enemy).process_mode = Node.PROCESS_MODE_DISABLED
	var kits := get_nodes_in_group("medkits").filter(func(node: Node) -> bool: return level.is_ancestor_of(node))
	var kit_areas: Array[StringName] = []
	for kit: Node2D in kits:
		kit_areas.append(level.get_area_id_at(kit.global_position))
	kit_areas.sort()
	_expect(kit_areas == [&"customs", &"dockside_exit", &"ticket_hall", &"vehicle_ramp"],
		"Level 3 places one medkit in each guarded area (%s)" % [kit_areas])
	var all_heal_once := true
	for kit: Node2D in kits:
		player.global_position = kit.global_position
		player.motivation = 40
		await _interact()
		all_heal_once = all_heal_once and player.motivation == Player.MAX_MOTIVATION and not is_instance_valid(kit)
	_expect(all_heal_once, "each Level 3 medkit restores full motivation and is used up")
	level.queue_free()
	await process_frame


func _interact() -> void:
	await physics_frame
	Input.action_press("interact")
	await physics_frame
	await physics_frame
	Input.action_release("interact")
	await process_frame


func _test_exit_requires_permanent_deaths() -> void:
	var packed := load(LevelThreePath) as PackedScene
	if packed == null:
		return
	var level := packed.instantiate() as GameLevel
	root.add_child(level)
	current_scene = level
	await process_frame
	var police := get_nodes_in_group("police").filter(func(node: Node) -> bool: return level.is_ancestor_of(node))
	for enemy: Enemy in police:
		enemy.set_physics_process(false)
	var status := level.get_node("FerryTerminal/ExitStatus") as Label
	_expect(status.text == "EXIT LOCKED", "the Level 3 exit starts locked while required police are living")
	var recovering := police.pop_back() as Enemy
	recovering.knock_down()
	for enemy: Enemy in police:
		enemy.kill_permanently()
	await physics_frame
	_expect(recovering.life_state == &"knocked_down" and status.text == "EXIT LOCKED",
		"a knocked-down required policeman still prevents Level 3 exit access")
	recovering.life_state = &"recovering"
	await physics_frame
	_expect(status.text == "EXIT LOCKED", "a recovering required policeman still prevents Level 3 exit access")
	recovering.kill_permanently()
	await physics_frame
	await physics_frame
	_expect(status.text == "EXIT OPEN", "permanently killing every Level 3 policeman opens the exit")
	var player := level.get_node("Player") as Player
	var spawn_position := player.global_position
	player.global_position = FerryTerminalLevel.EXIT_THRESHOLD.get_center()
	await physics_frame
	_expect(level.level_complete and level.has_node("CompletionLayer/LevelComplete"),
		"the shared completion overlay activates at the cleared Level 3 exit")
	var exit_path := level.get_navigation_path(spawn_position, FerryTerminalLevel.EXIT_THRESHOLD.get_center())
	var perimeter := _perimeter_layout()
	_expect(_path_is_inside(exit_path, perimeter["bounds"], FerryTerminalLevel.EXIT_THRESHOLD.get_center()),
		"the cleared dockside exit is reachable on a route within the perimeter")
	level.queue_free()
	await process_frame


func _test_layout_contract_and_routes() -> void:
	var packed := load(LevelThreePath) as PackedScene
	if packed == null:
		return
	var level := packed.instantiate() as GameLevel
	root.add_child(level)
	current_scene = level
	await physics_frame
	var perimeter := _perimeter_layout()
	var bounds: Rect2 = perimeter["bounds"]
	_expect(perimeter["continuous"], "the four Level 3 outer walls meet edge-to-edge with no perimeter gaps")
	_expect(bounds == FerryTerminalLevel.PLAYABLE_BOUNDS,
		"the wall joints enclose the declared Level 3 playable bounds")
	_expect(bounds.size.x <= 1600.0 and bounds.size.y <= 800.0,
		"the bounded playable area is compact enough to avoid the former oversized lower dead space")
	var player := level.get_node("Player") as Player
	_expect(bounds.has_point(player.global_position), "the player spawn is inside the outer perimeter")
	var areas_inside := true
	for area_id: StringName in FerryTerminalLevel.AREA_RECTS:
		areas_inside = areas_inside and _rect_is_inside(bounds, FerryTerminalLevel.AREA_RECTS[area_id])
	_expect(areas_inside, "all five room areas fit inside the same playable perimeter")
	var police := get_nodes_in_group("police").filter(func(node: Node) -> bool: return level.is_ancestor_of(node))
	var enemies_inside := police.size() == 10
	for enemy: Enemy in police:
		enemies_inside = enemies_inside and bounds.has_point(enemy.global_position)
	_expect(enemies_inside, "all ten required police are inside the playable perimeter")
	var pickups_inside := true
	for group_name: StringName in [&"weapon_pickups", &"magazine_pickups"]:
		for pickup in get_nodes_in_group(group_name):
			if level.is_ancestor_of(pickup):
				pickups_inside = pickups_inside and bounds.has_point((pickup as Node2D).global_position)
	_expect(pickups_inside, "the shotgun and both guaranteed magazines are inside the playable perimeter")
	var route_pairs: Array[Array] = [
		[&"arrival_concourse", &"ticket_hall"],
		[&"ticket_hall", &"customs"],
		[&"ticket_hall", &"vehicle_ramp"],
		[&"customs", &"dockside_exit"],
		[&"vehicle_ramp", &"dockside_exit"],
	]
	var major_routes_inside := true
	for route: Array in route_pairs:
		var from_position: Vector2 = FerryTerminalLevel.AREA_RECTS[route[0]].get_center()
		var to_position: Vector2 = FerryTerminalLevel.AREA_RECTS[route[1]].get_center()
		major_routes_inside = major_routes_inside and _path_is_inside(
			level.get_navigation_path(from_position, to_position), bounds, to_position)
	_expect(major_routes_inside, "the route through arrivals, ticket hall, both branches, and dock stays inside the perimeter")
	var enemy_routes_inside := true
	for enemy: Enemy in police:
		enemy_routes_inside = enemy_routes_inside and _path_is_inside(
			level.get_navigation_path(player.global_position, enemy.global_position), bounds, enemy.global_position)
	_expect(enemy_routes_inside, "every required enemy has an in-perimeter navigation route from spawn")
	level.queue_free()
	await process_frame


func _test_outer_boundary_and_dark_space() -> void:
	var packed := load(LevelThreePath) as PackedScene
	if packed == null:
		return
	var level := packed.instantiate() as GameLevel
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.get_node("Player") as Player
	for enemy in get_nodes_in_group("police"):
		if level.is_ancestor_of(enemy):
			(enemy as Enemy).set_physics_process(false)
	var perimeter := _perimeter_layout()
	var bounds: Rect2 = perimeter["bounds"]
	player.global_position = Vector2(bounds.position.x + bounds.size.x * 0.35, bounds.position.y + 40.0)
	Input.action_press("move_right")
	for frame in range(20):
		await physics_frame
	Input.action_release("move_right")
	await process_frame
	_expect(player.global_position.x > bounds.position.x + bounds.size.x * 0.35
		and level.get_area_id_at(Vector2(bounds.position.x + bounds.size.x * 0.35, bounds.position.y + 40.0)) == &"",
		"the player can move through open dark space outside the room floors")
	var edge_attempts: Array[Dictionary] = [
		{"position": Vector2(bounds.position.x + 150.0, bounds.position.y + 40.0), "action": "move_left", "axis": "x", "limit": bounds.position.x, "greater": true},
		{"position": Vector2(bounds.position.x + bounds.size.x * 0.35, bounds.position.y + 80.0), "action": "move_up", "axis": "y", "limit": bounds.position.y, "greater": true},
		{"position": Vector2(bounds.position.x + bounds.size.x * 0.35, bounds.end.y - 40.0), "action": "move_down", "axis": "y", "limit": bounds.end.y, "greater": false},
		{"position": Vector2(bounds.end.x - 150.0, bounds.position.y + 40.0), "action": "move_right", "axis": "x", "limit": bounds.end.x, "greater": false},
	]
	for attempt: Dictionary in edge_attempts:
		player.global_position = attempt["position"]
		Input.action_press(attempt["action"])
		for frame in range(30):
			await physics_frame
		Input.action_release(attempt["action"])
		await process_frame
		var coordinate: float = player.global_position.x if attempt["axis"] == "x" else player.global_position.y
		var blocked: bool = coordinate > attempt["limit"] if attempt["greater"] else coordinate < attempt["limit"]
		_expect(blocked,
			"the outer wall blocks %s movement (position=%s)" % [attempt["action"], player.global_position])
	_expect(FerryTerminalLevel.EXIT_THRESHOLD.get_center().x < bounds.end.x
		and FerryTerminalLevel.EXIT_THRESHOLD.get_center().y < bounds.end.y,
		"the intended exit remains inside the outer perimeter")
	var police := level.get_node("Enemies/DockPolice2") as Enemy
	police.global_position = Vector2(bounds.end.x - 150.0, bounds.position.y + 40.0)
	player.global_position = Vector2(bounds.end.x + 200.0, bounds.position.y + 40.0)
	police.is_alerted = true
	police.set_physics_process(true)
	for frame in range(90):
		await physics_frame
	_expect(police.global_position.x < bounds.end.x,
		"police pursuit is also stopped by the outer Level 3 wall (x=%.1f)" % police.global_position.x)
	level.queue_free()
	await process_frame


func _perimeter_layout() -> Dictionary:
	var outer_walls: Dictionary = {}
	for wall: Dictionary in FerryTerminalLevel.WALLS:
		if String(wall["name"]).begins_with("World"):
			outer_walls[wall["name"]] = wall["rect"]
	if outer_walls.size() != 4:
		return {"continuous": false, "bounds": Rect2()}
	var north: Rect2 = outer_walls["WorldNorthBoundary"]
	var south: Rect2 = outer_walls["WorldSouthBoundary"]
	var west: Rect2 = outer_walls["WorldWestBoundary"]
	var east: Rect2 = outer_walls["WorldEastBoundary"]
	var continuous := is_equal_approx(north.position.x, west.position.x)
	continuous = continuous and is_equal_approx(north.size.y, south.size.y)
	continuous = continuous and is_equal_approx(west.size.x, east.size.x)
	continuous = continuous and is_equal_approx(north.size.x, south.size.x)
	continuous = continuous and is_equal_approx(west.size.y, east.size.y)
	continuous = continuous and is_equal_approx(north.end.x, east.end.x)
	continuous = continuous and is_equal_approx(south.position.x, west.position.x)
	continuous = continuous and is_equal_approx(south.end.x, east.end.x)
	continuous = continuous and is_equal_approx(west.position.y, north.end.y)
	continuous = continuous and is_equal_approx(east.position.y, north.end.y)
	continuous = continuous and is_equal_approx(west.end.y, south.position.y)
	continuous = continuous and is_equal_approx(east.end.y, south.position.y)
	var bounds := Rect2(west.end.x, north.end.y, east.position.x - west.end.x,
		south.position.y - north.end.y)
	return {"continuous": continuous, "bounds": bounds}


func _rect_is_inside(bounds: Rect2, rect: Rect2) -> bool:
	return (
		rect.position.x >= bounds.position.x
		and rect.position.y >= bounds.position.y
		and rect.end.x <= bounds.end.x
		and rect.end.y <= bounds.end.y
	)


func _path_is_inside(path: PackedVector2Array, bounds: Rect2, destination: Vector2) -> bool:
	if path.size() < 2 or not path[path.size() - 1].is_equal_approx(destination):
		return false
	for point in path:
		if not bounds.has_point(point):
			return false
	return true


func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		_failures += 1
		push_error("FAIL: " + description)

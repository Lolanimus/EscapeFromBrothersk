extends SceneTree

## Level 1, the first real level: the player starts unarmed, the only placed
## weapon is a katana away from the start, and 5-10 policemen guard the level.

const LevelOneScene := preload("res://scenes/level_1.tscn")
const MainMenuScene := preload("res://scenes/main_menu.tscn")

var _failures := 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await _test_level_start()
	await _test_player_walks_to_and_picks_up_katana()
	await _test_police_can_path_to_the_start()
	await _test_police_carry_katanas()
	await _test_katana_policeman_kills_player_in_reach()
	await _test_katana_policeman_cannot_hit_from_afar()
	await _test_walls_block_police_katana()
	await _test_clearing_the_level_opens_exit_and_completes()
	await _test_main_menu_starts_level_one()
	if _failures == 0:
		print("PASS: all level one tests passed")
	else:
		push_error("FAIL: %d level one test(s) failed" % _failures)
	quit(_failures)


func _test_level_start() -> void:
	var level := await _start_level()
	var player := level.get_node("Player") as Player
	_expect(player.active_weapon == &"fists" and player.carried_melee_weapon == &""
		and player.carried_ranged_weapon == &"",
		"the player starts unarmed")
	_expect(level.get_area_id_at(player.global_position) == &"start_alley",
		"the player starts in the start alley")

	var pickups := get_nodes_in_group("weapon_pickups").filter(
		func(node: Node) -> bool: return level.is_ancestor_of(node))
	_expect(pickups.size() == 1 and (pickups[0] as WeaponPickup).weapon_type == &"katana",
		"the katana is the only weapon placed in the level")
	if pickups.size() == 1:
		var katana_area: StringName = level.get_area_id_at(pickups[0].global_position)
		_expect(katana_area != &"" and katana_area != &"start_alley",
			"the katana lies on a floor away from the start (%s)" % katana_area)

	var magazines := get_nodes_in_group("magazine_pickups").filter(
		func(node: Node) -> bool: return level.is_ancestor_of(node))
	_expect(magazines.is_empty(), "no magazines are placed in the level")

	var police := _police(level)
	_expect(police.size() >= 5 and police.size() <= 10,
		"the level is guarded by 5-10 policemen (found %d)" % police.size())
	for policeman: Enemy in police:
		var area_id: StringName = level.get_area_id_at(policeman.global_position)
		_expect(policeman.life_state == &"living" and not policeman.is_alerted
			and area_id != &"" and area_id != &"start_alley",
			"%s starts alive and unalerted on a floor outside the start (%s)" % [policeman.name, area_id])
	_expect(level.get_node("Warehouse/ExitStatus").text == "EXIT LOCKED", "the exit starts locked")
	await _free(level)


func _test_player_walks_to_and_picks_up_katana() -> void:
	var level := await _start_level()
	for policeman: Enemy in _police(level):
		policeman.process_mode = Node.PROCESS_MODE_DISABLED
	var player := level.get_node("Player") as Player
	var katana := level.get_node("Pickups/Katana") as Node2D
	await _walk(player, "move_right", func() -> bool: return player.global_position.x >= 250.0)
	await _walk(player, "move_down", func() -> bool: return player.global_position.y >= katana.global_position.y)
	await _walk(player, "move_left", func() -> bool: return player.global_position.x <= katana.global_position.x + 10.0)
	_expect(level.get_area_id_at(player.global_position) == level.get_area_id_at(katana.global_position),
		"the player can walk from the start to the katana's room")
	Input.action_press("interact")
	await physics_frame
	await physics_frame
	Input.action_release("interact")
	await physics_frame
	_expect(player.carried_melee_weapon == &"katana" and player.active_weapon == &"katana",
		"pressing E at the katana equips it")
	await _free(level)


func _test_police_can_path_to_the_start() -> void:
	var level := await _start_level()
	var player := level.get_node("Player") as Player
	for policeman: Enemy in _police(level):
		var path: PackedVector2Array = level.get_navigation_path(policeman.global_position, player.global_position)
		var connected := path.size() >= 2 and path[path.size() - 1].is_equal_approx(player.global_position)
		for index in range(path.size() - 1):
			connected = connected and level._has_clear_path(path[index], path[index + 1])
		_expect(connected, "%s has a wall-free route to the player's start" % policeman.name)
	await _free(level)


func _test_police_carry_katanas() -> void:
	var level := await _start_level()
	for policeman: Enemy in _police(level):
		_expect(policeman.gun is EnemyKatana and policeman.gun.weapon_type == "katana",
			"%s carries a katana" % policeman.name)
	await _free(level)


func _test_katana_policeman_kills_player_in_reach() -> void:
	var level := await _start_level()
	var player := level.get_node("Player") as Player
	var policeman := _isolate(level, "YardPolice1")
	player.global_position = policeman.global_position + Vector2(50.0, 0.0)
	policeman.is_alerted = true
	await _frames(60)
	_expect(player.is_dead and player.motivation == 0, "an alerted katana policeman in reach kills the player in one swing")
	await _free(level)


func _test_katana_policeman_cannot_hit_from_afar() -> void:
	var level := await _start_level()
	var player := level.get_node("Player") as Player
	var policeman := _isolate(level, "YardPolice1")
	policeman.speed = 0.0
	player.global_position = policeman.global_position + Vector2(0.0, 250.0)
	policeman.is_alerted = true
	await _frames(90)
	_expect(not player.is_dead and player.motivation == Player.MAX_MOTIVATION,
		"a katana policeman cannot hurt the player from across the room")
	await _free(level)


func _test_walls_block_police_katana() -> void:
	var level := await _start_level()
	var player := level.get_node("Player") as Player
	var policeman := _isolate(level, "YardPolice1")
	policeman.speed = 0.0
	policeman.global_position = Vector2(865.0, 500.0)
	player.global_position = Vector2(935.0, 500.0)
	policeman.is_alerted = true
	await _frames(90)
	_expect(not player.is_dead, "a wall between them stops the police katana")
	await _free(level)


func _test_clearing_the_level_opens_exit_and_completes() -> void:
	var level := await _start_level()
	var player := level.get_node("Player") as Player
	var police := _police(level)
	for policeman: Enemy in police:
		policeman.process_mode = Node.PROCESS_MODE_DISABLED
	var status := level.get_node("Warehouse/ExitStatus") as Label
	for index in range(police.size() - 1):
		police[index].kill_permanently()
	await physics_frame
	await physics_frame
	_expect(status.text == "EXIT LOCKED", "one surviving policeman keeps the exit locked")
	police[police.size() - 1].kill_permanently()
	await physics_frame
	await physics_frame
	_expect(status.text == "EXIT OPEN", "killing every policeman opens the exit")

	player.global_position = WarehouseLevel.EXIT_THRESHOLD.get_center() - Vector2(60.0, 0.0)
	await _walk(player, "move_right", func() -> bool: return level.level_complete)
	_expect(level.level_complete and level.get_node_or_null("CompletionLayer/LevelComplete") != null,
		"walking through the open exit completes the level")
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.pressed = true
	root.push_input(key)
	for frame in range(4):
		await process_frame
	_expect(current_scene != level and current_scene.scene_file_path == "res://scenes/next_level.tscn",
		"input after completion loads the next level")
	await _free(current_scene)


func _test_main_menu_starts_level_one() -> void:
	var menu := MainMenuScene.instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	(menu.get_node("%PlayButton") as Button).pressed.emit()
	await process_frame
	await process_frame
	_expect(current_scene != null and current_scene.scene_file_path == "res://scenes/level_1.tscn",
		"PLAY THE GAME starts level 1")
	await _free(current_scene)


func _start_level() -> GameLevel:
	var level := LevelOneScene.instantiate() as GameLevel
	root.add_child(level)
	current_scene = level
	await process_frame
	await physics_frame
	return level


func _walk(player: Player, action: String, arrived: Callable) -> void:
	Input.action_press(action)
	for frame in range(600):
		if arrived.call():
			break
		await physics_frame
	Input.action_release(action)
	await physics_frame


## Freezes every policeman except the named one so a test can fight him alone.
func _isolate(level: Node, policeman_name: String) -> Enemy:
	var kept: Enemy = null
	for policeman: Enemy in _police(level):
		if policeman.name == policeman_name:
			kept = policeman
		else:
			policeman.process_mode = Node.PROCESS_MODE_DISABLED
	return kept


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _police(level: Node) -> Array:
	return get_nodes_in_group("police").filter(func(node: Node) -> bool: return level.is_ancestor_of(node))


func _free(node: Node) -> void:
	node.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	if condition:
		print("PASS: %s" % message)
		return

	_failures += 1
	push_error("FAIL: %s" % message)

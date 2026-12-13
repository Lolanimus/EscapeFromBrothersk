extends SceneTree

const LevelOneScene := preload("res://scenes/level_1.tscn")
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var level := LevelOneScene.instantiate()
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.get_node("Player") as Player
	var run_state := root.get_node_or_null("RunState")
	_expect(run_state != null, "the reusable run-state service is available to every level")
	if run_state != null:
		player.carried_ranged_weapon = &"shotgun"
		player.carried_melee_weapon = &"katana"
		player.active_weapon = &"katana"
		player.shotgun_bullet = 4
		player.shotgun_magazines = 2
		player.pistol_magazines = 1
		player.ak47_magazines = 3
		player.motivation = 73
		var state: Dictionary = run_state.capture_player(player)
		player.carried_ranged_weapon = &""
		player.carried_melee_weapon = &""
		player.active_weapon = &"fists"
		player.shotgun_bullet = 6
		player.shotgun_magazines = 0
		player.pistol_magazines = 0
		player.ak47_magazines = 0
		player.motivation = 100
		run_state.apply_player(player, state)
		_expect(player.carried_ranged_weapon == &"shotgun" and player.carried_melee_weapon == &"katana"
			and player.active_weapon == &"katana" and player.shotgun_bullet == 4
			and player.pistol_magazines == 1 and player.shotgun_magazines == 2
			and player.ak47_magazines == 3 and player.motivation == 73,
			"captured loadout, active weapon, loaded rounds, retained magazines, and motivation restore on a new level")
	level.queue_free()
	await process_frame
	await _test_new_game_clears_pending_transfer()
	quit(_failures)


func _test_new_game_clears_pending_transfer() -> void:
	var run_state := root.get_node("RunState")
	run_state.call("set_incoming_state", {
		"carried_ranged_weapon": &"shotgun",
		"carried_melee_weapon": &"katana",
		"active_weapon": &"shotgun",
		"loaded_rounds": 2,
		"shotgun_magazines": 1,
		"motivation": 23,
	})
	var menu := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	(menu.get_node("%PlayButton") as Button).pressed.emit()
	await process_frame
	await process_frame
	var player := current_scene.get_node("Player") as Player
	_expect(player.carried_ranged_weapon == &"" and player.carried_melee_weapon == &""
		and player.active_weapon == &"fists" and player.motivation == Player.MAX_MOTIVATION,
		"starting a new game clears stale transferred loadout and checkpoint state")
	current_scene.queue_free()
	await process_frame


func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		_failures += 1
		push_error("FAIL: " + description)

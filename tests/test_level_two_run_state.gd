extends SceneTree

## The player's loadout, loaded rounds, magazines and motivation carry from
## Level 1 into Level 2 and on into Level 3, and restarting Level 2 returns to
## that entry state.

const LevelOneScene := preload("res://scenes/level_1.tscn")
const Feedback := preload("res://scripts/feedback_audio.gd")

var _failures := 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await _test_level_one_state_carries_into_level_two()
	await _test_level_two_restart_returns_to_entry_state()
	await _test_level_two_exit_carries_state_onward()
	if _failures == 0:
		print("PASS: all level two run state tests passed")
	else:
		push_error("FAIL: %d level two run state test(s) failed" % _failures)
	quit(_failures)


func _test_level_one_state_carries_into_level_two() -> void:
	var level := LevelOneScene.instantiate() as GameLevel
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.get_node("Player") as Player
	player.restore_run_state(_loadout())
	for policeman in get_nodes_in_group("police"):
		if level.is_ancestor_of(policeman):
			(policeman as Enemy).set_physics_process(false)
			(policeman as Enemy).kill_permanently()
	# Each kill restores motivation, so set it after clearing the level.
	player.motivation = 68
	player.global_position = WarehouseLevel.EXIT_THRESHOLD.get_center()
	for frame in range(5):
		if level.level_complete:
			break
		await physics_frame
	_expect(level.level_complete, "Level 1 completes at the open exit")

	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.pressed = true
	root.push_input(key)
	for frame in range(4):
		await process_frame
	_expect(current_scene.scene_file_path == "res://scenes/level_2.tscn", "completing Level 1 loads Level 2")
	_expect_loadout(current_scene.get_node("Player") as Player, "Level 2 starts with the loadout carried from Level 1")
	await _test_level_two_plays_gameplay_sounds()


func _test_level_two_plays_gameplay_sounds() -> void:
	var feedback := current_scene.get_node_or_null(Feedback.NODE_NAME)
	_expect(feedback != null, "Level 2 has a FeedbackAudio node for gameplay sounds")
	if feedback == null:
		return
	var cues: Array[StringName] = []
	feedback.cue_played.connect(func(cue: StringName, _at: Variant) -> void: cues.append(cue))
	var player := current_scene.get_node("Player") as Player
	Feedback.play_cue(player, &"pistol_fire", player.global_position)
	_expect(cues == [&"pistol_fire"], "a cue played from inside Level 2 reaches its FeedbackAudio node")


func _test_level_two_restart_returns_to_entry_state() -> void:
	var player := current_scene.get_node("Player") as Player
	player.active_weapon = &"fists"
	player.pistol_bullet = 0
	player.pistol_magazines = 0
	player.motivation = 10
	current_scene.call("restart_level")
	for frame in range(4):
		await process_frame
	_expect(current_scene.scene_file_path == "res://scenes/level_2.tscn", "restarting stays on Level 2")
	_expect_loadout(current_scene.get_node("Player") as Player, "restarting Level 2 returns to the state it was entered with")


func _test_level_two_exit_carries_state_onward() -> void:
	var level := current_scene
	for guard in get_nodes_in_group("police"):
		if level.is_ancestor_of(guard):
			(guard as Enemy).set_physics_process(false)
			(guard as Enemy).kill_permanently()
	# Each kill restores motivation, so set it after clearing the level.
	(level.get_node("Player") as Player).motivation = 68
	await physics_frame
	var player := level.get_node("Player") as Player
	player.global_position = level.get_node("ExitThreshold").global_position
	Input.action_press("move_right")
	for tick in range(30):
		await physics_frame
		if current_scene != level:
			break
	Input.action_release("move_right")
	await process_frame
	_expect(current_scene.scene_file_path == "res://scenes/level_3.tscn", "leaving Level 2 loads Level 3")
	_expect_loadout(current_scene.get_node("Player") as Player, "Level 3 starts with the loadout carried from Level 2")
	current_scene.queue_free()
	await process_frame


func _loadout() -> Dictionary:
	return {
		"carried_ranged_weapon": &"pistol",
		"carried_melee_weapon": &"katana",
		"active_weapon": &"pistol",
		"loaded_rounds": 5,
		"pistol_magazines": 2,
		"shotgun_magazines": 1,
		"ak47_magazines": 3,
		"motivation": 68,
	}


func _expect_loadout(player: Player, description: String) -> void:
	_expect(player.carried_ranged_weapon == &"pistol" and player.carried_melee_weapon == &"katana"
		and player.active_weapon == &"pistol" and player.pistol_bullet == 5
		and player.pistol_magazines == 2 and player.shotgun_magazines == 1
		and player.ak47_magazines == 3 and player.motivation == 68,
		"%s (ranged=%s melee=%s active=%s rounds=%d mags=%d/%d/%d motivation=%d)" % [description,
			player.carried_ranged_weapon, player.carried_melee_weapon, player.active_weapon,
			player.pistol_bullet, player.pistol_magazines, player.shotgun_magazines,
			player.ak47_magazines, player.motivation])


func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		_failures += 1
		push_error("FAIL: " + description)

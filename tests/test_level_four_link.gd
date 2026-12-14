extends SceneTree

## Level 3 leads into Level 4 with the player's loadout, Level 4 plays gameplay
## sounds and restarts from its entry state, Gengar counts as defeated however
## he dies, and leaving through the exit shows the escape end screen.

const LevelThreeScene := preload("res://scenes/level_3.tscn")
const Feedback := preload("res://scripts/feedback_audio.gd")
## The scripted entrance walk takes about two seconds before control returns.
const ENTRANCE_SECONDS := 3.0

var _failures := 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await _test_level_three_leads_into_level_four()
	await _test_level_four_plays_gameplay_sounds()
	await _test_level_four_restart_returns_to_entry_state()
	await _test_gengar_killed_any_way_unlocks_the_exit()
	await _test_leaving_level_four_shows_the_end_screen()
	if _failures == 0:
		print("PASS: all level four link tests passed")
	else:
		push_error("FAIL: %d level four link test(s) failed" % _failures)
	quit(_failures)


func _test_level_three_leads_into_level_four() -> void:
	var level := LevelThreeScene.instantiate() as GameLevel
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.get_node("Player") as Player
	player.restore_run_state(_loadout())
	for policeman in _police(level):
		(policeman as Enemy).set_physics_process(false)
		(policeman as Enemy).kill_permanently()
	# Each kill restores motivation, so set it after clearing the level.
	player.motivation = 68
	player.global_position = FerryTerminalLevel.EXIT_THRESHOLD.get_center()
	for frame in range(5):
		if level.level_complete:
			break
		await physics_frame
	_expect(level.level_complete, "Level 3 completes at the open exit")

	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.pressed = true
	root.push_input(key)
	for frame in range(4):
		await process_frame
	_expect(current_scene.scene_file_path == "res://scenes/level_4.tscn", "completing Level 3 loads Level 4")
	_expect_loadout(current_scene.get_node("Player") as Player, "Level 4 starts with the loadout carried from Level 3")


func _test_level_four_plays_gameplay_sounds() -> void:
	var feedback := current_scene.get_node_or_null(Feedback.NODE_NAME)
	_expect(feedback != null, "Level 4 has a FeedbackAudio node for gameplay sounds")
	if feedback == null:
		return
	var cues: Array[StringName] = []
	feedback.cue_played.connect(func(cue: StringName, _at: Variant) -> void: cues.append(cue))
	var player := current_scene.get_node("Player") as Player
	Feedback.play_cue(player, &"pistol_fire", player.global_position)
	_expect(cues == [&"pistol_fire"], "a cue played from inside Level 4 reaches its FeedbackAudio node")


func _test_level_four_restart_returns_to_entry_state() -> void:
	var player := current_scene.get_node("Player") as Player
	player.active_weapon = &"fists"
	player.pistol_bullet = 0
	player.pistol_magazines = 0
	player.motivation = 10
	current_scene.call("restart_level")
	for frame in range(4):
		await process_frame
	_expect(current_scene.scene_file_path == "res://scenes/level_4.tscn", "restarting stays on Level 4")
	_expect_loadout(current_scene.get_node("Player") as Player, "restarting Level 4 returns to the state it was entered with")


func _test_gengar_killed_any_way_unlocks_the_exit() -> void:
	var level := current_scene
	await create_timer(ENTRANCE_SECONDS).timeout
	for guard in _police(level):
		(guard as Enemy).kill_permanently()
	await process_frame
	await process_frame
	var bosses := _police(level).filter(func(node: Node) -> bool: return node is GengarBoss)
	_expect(bosses.size() == 1, "clearing Level 4's guards brings in Gengar")
	if bosses.size() != 1:
		return
	(bosses[0] as GengarBoss).kill_permanently()
	_expect(level.get("_boss_defeated") == true,
		"Gengar killed without gunfire (katana, cheat) still unlocks the exit")


func _test_leaving_level_four_shows_the_end_screen() -> void:
	var level := current_scene
	var player := level.get_node("Player") as Player
	player.global_position = (level.get_node("ExitZone") as Node2D).global_position
	for frame in range(10):
		await physics_frame
		if current_scene != level:
			break
	await process_frame
	_expect(current_scene.scene_file_path == "res://scenes/end_screen.tscn",
		"walking out of Level 4 after Gengar shows the end screen")
	var title := current_scene.get_node("%Title") as Label
	var message := current_scene.get_node("%Message") as Label
	_expect(title.text == "YOU HAVE ESCAPED\nTHE PRISON" and message.text == "AND NOW YOU'RE FREE!!!",
		"the end screen says the player escaped the prison and is free")

	(current_scene.get_node("%MainMenuButton") as Button).pressed.emit()
	await process_frame
	await process_frame
	_expect(current_scene.scene_file_path == "res://scenes/main_menu.tscn", "the end screen returns to the main menu")
	current_scene.queue_free()
	await process_frame


func _police(level: Node) -> Array[Node]:
	return get_nodes_in_group("police").filter(func(node: Node) -> bool: return level.is_ancestor_of(node))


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

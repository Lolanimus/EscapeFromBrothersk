extends SceneTree

const LevelThreeScene := preload("res://scenes/level_3.tscn")
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("RunState").call("set_incoming_state", {
		"carried_ranged_weapon": &"pistol",
		"carried_melee_weapon": &"katana",
		"active_weapon": &"pistol",
		"loaded_rounds": 7,
		"pistol_magazines": 2,
		"shotgun_magazines": 1,
		"ak47_magazines": 3,
		"motivation": 61,
	})
	var level := LevelThreeScene.instantiate()
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.get_node("Player") as Player
	_expect(player.carried_ranged_weapon == &"pistol" and player.pistol_bullet == 7
		and player.pistol_magazines == 2 and player.shotgun_magazines == 1
		and player.ak47_magazines == 3 and player.motivation == 61,
		"the level starts with its transferred incoming player state")
	player.carried_ranged_weapon = &"shotgun"
	player.active_weapon = &"shotgun"
	player.shotgun_bullet = 1
	player.shotgun_magazines = 0
	player.motivation = 9
	var previous_id := level.get_instance_id()
	var restart := InputEventKey.new()
	restart.keycode = KEY_BACKSPACE
	restart.pressed = true
	root.push_input(restart)
	await process_frame
	await process_frame
	var restarted := current_scene
	_expect(restarted != null and restarted.get_instance_id() != previous_id
		and restarted.scene_file_path == "res://scenes/level_3.tscn",
		"restart reloads this level rather than returning to the previous level")
	if restarted != null and restarted.has_node("Player"):
		var restored := restarted.get_node("Player") as Player
		_expect(restored.carried_ranged_weapon == &"pistol" and restored.carried_melee_weapon == &"katana"
			and restored.active_weapon == &"pistol" and restored.pistol_bullet == 7
			and restored.pistol_magazines == 2 and restored.shotgun_magazines == 1
			and restored.ak47_magazines == 3 and restored.motivation == 61,
			"restart restores the level entry checkpoint and discards later loadout, ammo, and motivation changes")
		restarted.queue_free()
		await process_frame
	quit(_failures)


func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		_failures += 1
		push_error("FAIL: " + description)

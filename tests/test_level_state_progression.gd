extends SceneTree

const LevelOneScene := preload("res://scenes/level_1.tscn")
const LevelThreeScene := preload("res://scenes/level_3.tscn")
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var level := LevelOneScene.instantiate() as GameLevel
	level.next_level_scene = LevelThreeScene
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.get_node("Player") as Player
	player.restore_run_state({
		"carried_ranged_weapon": &"pistol",
		"carried_melee_weapon": &"katana",
		"active_weapon": &"pistol",
		"loaded_rounds": 5,
		"pistol_magazines": 2,
		"shotgun_magazines": 1,
		"ak47_magazines": 3,
		"motivation": 68,
	})
	for enemy in get_nodes_in_group("police"):
		if level.is_ancestor_of(enemy):
			(enemy as Enemy).set_physics_process(false)
			(enemy as Enemy).kill_permanently()
	player.motivation = 68
	player.global_position = WarehouseLevel.EXIT_THRESHOLD.get_center()
	for frame in range(5):
		if level.level_complete:
			break
		await physics_frame
	_expect(level.level_complete, "the configured source level completes before progression (exit=%s player=%s unlocked=%s dead=%s)" % [
			WarehouseLevel.EXIT_THRESHOLD, player.global_position, level.exit_unlocked, player.is_dead])
	if not level.level_complete:
		level.queue_free()
		await process_frame
		quit(1)
		return
	var advance := InputEventKey.new()
	advance.keycode = KEY_ENTER
	advance.pressed = true
	root.push_input(advance)
	await process_frame
	await process_frame
	var next_level := current_scene
	_expect(next_level != null and next_level.scene_file_path == "res://scenes/level_3.tscn",
		"normal progression loads the configured Level 3 scene directly without requiring Level 2")
	if next_level != null and next_level.has_node("Player"):
		var incoming := next_level.get_node("Player") as Player
		_expect(incoming.carried_ranged_weapon == &"pistol" and incoming.carried_melee_weapon == &"katana"
			and incoming.active_weapon == &"pistol" and incoming.pistol_bullet == 5
			and incoming.pistol_magazines == 2 and incoming.shotgun_magazines == 1
			and incoming.ak47_magazines == 3 and incoming.motivation == 68,
			"configured next level applies the current loadout, rounds, retained magazines, and motivation (ranged=%s melee=%s active=%s rounds=%d mags=%d/%d/%d motivation=%d)" % [
				incoming.carried_ranged_weapon, incoming.carried_melee_weapon, incoming.active_weapon,
				incoming.pistol_bullet, incoming.pistol_magazines, incoming.shotgun_magazines,
				incoming.ak47_magazines, incoming.motivation])
		next_level.queue_free()
		await process_frame
	quit(_failures)


func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		_failures += 1
		push_error("FAIL: " + description)

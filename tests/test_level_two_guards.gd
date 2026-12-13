extends SceneTree

func _initialize() -> void:
	change_scene_to_file("res://scenes/level_2.tscn")
	await scene_changed
	await physics_frame
	await physics_frame
	var guards := get_nodes_in_group("police")
	if guards.size() != 21:
		push_error("Expected three guards in each of 7 areas, found %d" % guards.size())
		quit(1)
		return
	for guard: Enemy in guards:
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = guard.collision_shape.shape
		query.transform = guard.collision_shape.global_transform
		query.exclude = [guard.get_rid()]
		if not guard.get_world_2d().direct_space_state.intersect_shape(query).is_empty() or guard.is_alerted:
			push_error("Blocked or alerted spawn: " + guard.name)
			quit(1)
			return
	var before := get_nodes_in_group("magazine_pickups").size()
	var door := current_scene.get_node("World/Doors/ExitDoor") as Sprite2D
	for guard: Enemy in guards:
		if guard == guards.back():
			guard.knock_down()
			await physics_frame
			await physics_frame
			if not door.visible or not exit_blocked():
				push_error("Last knocked-down guard must still lock the exit")
				quit(1)
				return
		guard.take_player_projectile_hit()
		guard.take_player_projectile_hit()
	await physics_frame
	await physics_frame
	if door.visible or exit_blocked():
		push_error("Exit must open after the last guard dies")
		quit(1)
		return
	await process_frame
	await process_frame
	if get_nodes_in_group("magazine_pickups").size() != before + guards.size():
		push_error("Expected one magazine per guard")
		quit(1)
		return
	var player := current_scene.get_node("Player") as Player
	player.global_position = guards[0].global_position
	Input.action_press("interact")
	await physics_frame
	await physics_frame
	Input.action_release("interact")
	if player.pistol_magazines != 1:
		push_error("Expected to collect one spare pistol magazine")
		quit(1)
		return
	var kits := get_nodes_in_group("medkits")
	if kits.size() != 7:
		push_error("Expected one medkit per guarded area")
		quit(1)
		return
	for kit: Node2D in kits:
		player.global_position = kit.global_position
		await interact()
		if not is_instance_valid(kit):
			push_error("Full health should preserve the medkit")
			quit(1)
			return
		player.take_police_projectile_hit()
		player.take_police_projectile_hit()
		await interact()
		if player.motivation != Player.MAX_MOTIVATION or is_instance_valid(kit):
			push_error("A medkit should restore full health and disappear")
			quit(1)
			return
	print("PASS: all seven medkits heal once and remain available at full health")
	player.global_position = current_scene.get_node("ExitThreshold").global_position
	Input.action_press("move_right")
	for tick in range(30):
		await physics_frame
	Input.action_release("move_right")
	if current_scene == null or current_scene.scene_file_path != "res://scenes/level_3.tscn":
		push_error("Walking through the open exit should complete Level 2 and load Level 3")
		quit(1)
		return
	print("PASS: guard spawns, magazine drops, pickup, exit lock and transition")
	quit()

func interact() -> void:
	await physics_frame
	Input.action_press("interact")
	await physics_frame
	await physics_frame
	Input.action_release("interact")
	await process_frame

func exit_blocked() -> bool:
	var marker := current_scene.get_node("ExitThreshold") as Marker2D
	var start := marker.global_position
	var ray := PhysicsRayQueryParameters2D.create(start, start + Vector2(100, 0), 1)
	return not marker.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

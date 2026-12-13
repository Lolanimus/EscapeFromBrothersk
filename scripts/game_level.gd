class_name GameLevel
extends Node2D

## Shared behavior for every level: builds floors, walls, automatic doors and
## police posts from the layout data a subclass provides, routes police between
## areas through the doors, locks the exit until every policeman is dead, shows
## Level Complete, loads the configured next level and restarts on Backspace.
##
## A level scene needs a Player and an Enemies node. Subclasses override the
## layout methods below; every position is in world space.

const AUTOMATIC_DOOR_SCRIPT := preload("res://scripts/automatic_door.gd")
const POLICE_SCENE := preload("res://scenes/police.tscn")
const Feedback := preload("res://scripts/feedback_audio.gd")
const FLOOR_COLOR := Color(0.16, 0.19, 0.24, 1.0)
const WALL_COLOR := Color(0.42, 0.46, 0.52, 1.0)
## Level 2's tile sheet; the tile origins below match assets/tilesets/level_2.tres.
const TILE_SHEET := preload("res://assets/tilesets/Modern Russian TileSet2.png")
const TILE_SIZE := Vector2i(32, 32)
const CONCRETE_TILE := Vector2i(109, 68)
const LIGHT_CONCRETE_TILE := Vector2i(34, 66)
const LIGHT_FLOOR_TILE := Vector2i(25, 137)
const DARK_FLOOR_TILE := Vector2i(333, 59)
const WALL_TILE := Vector2i(550, 58)
const AREA_POINT_ID_OFFSET := 0
const DOOR_POINT_ID_OFFSET := 100

@export var next_level_scene: PackedScene = preload("res://scenes/next_level.tscn")

var exit_unlocked := false
var level_complete := false
var _exit_gate: StaticBody2D
var _exit_status: Label
var _transition_pending := false
var _restart_pending := false
var _entry_player_state: Dictionary = {}

var _world := Node2D.new()
var _navigation_graph := AStar2D.new()
var _area_node_ids: Dictionary = {}
var _tile_textures: Dictionary = {}


# --- Layout data, overridden by each level ---------------------------------

## Name of the node that holds the generated geometry.
func _world_name() -> String:
	return "World"


## Area id -> floor Rect2. Areas are walkable floor regions; the navigation
## graph places one waypoint at each area's center.
func _area_rects() -> Dictionary:
	return {}


## The areas that count as rooms (excludes passages).
func _room_id_list() -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(_area_rects().keys())
	return ids


## Each wall is {"name": String, "rect": Rect2}.
func _walls() -> Array[Dictionary]:
	return []


## Each door is {"position": Vector2, "rotation": float, "connects": [area_a, area_b]}.
## Rotation 0 fits a gap in a vertical wall, 90 a gap in a horizontal wall.
func _doors() -> Array[Dictionary]:
	return []


## Each post is {"name", "position", "weapon", "facing"}. weapon is pistol,
## shotgun, ak47 or katana; facing is the vision cone rotation in degrees
## (0 = up, 90 = right, 180 = down, -90 = left).
func _police_posts() -> Array[Dictionary]:
	return []


func _player_spawn() -> Vector2:
	return Vector2.ZERO


## The wall segment that blocks the exit until every policeman is dead.
func _exit_gate_rect() -> Rect2:
	return Rect2()


## Standing inside this rectangle after the exit opens completes the level.
func _exit_threshold() -> Rect2:
	return Rect2()


func _exit_status_position() -> Vector2:
	return _exit_gate_rect().position


## Texture tiled across an area's floor, or null for the flat FLOOR_COLOR.
func _floor_texture(_area_id: StringName) -> Texture2D:
	return null


## Texture laid along every wall, its height spanning the wall's thickness, or
## null for the flat WALL_COLOR.
func _wall_texture() -> Texture2D:
	return null


## Cuts one tile out of TILE_SHEET so it can repeat on its own.
func _tile_texture(tile_origin: Vector2i) -> Texture2D:
	if not _tile_textures.has(tile_origin):
		var tile := TILE_SHEET.get_image().get_region(Rect2i(tile_origin, TILE_SIZE))
		_tile_textures[tile_origin] = ImageTexture.create_from_image(tile)
	return _tile_textures[tile_origin]


# --- Level construction ------------------------------------------------------

func _ready() -> void:
	_build_navigation_graph()
	var feedback := Feedback.new()
	feedback.name = Feedback.NODE_NAME
	add_child(feedback)
	_world.name = _world_name()
	add_child(_world)
	var area_rects := _area_rects()
	for area_id: StringName in area_rects:
		_add_floor(area_id, area_rects[area_id])
	for wall: Dictionary in _walls():
		_add_wall(wall["name"], wall["rect"])
	_add_automatic_doors()
	_post_police()

	var player := get_node("Player") as CharacterBody2D
	player.position = _player_spawn()
	var run_state := get_node("/root/RunState")
	var incoming_state: Dictionary = run_state.call("take_incoming_state")
	if not incoming_state.is_empty():
		run_state.call("apply_player", player as Player, incoming_state)
	_entry_player_state = run_state.call("capture_player", player as Player)
	_add_wall("ExitGate", _exit_gate_rect())
	_exit_gate = _world.get_node("ExitGate")
	_exit_status = Label.new()
	_exit_status.name = "ExitStatus"
	_exit_status.position = _exit_status_position()
	_exit_status.text = "EXIT LOCKED"
	_world.add_child(_exit_status)


func _physics_process(_delta: float) -> void:
	var player := get_node("Player") as Player

	if not exit_unlocked:
		for policeman in get_tree().get_nodes_in_group("police"):
			if is_ancestor_of(policeman) and policeman.life_state != &"dead":
				return

		exit_unlocked = true
		_exit_status.text = "EXIT OPEN"
		_exit_gate.visible = false
		_exit_gate.get_node("CollisionShape2D").set_deferred("disabled", true)

	if not level_complete and not player.is_dead and _exit_threshold().has_point(player.global_position):
		level_complete = true

		for child in get_children():
			if child.name != Feedback.NODE_NAME:
				child.process_mode = Node.PROCESS_MODE_DISABLED
		player.release_cursor()
		Feedback.play_cue(self, &"level_complete")

		var layer := CanvasLayer.new()
		layer.name = "CompletionLayer"
		layer.layer = 10
		add_child(layer)

		var overlay := ColorRect.new()
		overlay.name = "LevelComplete"
		overlay.color = Color(0.02, 0.04, 0.08, 0.9)
		overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.add_child(overlay)

		var label := Label.new()
		label.text = "LEVEL COMPLETE\nPress a key or click to continue"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 32)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		overlay.add_child(label)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.keycode == KEY_BACKSPACE and event.pressed and not event.is_echo():
			get_viewport().set_input_as_handled()
			restart_level()
			return

	if not level_complete or _transition_pending or next_level_scene == null:
		return

	if (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed() and not event.is_echo():
		_transition_pending = true
		get_viewport().set_input_as_handled()
		call_deferred("_load_next_level")


func restart_level() -> void:
	if _restart_pending:
		return

	_restart_pending = true
	get_node("/root/RunState").call("set_incoming_state", _entry_player_state)

	var result := get_tree().reload_current_scene()

	if result != OK:
		_restart_pending = false
		push_error("Could not restart level: %s" % error_string(result))


func _load_next_level() -> void:
	var run_state := get_node("/root/RunState")
	run_state.call("set_incoming_state", run_state.call("capture_player", get_node("Player") as Player))
	var result := get_tree().change_scene_to_packed(next_level_scene)
	if result != OK:
		_transition_pending = false
		push_error("Could not load configured next level: %s" % error_string(result))


func _add_automatic_doors() -> void:
	for location: Dictionary in _doors():
		var door := Node2D.new()
		door.set_script(AUTOMATIC_DOOR_SCRIPT)
		door.position = location["position"]
		door.rotation_degrees = location["rotation"]
		_world.add_child(door)


func _post_police() -> void:
	var enemies := get_node("Enemies") as Node2D
	for post: Dictionary in _police_posts():
		var policeman := POLICE_SCENE.instantiate() as Enemy
		policeman.name = post["name"]
		policeman.position = enemies.to_local(post["position"])
		var gun := policeman.get_node("Gun") as EnemyGun
		if post["weapon"] == "katana":
			# The katana replaces the gun node, so the policeman wields it the same way.
			policeman.remove_child(gun)
			gun.free()
			gun = EnemyKatana.new()
			gun.name = "Gun"
			policeman.add_child(gun)
		gun.weapon_type = post["weapon"]
		(policeman.get_node("Vision") as Node2D).rotation_degrees = post["facing"]
		enemies.add_child(policeman)


# --- Areas and navigation ----------------------------------------------------

func get_area_id_at(global_point: Vector2) -> StringName:
	var area_rects := _area_rects()
	for area_id: StringName in area_rects:
		var area_rect: Rect2 = area_rects[area_id]
		if area_rect.has_point(global_point):
			return area_id

	return &""


func get_room_ids() -> Array[StringName]:
	return _room_id_list().duplicate()


func get_navigation_path(from_position: Vector2, target_position: Vector2) -> PackedVector2Array:
	var from_area := get_area_id_at(from_position)
	var target_area := get_area_id_at(target_position)
	if from_area == &"" or target_area == &"":
		return PackedVector2Array([from_position, target_position])
	if from_area == target_area and _has_clear_path(from_position, target_position):
		return PackedVector2Array([from_position, target_position])

	const START_POINT_ID := 1000
	const TARGET_POINT_ID := 1001
	_navigation_graph.add_point(START_POINT_ID, from_position)
	_navigation_graph.add_point(TARGET_POINT_ID, target_position)
	for point_id: int in _area_node_ids[from_area]:
		if _has_clear_path(from_position, _navigation_graph.get_point_position(point_id)):
			_navigation_graph.connect_points(START_POINT_ID, point_id)
	for point_id: int in _area_node_ids[target_area]:
		if _has_clear_path(target_position, _navigation_graph.get_point_position(point_id)):
			_navigation_graph.connect_points(TARGET_POINT_ID, point_id)

	var path := _navigation_graph.get_point_path(START_POINT_ID, TARGET_POINT_ID)
	_navigation_graph.remove_point(START_POINT_ID)
	_navigation_graph.remove_point(TARGET_POINT_ID)
	return path


func _has_clear_path(from_position: Vector2, target_position: Vector2) -> bool:
	if from_position.is_equal_approx(target_position):
		return true

	var query := PhysicsRayQueryParameters2D.create(from_position, target_position)
	query.collision_mask = 1
	var collision := get_world_2d().direct_space_state.intersect_ray(query)
	return collision.is_empty()


## One waypoint per area center and one per door; each door links the centers
## of the two areas it connects.
func _build_navigation_graph() -> void:
	var area_rects := _area_rects()
	var area_point_ids: Dictionary = {}
	var next_area_point := AREA_POINT_ID_OFFSET
	for area_id: StringName in area_rects:
		var area_rect: Rect2 = area_rects[area_id]
		_navigation_graph.add_point(next_area_point, area_rect.get_center())
		area_point_ids[area_id] = next_area_point
		_area_node_ids[area_id] = [next_area_point]
		next_area_point += 1

	var doors := _doors()
	for door_index in doors.size():
		var door: Dictionary = doors[door_index]
		var door_point := DOOR_POINT_ID_OFFSET + door_index
		_navigation_graph.add_point(door_point, door["position"])
		for area_id: StringName in door["connects"]:
			_navigation_graph.connect_points(area_point_ids[area_id], door_point)
			_area_node_ids[area_id].append(door_point)


func _add_floor(area_id: StringName, area_rect: Rect2) -> void:
	var floor_node := Polygon2D.new()
	floor_node.name = String(area_id).to_pascal_case()
	floor_node.polygon = PackedVector2Array([
		area_rect.position,
		Vector2(area_rect.end.x, area_rect.position.y),
		area_rect.end,
		Vector2(area_rect.position.x, area_rect.end.y),
	])
	var texture := _floor_texture(area_id)
	if texture:
		floor_node.texture = texture
		floor_node.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	else:
		floor_node.color = FLOOR_COLOR
	floor_node.z_index = -10
	_world.add_child(floor_node)

	var label := Label.new()
	label.position = area_rect.position + Vector2(20.0, 16.0)
	label.text = String(area_id).replace("_", " ").to_upper()
	label.z_index = -9
	_world.add_child(label)


func _add_wall(wall_name: String, wall_rect: Rect2) -> void:
	var wall := StaticBody2D.new()
	wall.name = wall_name
	wall.position = wall_rect.get_center()

	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = wall_rect.size
	collision.shape = shape
	wall.add_child(collision)

	var visual := Polygon2D.new()
	var half_size := wall_rect.size * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-half_size.x, -half_size.y),
		Vector2(half_size.x, -half_size.y),
		half_size,
		Vector2(-half_size.x, half_size.y),
	])
	var texture := _wall_texture()
	if texture:
		# Scale one tile across the wall's thickness; turn it for vertical walls.
		var thickness := minf(wall_rect.size.x, wall_rect.size.y)
		visual.texture = texture
		visual.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		visual.texture_scale = Vector2.ONE * texture.get_height() / thickness
		visual.texture_offset = Vector2(0.0, thickness * 0.5)
		if wall_rect.size.y > wall_rect.size.x:
			visual.texture_rotation = PI / 2.0
	else:
		visual.color = WALL_COLOR
	visual.z_index = -1
	wall.add_child(visual)

	_world.add_child(wall)

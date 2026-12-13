extends Node2D
## Level 4 — KP-2 detention block.
## The map, guards and pickups are all placed in level_4.tscn. This script runs
## the intro (the player walks in through the entrance door, which then locks
## behind them) and the exit door at the far end of the corridor.

## Scene loaded when the player walks through the exit door.
@export_file("*.tscn") var next_scene: String = "res://scenes/next_level.tscn"
## If true, the exit stays locked until every guard under "Enemies" is gone.
@export var require_all_enemies_dead: bool = false

@export_group("Entrance")
## Turn off to start the player inside with no walk-in.
@export var play_entrance: bool = true
## Seconds the player takes to walk from the doorway to their start spot.
@export var entrance_walk_time: float = 1.3
## Flip the walk sprite if your side-walk frames face the wrong way.
@export var entrance_flip_h: bool = false

@onready var _player: CharacterBody2D = $Player
@onready var _exit_zone: Area2D = $ExitZone
@onready var _exit_hint: Label = $ExitZone/Hint
@onready var _door_leaf: Node2D = $EntranceDoor/Leaf
@onready var _door_blocker: CollisionShape2D = $EntranceDoor/Blocker/CollisionShape2D

const DOOR_OPEN_ANGLE := -PI * 0.48

var _leaving := false


func _ready() -> void:
	_exit_zone.body_entered.connect(_on_exit_body_entered)
	_exit_zone.body_exited.connect(func(_b): _exit_hint.text = "ВЫХОД")
	if play_entrance:
		_play_entrance()
	else:
		_player.global_position = $EntranceEnd.global_position
		_door_blocker.set_deferred("disabled", false)


# --- Entrance --------------------------------------------------------------

func _play_entrance() -> void:
	_set_player_control(false)
	_player.global_position = $EntranceStart.global_position
	var skin := _player.get_node_or_null("skin") as AnimatedSprite2D
	if skin:
		skin.flip_h = entrance_flip_h
		skin.play("idle_fists_side")

	var tw := create_tween()
	tw.tween_interval(0.35)
	# door swings open into the corridor
	tw.tween_property(_door_leaf, "rotation", DOOR_OPEN_ANGLE, 0.45) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		if skin:
			skin.play("walk_side"))
	# player walks in
	tw.tween_property(_player, "global_position", $EntranceEnd.global_position, entrance_walk_time)
	tw.tween_callback(func():
		if skin:
			skin.play("idle_fists_side"))
	# door slams shut behind them
	tw.tween_property(_door_leaf, "rotation", 0.0, 0.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_finish_entrance)


func _finish_entrance() -> void:
	_door_blocker.set_deferred("disabled", false)   # the way back is locked
	_shake_camera()
	_set_player_control(true)


func _set_player_control(enabled: bool) -> void:
	_player.velocity = Vector2.ZERO
	_player.set_physics_process(enabled)
	_player.set_process(enabled)
	_player.set_process_input(enabled)
	_player.set_process_unhandled_input(enabled)


func _shake_camera() -> void:
	var cam := _player.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	var tw := create_tween()
	for i in 6:
		var strength := 5.0 * (1.0 - i / 6.0)
		tw.tween_property(cam, "offset", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, 0.03)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.04)


# --- Exit ------------------------------------------------------------------

func _on_exit_body_entered(body: Node) -> void:
	if _leaving or body != _player:
		return
	var alive := _enemies_alive()
	if require_all_enemies_dead and alive > 0:
		_exit_hint.text = "%d guard%s left" % [alive, "" if alive == 1 else "s"]
		return
	_leaving = true
	get_tree().call_deferred("change_scene_to_file", next_scene)


func _enemies_alive() -> int:
	var count := 0
	for enemy in $Enemies.get_children():
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion():
			count += 1
	return count

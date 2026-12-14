
extends HandBuiltLevel
## Level 4 — KP-2 detention block.

@export_file("*.tscn") var next_scene: String = "res://scenes/end_screen.tscn"
@export var require_all_enemies_dead: bool = false

@export_group("Entrance")
@export var play_entrance: bool = true
@export var entrance_walk_time: float = 1.3
@export var entrance_flip_h: bool = false

@onready var _player: CharacterBody2D = $Player
@onready var _exit_zone: Area2D = $ExitZone
@onready var _exit_hint: Label = $ExitZone/Hint
@onready var _door_leaf: Node2D = $EntranceDoor/Leaf
@onready var _door_blocker: CollisionShape2D = $EntranceDoor/Blocker/CollisionShape2D

const DOOR_OPEN_ANGLE := -PI * 0.48

var _leaving := false
var _boss_spawned := false
var _boss_defeated := false

@export var gengar_scene: PackedScene = preload("res://scenes/gengar_boss.tscn")


func _ready() -> void:
	super._ready()
	_exit_zone.body_entered.connect(_on_exit_body_entered)
	_exit_zone.body_exited.connect(func(_b): _exit_hint.text = "ВЫХОД")

	if play_entrance:
		_play_entrance()
	else:
		_player.global_position = $EntranceEnd.global_position
		_door_blocker.set_deferred("disabled", false)


func _process(_delta: float) -> void:
	if _boss_spawned:
		return

	if _enemies_alive() == 0:
		_spawn_gengar()


func _spawn_gengar() -> void:
	_boss_spawned = true

	if gengar_scene == null:
		push_error("Gengar scene is not assigned!")
		return

	var boss := gengar_scene.instantiate() as GengarBoss
	boss.target_path = NodePath("../Player")

	if boss == null:
		push_error("Gengar scene does not contain a GengarBoss!")
		return

	add_child(boss)
	boss.global_position = Vector2(1577, 468)
	boss.boss_defeated.connect(_on_gengar_defeated)

	print("GENGAR HAS ENTERED THE FIGHT!")


func _on_gengar_defeated() -> void:
	_boss_defeated = true
	print("GENGAR DEFEATED! EXIT UNLOCKED!")
	_exit_hint.text = "EXIT UNLOCKED!"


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

	tw.tween_property(_door_leaf, "rotation", DOOR_OPEN_ANGLE, 0.45) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tw.tween_callback(func():
		if skin:
			skin.play("walk_side")
	)

	tw.tween_property(
		_player,
		"global_position",
		$EntranceEnd.global_position,
		entrance_walk_time
	)

	tw.tween_callback(func():
		if skin:
			skin.play("idle_fists_side")
	)

	tw.tween_property(_door_leaf, "rotation", 0.0, 0.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	tw.tween_callback(_finish_entrance)


func _finish_entrance() -> void:
	_door_blocker.set_deferred("disabled", false)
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
		tw.tween_property(
			cam,
			"offset",
			Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength,
			0.03
		)

	tw.tween_property(cam, "offset", Vector2.ZERO, 0.04)


# --- Exit ------------------------------------------------------------------

func _on_exit_body_entered(body: Node) -> void:
	if _leaving or body != _player:
		return

	if not _boss_defeated:
		_exit_hint.text = "DEFEAT GENGAR FIRST!"
		return

	var alive := _enemies_alive()

	if require_all_enemies_dead and alive > 0:
		_exit_hint.text = "%d guard%s left" % [
			alive,
			"" if alive == 1 else "s"
		]
		return

	_leaving = true
	carry_player_state()
	get_tree().call_deferred("change_scene_to_file", next_scene)


func _enemies_alive() -> int:
	var count := 0

	for enemy in get_tree().get_nodes_in_group("police"):
		if enemy is Enemy and enemy.life_state != &"dead":
			if enemy.is_ancestor_of(self):
				continue

			if $Enemies.is_ancestor_of(enemy):
				count += 1

	return count

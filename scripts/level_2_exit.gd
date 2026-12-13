extends Marker2D

@onready var walls: TileMapLayer = $"../World/Walls"
@onready var door: Sprite2D = $"../World/Doors/ExitDoor"
@onready var player: Player = $"../Player"

func _physics_process(_delta: float) -> void:
	if door.visible:
		for guard in $"../Enemies".get_children():
			if guard is Enemy and guard.life_state != &"dead":
				return
		var edge := walls.local_to_map(walls.to_local(global_position)) + Vector2i(2, 0)
		for offset in range(-2, 2):
			walls.erase_cell(edge + Vector2i(0, offset))
		door.hide()
		$Status.text = "EXIT OPEN"
	var crossing := player.global_position.x >= door.global_position.x
	if not player.is_dead and crossing and absf(player.global_position.y - global_position.y) < 56.0:
		set_physics_process(false)
		owner.carry_player_state()
		get_tree().change_scene_to_file.call_deferred("res://scenes/next_level.tscn")

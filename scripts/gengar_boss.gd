class_name GengarBoss
extends Enemy

signal health_changed(current_health: int, max_health: int)
signal boss_defeated

@export var max_health: int = 10
var current_health: int


func _ready() -> void:
	super._ready()
	add_to_group("police")
	alerted.connect(_on_boss_alerted)

	current_health = max_health
	health_changed.emit(current_health, max_health)

	is_alerted = true
	alerted.emit()


func _on_boss_alerted() -> void:
	var player := get_node_or_null(target_path)
	if player == null:
		return

	var camera := player.find_child("Camera2D", true, false) as Camera2D
	if camera != null and camera.has_method("shake"):
		camera.shake(12.0, 0.6)


func take_player_projectile_hit() -> void:
	if life_state != &"living":
		return

	current_health = maxi(current_health - 1, 0)
	
	var player := get_node_or_null(target_path)
	if player != null:
		var camera := player.find_child("Camera2D", true, false) as Camera2D
		if camera != null and camera.has_method("shake"):
			camera.shake(7.0, 0.2)
	
	
	print("Gengar HP: ", current_health, "/", max_health)
	health_changed.emit(current_health, max_health)

	if current_health <= 0:
		kill_permanently()


## Any death counts as defeating the boss, not only running out of health to
## gunfire, so the exit unlocks after a katana kill too.
func kill_permanently() -> void:
	if life_state == &"dead":
		return
	super.kill_permanently()
	print("GENGAR DEFEATED!")
	boss_defeated.emit()

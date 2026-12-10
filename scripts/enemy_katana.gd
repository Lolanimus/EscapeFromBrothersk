class_name EnemyKatana
extends EnemyGun
## A policeman's katana. It takes the place of the Gun node, so the policeman
## aims and pulls the trigger exactly as with a gun: alerted, with a clear line
## to the player. It only swings once the player has stayed within reach for
## the windup, and one swing kills the player.

const Feedback := preload("res://scripts/feedback_audio.gd")
const KATANA_TEXTURE := preload("res://assets/sprites/weapon/Katana.png")
const SWING_ARC := deg_to_rad(110.0)

@export_range(0.0, 300.0, 1.0) var reach: float = 70.0
## Seconds the player must stay in reach before a swing lands.
@export_range(0.0, 5.0, 0.01) var windup: float = 0.35
@export_range(0.0, 10.0, 0.01) var swing_cadence: float = 0.8

var _windup_remaining := 0.0


func _init() -> void:
	weapon_type = "katana"
	sprite_points_left = false


func _ready() -> void:
	if get_node_or_null("Sprite") == null:
		var blade := Sprite2D.new()
		blade.name = "Sprite"
		blade.texture = KATANA_TEXTURE
		blade.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		blade.position = Vector2(22.0, 0.0)
		blade.scale = Vector2(0.075, 0.075)
		add_child(blade)
		sprite = blade
	super()
	_windup_remaining = windup


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	var target := _target()
	if not _trigger_held or target == null or global_position.distance_to(target.global_position) > reach:
		_windup_remaining = windup
		return

	_windup_remaining = maxf(_windup_remaining - delta, 0.0)
	if is_zero_approx(_windup_remaining) and is_zero_approx(_cooldown):
		fire()
		_cooldown = swing_cadence


## Swings at the player; the policeman only pulls the trigger with a clear line.
func fire() -> void:
	Feedback.play_cue(self, &"katana_swing", global_position)
	if sprite != null:
		sprite.rotation = -SWING_ARC * 0.5
		create_tween().tween_property(sprite, "rotation", SWING_ARC * 0.5, 0.12)
	var target := _target()
	if target != null and target.has_method("take_police_katana_hit"):
		target.take_police_katana_hit()


func _target() -> Node2D:
	var policeman := get_parent() as Enemy
	return policeman.target if policeman != null else null


extends Camera2D

@export_range(0.0, 500.0, 1.0) var look_ahead_distance: float = 80.0
@export_range(0.1, 30.0, 0.1) var look_ahead_response: float = 8.0

var _target_offset := Vector2.ZERO
var _shake_strength: float = 0.0
var _shake_decay: float = 0.0


func _input(event: InputEvent) -> void:
	if event is not InputEventMouseMotion:
		return

	var mouse_motion := event as InputEventMouseMotion
	var viewport_center: Vector2 = get_viewport_rect().size * 0.5
	var cursor_offset: Vector2 = mouse_motion.position - viewport_center
	_target_offset = cursor_offset.limit_length(look_ahead_distance)


func shake(strength: float, duration: float) -> void:
	_shake_strength = maxf(_shake_strength, strength)
	_shake_decay = strength / maxf(duration, 0.01)


func _process(delta: float) -> void:
	var blend := 1.0 - exp(-look_ahead_response * delta)
	var look_offset := offset.lerp(_target_offset, blend)

	if _shake_strength > 0.1:
		var shake_offset := Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
		offset = look_offset + shake_offset
		_shake_strength = maxf(_shake_strength - _shake_decay * delta, 0.0)
	else:
		_shake_strength = 0.0
		offset = look_offset

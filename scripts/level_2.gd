extends Node2D

## Level 2 is hand-built rather than a GameLevel, so it takes the run state
## carried in from Level 1 itself, restarts from that entry state and adds the
## FeedbackAudio node that gameplay sounds play through.

const Feedback := preload("res://scripts/feedback_audio.gd")

var _entry_player_state: Dictionary = {}
var _restart_pending := false


func _ready() -> void:
	var feedback := Feedback.new()
	feedback.name = Feedback.NODE_NAME
	add_child(feedback)

	var player := get_node("Player") as Player
	var run_state := get_node("/root/RunState")
	var incoming_state: Dictionary = run_state.call("take_incoming_state")
	if not incoming_state.is_empty():
		run_state.call("apply_player", player, incoming_state)
	_entry_player_state = run_state.call("capture_player", player)


func restart_level() -> void:
	if _restart_pending:
		return

	_restart_pending = true
	get_node("/root/RunState").call("set_incoming_state", _entry_player_state)

	var result := get_tree().reload_current_scene()

	if result != OK:
		_restart_pending = false
		push_error("Could not restart level: %s" % error_string(result))


## Hands the player's current state to whichever level loads next.
func carry_player_state() -> void:
	var run_state := get_node("/root/RunState")
	run_state.call("set_incoming_state", run_state.call("capture_player", get_node("Player") as Player))

extends Node

## Shared player state passed between levels and reused as each level's entry checkpoint.

var _incoming_state: Dictionary = {}
var _has_incoming_state := false


func capture_player(player: Player) -> Dictionary:
	return {
		"carried_ranged_weapon": player.carried_ranged_weapon,
		"carried_melee_weapon": player.carried_melee_weapon,
		"active_weapon": player.active_weapon,
		"loaded_rounds": player.get_carried_ranged_loaded_rounds(),
		"pistol_magazines": player.pistol_magazines,
		"shotgun_magazines": player.shotgun_magazines,
		"ak47_magazines": player.ak47_magazines,
		"motivation": player.motivation,
	}


func apply_player(player: Player, state: Dictionary) -> void:
	player.restore_run_state(state)


func set_incoming_state(state: Dictionary) -> void:
	_incoming_state = state.duplicate(true)
	_has_incoming_state = true


func clear_incoming_state() -> void:
	_incoming_state = {}
	_has_incoming_state = false


func take_incoming_state() -> Dictionary:
	if not _has_incoming_state:
		return {}
	_has_incoming_state = false
	var state := _incoming_state
	_incoming_state = {}
	return state

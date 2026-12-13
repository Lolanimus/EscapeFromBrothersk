extends Control

@export_file("*.tscn") var game_scene_path := "res://scenes/level_1.tscn"

@onready var play_button: Button = %PlayButton


func _ready() -> void:
	play_button.grab_focus()


func _on_play_button_pressed() -> void:
	get_node("/root/RunState").call("clear_incoming_state")
	get_tree().change_scene_to_file(game_scene_path)


func _on_quit_button_pressed() -> void:
	get_tree().quit()

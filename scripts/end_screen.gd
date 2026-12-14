extends Control

## Shown after Level 4: the player has escaped the prison. Offers a way back to
## the main menu for a new run, or out of the game.

@export_file("*.tscn") var main_menu_path := "res://scenes/main_menu.tscn"

@onready var main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	# The run is over, so nothing carries into whatever is played next.
	get_node("/root/RunState").call("clear_incoming_state")
	main_menu_button.grab_focus()


func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file(main_menu_path)


func _on_quit_button_pressed() -> void:
	get_tree().quit()

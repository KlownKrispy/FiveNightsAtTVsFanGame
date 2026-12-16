extends Control


func _on_continue_button_pressed() -> void:
	pass # Replace with function body.

func _on_new_game_button_pressed() -> void:
	get_tree().change_scene_to_packed(Night.get_current_night().nightScene)

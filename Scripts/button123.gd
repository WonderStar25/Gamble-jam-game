extends Button


func _on_button_up() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

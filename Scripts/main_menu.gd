extends Control


func _on_play_button_up() -> void:
	if Global.first_time:
		get_tree().change_scene_to_file("res://Scenes/comic_scene.tscn")
	else:
		get_tree().change_scene_to_file("res://Scenes/battleground.tscn")


func _on_options_button_up() -> void:
	$Background/Settings_menu.show()

func _on_full_name_button_up() -> void:
	$Background/Full_name/Full_name.show()

func _on_play_mouse_entered() -> void:
	$Hover.play()

func _on_options_mouse_entered() -> void:
	$Hover.play()

func _on_full_name_mouse_entered() -> void:
	$Hover.play()

func _on_button_button_up() -> void:
	$Background/Full_name/Full_name.hide()

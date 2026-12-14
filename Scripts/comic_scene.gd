extends Control

var page = 0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("enter"):
		if page == 11:
			get_tree().change_scene_to_file("res://Scenes/battleground.tscn")
			return
		page += 1
		var page2 = get_node("Polygon2D%s" % page)
		page2.hide()

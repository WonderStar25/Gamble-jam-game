extends Panel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if $"../Settings_menu".visible == false:
		show()


func _on_button_button_up() -> void:
	hide()
	$"../Settings_menu".show()


func _on_button_2_button_up() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_button_3_button_up() -> void:
	get_tree().paused = !get_tree().paused
	$"..".hide()

extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()

func toggle_pause():
	if Global.can_pause == true:
		get_tree().paused = !get_tree().paused
		if get_tree().paused == true:
			$Pause_menu.show()
		else:
			$Pause_menu.hide()

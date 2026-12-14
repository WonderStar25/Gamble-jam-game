extends ProgressBar
@onready var bg = $"../../.."
var joker: Node = null

func _ready() -> void:
	max_value = 100
	value = 100

func _process(_delta: float) -> void:
	if not is_instance_valid(joker):
		joker = get_tree().get_first_node_in_group("joker")
		if joker != null:
			max_value = joker.health
	if is_instance_valid(joker):
		value = joker.health
	else:
		max_value = bg.wave_costmax
		value = bg.wave_progress

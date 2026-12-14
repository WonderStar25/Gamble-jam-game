extends Label
@onready var battleground: Node2D = $"../../.."

func _process(delta: float) -> void:
	if battleground.boss == true:
		text = "BOSS"
	else:
		text = "WAVE %d" % battleground.wave

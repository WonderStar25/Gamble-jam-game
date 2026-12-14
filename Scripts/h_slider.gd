extends HSlider

@export var audio_bus_name: String
@export_range(0.0, 1.0, 0.01) var default_volume: float = 0.5

static var initialized_buses := {}

var audio_bus_id: int

func _ready() -> void:
	audio_bus_id = AudioServer.get_bus_index(audio_bus_name)
	if audio_bus_id == -1:
		push_warning("Audio bus not found: " + audio_bus_name)
		return

	if not initialized_buses.has(audio_bus_name):
		initialized_buses[audio_bus_name] = true
		AudioServer.set_bus_volume_db(audio_bus_id, linear_to_db(default_volume))
	set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(audio_bus_id)))

func _on_h_slider_value_changed(new_value: float) -> void:
	if audio_bus_id == -1:
		return
	AudioServer.set_bus_volume_db(audio_bus_id, linear_to_db(new_value))

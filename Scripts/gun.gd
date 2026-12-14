extends AnimatedSprite2D

@onready var marker: Marker2D = $Marker2D
var can_shoot = true
@export var fire_rate: float = 0.1
const BULLET = preload("uid://l7hs2cp671tq")
var damage = 1
var speed = 1000
var scale2 = 0.2
var bullets := 1
@onready var markers: Array[Marker2D] = [$Marker2D3, $Marker2D2, $Marker2D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("Gun")

func _process(delta: float) -> void:
	pass

func shoot() -> void:
	if not can_shoot:
		return
	can_shoot = false
	var dir = (get_global_mouse_position() - marker.global_position).normalized()
	for i in bullets:
		var m = markers[i]
		var new_bullet = BULLET.instantiate()
		new_bullet.damage = damage
		new_bullet.speed = speed
		new_bullet.scale = Vector2.ONE * scale2
		new_bullet.position = m.global_position
		new_bullet.target_position = dir
		Global.ground.add_child(new_bullet)
		$"../../Shot".play()
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true

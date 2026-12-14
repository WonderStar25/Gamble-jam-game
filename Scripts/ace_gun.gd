extends AnimatedSprite2D

@onready var marker: Marker2D = $Marker2D
var can_shoot = false
@export var fire_rate: float = 0.7
@onready var player = $"../../Player"
const BULLET = preload("uid://l7hs2cp671tq")
const BULLET_ACE_SNIPER = preload("uid://l4h6arqfai81")
const BULLET_ACE = preload("uid://d154x72snjyuf")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	can_shoot = true

func _process(delta: float) -> void:
	pass

func shoot() -> void:
	if not is_instance_valid(Global.player) or not can_shoot or global_position.distance_to(player.global_position) > 350:
		return
	can_shoot = false
	var new_bullet = BULLET.instantiate()
	new_bullet.collision_layer = 0
	new_bullet.set_collision_layer_value(5, true)
	if $"..".ace == 1:
		new_bullet.speed = 400
		new_bullet.despawn_time = 4.0
		new_bullet.get_node("Sprite2D").texture = BULLET_ACE
		if $"..".change == 1:
			new_bullet.damage = 2
		elif $"..".change == 2:
			new_bullet.speed = 600
	else:
		new_bullet.speed = 800
		new_bullet.despawn_time = 3.0
		new_bullet.get_node("Sprite2D").texture = BULLET_ACE_SNIPER
		if $"..".change == 1:
			new_bullet.damage = 2
		elif $"..".change == 2:
			new_bullet.speed = 1000
			new_bullet.despawn_time = 2.5
	new_bullet.position = marker.global_position
	new_bullet.target_position = (player.global_position - marker.global_position).normalized()
	Global.ground.add_child(new_bullet) 
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true

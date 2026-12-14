extends CharacterBody2D
class_name Bullet

@export var speed : int = 300
var target_position
@export var despawn_time := 1.0
@export var damage = 1
@onready var player = get_tree().get_first_node_in_group("Player")

func _ready() -> void:
	rotation = target_position.angle()
	despawn()


func _physics_process(delta: float) -> void:
	velocity = target_position * speed
	
	move_and_slide()

func despawn() -> void:
	await get_tree().create_timer(despawn_time, false).timeout
	queue_free()

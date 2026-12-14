extends CharacterBody2D
class_name Slam

@export var speed : int = 850
var target_position
@export var despawn_time := 4.0
@export var damage = 2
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

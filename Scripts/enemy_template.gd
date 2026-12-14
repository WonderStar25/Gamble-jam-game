extends CharacterBody2D


@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar
@onready var hitbox: Area2D = $Hitbox
@onready var player = $"../Player"
@export var speed = 100
@onready var anim = $AnimatedSprite2D
@onready var ground = $".."
var distance : float = 200.0
var target :  Vector2
var waiting := false
@onready var markers: Array[Marker2D] = [$Marker2D3, $Marker2D2, $Marker2D]
@onready var marker: Marker2D = $Marker2D
const BULLET_DIE = preload("uid://bp3dfdd3dl7fd")
const BULLET = preload("uid://l7hs2cp671tq")
var aiming := false




var health: float:
	get:
		return texture_progress_bar.value


func _ready() -> void:
	add_to_group("joker")
	connect_signals()
	anim.play("idle")


func _physics_process(delta: float) -> void:
	if aiming:
		look_at(player.global_position)
	if waiting:
		return
	if global_position.distance_to(target) <= speed * delta:
		walk()
		return
	velocity = global_position.direction_to(target) * speed
	move_and_slide()


func connect_signals():
	hitbox.connect("body_entered", decrease_hp)
	texture_progress_bar.connect("value_changed", healthbar_changed)


func decrease_hp(body: Node2D) -> void:
	if body is Bullet:
		texture_progress_bar.value -= body.damage
		body.queue_free()


func healthbar_changed(value : float) -> void:
	if value == 0:
		joker_death()

func walk()-> void:
	waiting = true
	velocity = Vector2.ZERO
	await get_tree().create_timer(1.0).timeout
	attack()
	target = owner.get_random_point()
	waiting = false

func joker_death():
	pass

func shoot():
	var dir = (player.global_position - marker.global_position).normalized()
	for i in 3:
		var m = markers[i]
		var new_bullet = BULLET.instantiate()
		new_bullet.damage = 1
		new_bullet.speed = 600
		new_bullet.position = m.global_position
		new_bullet.target_position = dir
		new_bullet.get_node("Sprite2d").texture = BULLET_DIE
		Global.ground.add_child(new_bullet)


func ground_slam():
		var dir = (player.global_position - marker.global_position).normalized()
		


func attack() -> void:
	if aiming:
		return
	var start_rotation := rotation
	aiming = true
	await get_tree().create_timer(0.25).timeout
	
	shoot()
	await get_tree().create_timer(0.25).timeout
	aiming = false
	rotation = start_rotation

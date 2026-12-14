extends CharacterBody2D


@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar
@onready var hitbox: Area2D = $Hitbox
@onready var player = $"../Player"
@export var speed = 800
@onready var anim = $AnimatedSprite2D
@onready var ground = $".."
@onready var tornado: Node2D = $tornado
var distance : float = 200.0
var waiting := false
@onready var marker2: Marker2D = $Marker2D
const BULLET_JOKER = preload("uid://kfqhhv0wyqab")
const BULLET_JOKER_4 = preload("uid://dxs0i4hkh83i3")
const BULLET_JOKER_3 = preload("uid://c101kbgyokxie")
const BULLET_JOKER_2 = preload("uid://djyb18sdedo6")
const BULLET_JOKER_5 = preload("uid://dtyp6an8ys2g7")
const BULLET = preload("uid://l7hs2cp671tq")
const GROUND_SLAM = preload("uid://83yep7llrpe0")
const EXPLOSION = preload("uid://fk2e226ny50o")
var aiming := false
var rng = RandomNumberGenerator.new()
var target : Vector2
var active := false
var tornadoing := false
var speed2 := 3
var attack_count := 0
var dead := false




var health: float:
	get:
		return texture_progress_bar.value


func _ready() -> void:
	add_to_group("joker")
	connect_signals()
	anim.play("idle")


func _physics_process(delta: float) -> void:
	if tornadoing:
		tornado.rotation += speed2 * delta
	if not active:
		return
	if aiming:
		face(player.global_position.x - global_position.x)
	if waiting:
		return
	if global_position.distance_to(target) <= speed * delta:
		walk()
		return
	velocity = global_position.direction_to(target) * speed
	face(velocity.x)
	anim.play("walk")
	move_and_slide()


func connect_signals():
	hitbox.connect("body_entered", decrease_hp)
	texture_progress_bar.connect("value_changed", healthbar_changed)


func decrease_hp(body: Node2D) -> void:
	if body is Bullet:
		texture_progress_bar.value -= body.damage
		body.queue_free()
		var damage_indic = Label.new()
		var offset = Vector2(randf_range(-50, 50), -80)
		damage_indic.text = "-%s" % body.damage
		damage_indic.add_theme_font_size_override("font_size", 36)
		damage_indic.modulate = Color.RED
		damage_indic.position = Global.ground.to_local(global_position + offset)
		Global.ground.add_child(damage_indic)
		var tween = get_tree().create_tween()
		tween.tween_property(damage_indic, "modulate:a", 0, 0.67)
		await  tween.finished
		damage_indic.queue_free()


func healthbar_changed(value : float) -> void:
	if value <= 0:
		hitbox.set_deferred("monitoring", false)
		joker_death()

func walk() -> void:
	waiting = true
	velocity = Vector2.ZERO
	anim.play("idle")
	await get_tree().create_timer(0.3).timeout
	if dead:
		return
	await attack()
	if dead:
		return
	attack_count += 1
	if attack_count >= 6:
		attack_count = 0
		await tornado_action()
		if dead:
			return
	target = ground.get_random_point()
	waiting = false

func joker_death():
	if dead:
		return
	dead = true
	set_physics_process(false)
	velocity = Vector2.ZERO
	aiming = false
	tornadoing = false
	hitbox.set_deferred("monitoring", false)
	set_deferred("collision_layer", 0)
	anim.play("death")
	for i in 10:
		var explosion = EXPLOSION.instantiate()
		var offset = Vector2(randf_range(-50, 50), randf_range(-50, 50))
		explosion.position = Global.ground.to_local(global_position + offset)
		explosion.scale = Vector2(0.3, 0.3)
		$"../Boom".play()
		Global.ground.add_child(explosion)
		await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file("res://Scenes/game_done_menu.tscn")


func shoot():
	var m = marker2
	var new_bullet = BULLET.instantiate()
	new_bullet.collision_layer = 0
	new_bullet.set_collision_layer_value(5, true)
	new_bullet.damage = 1
	new_bullet.speed = 1100
	new_bullet.scale = Vector2(0.6, 0.6)
	new_bullet.position = m.global_position
	new_bullet.get_node("Sprite2D").texture = BULLET_JOKER_5
	$AnimatedSprite2D.play("shoot")
	await $AnimatedSprite2D.animation_finished
	var dir = (player.global_position - marker2.global_position).normalized()
	new_bullet.target_position = dir
	Global.ground.add_child(new_bullet)


func ground_slam():
	var slam = GROUND_SLAM.instantiate()
	slam.position = marker2.global_position
	$AnimatedSprite2D.play("earthquake")
	await $AnimatedSprite2D.animation_finished
	var dir = (player.global_position - marker2.global_position).normalized()
	slam.target_position = dir
	Global.ground.add_child(slam)


func attack() -> void:
	if aiming:
		return
	var start_rotation := rotation
	aiming = true
	await get_tree().create_timer(0.1).timeout
	if dead:
		return
	match randi_range(1, 2):
		1:
			shoot()
		2:
			ground_slam()
	await $AnimatedSprite2D.animation_finished
	if dead:
		return
	anim.play("idle")
	aiming = false
	rotation = start_rotation

func activate() -> void:
	target = ground.get_random_point()
	active = true

func tornado_action():
	if tornadoing:
		return
	tornadoing = true
	await get_tree().create_timer(0.3).timeout
	anim.play("tornado")
	for n in 25:
		for marker in tornado.get_children():
			var bullet = BULLET.instantiate()
			bullet.damage = 1
			match rng.randi_range(1, 4):
				1:
					bullet.get_node("Sprite2D").texture = BULLET_JOKER
				2:
					bullet.get_node("Sprite2D").texture = BULLET_JOKER_2
				3:
					bullet.get_node("Sprite2D").texture = BULLET_JOKER_3
				4:
					bullet.get_node("Sprite2D").texture = BULLET_JOKER_4
			bullet.collision_layer = 0
			bullet.set_collision_layer_value(5, true)
			bullet.despawn_time = 4.0
			bullet.speed = 500
			bullet.global_position = marker.global_position
			bullet.target_position = global_position.direction_to(marker.global_position)
			get_tree().current_scene.add_child(bullet)
		await get_tree().create_timer(0.3).timeout
		if dead:
			return
	tornadoing = false
	rotation = 0.0
	anim.play("idle")

func face(dir_x: float) -> void:
	if dir_x == 0:
		return
	anim.flip_h = dir_x < 0
	marker2.position.x = abs(marker2.position.x) * sign(dir_x)

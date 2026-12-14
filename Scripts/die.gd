extends CharacterBody2D

var roll2 := 60
@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar
@onready var hitbox: Area2D = $Hitbox
@onready var player = $"../Player"
@export var speed = 100
@onready var anim = $AnimatedSprite2D
const BULLET = preload("uid://l7hs2cp671tq")
const EXPLOSION = preload("uid://fk2e226ny50o")
@onready var boom: Node2D = $Boom
var exploding: bool = false
var change = 0
var can_move := false
const BULLET_DIE = preload("uid://bp3dfdd3dl7fd")


var rng = RandomNumberGenerator.new()


func _ready() -> void:
	anim.play("spawn")
	await anim.animation_finished
	hitbox.set_deferred("monitoring", true)
	can_move = true
	die_change()
	connect_signals()
	anim.play("idle")


func _physics_process(delta: float) -> void:
	walk()
	move_and_slide()


func connect_signals():
	hitbox.connect("body_entered", decrease_hp)
	texture_progress_bar.connect("value_changed", healthbar_changed)


func decrease_hp(body: Node2D) -> void:
	if body is Bullet:
		texture_progress_bar.value -= body.damage
		body.queue_free()
		var damage_indic = Label.new()
		var offset = Vector2(randf_range(-50, 50), -35)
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
	if value == 0:
		$"..".wave_progress -= 2
		hitbox.set_deferred("monitoring", false)
		boomm()


func walk():
	if not is_instance_valid(Global.player) or exploding or not can_move:
		return
	var distance = global_position.distance_to(player.global_position)
	var direction = global_position.direction_to(player.global_position)
	if distance > 150:
		velocity = direction * speed
		anim.play("walk")
	else:
		velocity = Vector2.ZERO
		$"..".wave_progress -= 2
		boomm()

func boomm():
	exploding = true
	anim.play("boom")
	await anim.animation_finished
	for marker in boom.get_children():
		var bullet = BULLET.instantiate()
		bullet.get_node("Sprite2D").texture = BULLET_DIE
		bullet.collision_layer = 0
		bullet.set_collision_layer_value(5, true)
		bullet.despawn_time = 4.0
		if change == 1:
			bullet.speed = 400
			bullet.damage = 2
		elif change == 2:
			bullet.speed = 600
			bullet.despawn_time = 3.0
		else:
			bullet.speed = 400
		bullet.global_position = marker.global_position
		bullet.target_position = global_position.direction_to(marker.global_position)
		get_tree().current_scene.add_child(bullet)
	var explosion = EXPLOSION.instantiate()
	explosion.position = Global.ground.to_local(global_position)
	explosion.animation_finished.connect(explosion.queue_free)
	$"../Boom".play()
	Global.ground.add_child.call_deferred(explosion)
	queue_free()

func die_change():
	if $"..".wave >= 7:
		$TextureProgressBar.value += 3
	if roll2 <= 20:
		$AnimatedSprite2D.modulate = Color(1.0, 0.6, 0.6)
		change = 1
		scale = Vector2(1.1, 1.1)
		$TextureProgressBar.value += 2
	if 20 < roll2 and roll2 <= 40:
		$AnimatedSprite2D.modulate = Color(0.6, 0.6, 1.0)
		change = 2
		speed = 150

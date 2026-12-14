extends CharacterBody2D

var roll2 := 60
@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar
@onready var hitbox: Area2D = $Hitbox
@onready var player = $"../Player"
@export var speed = 100
@onready var anim = $AnimatedSprite2D
@onready var gun = $AGun
@export var orbit_radius: float = 50.0
@export var dis = 300
@export var cost = 3
@export var ace = 1
const EXPLOSION = preload("uid://fk2e226ny50o")
var can_move := false
var change = 0


func _ready() -> void:
	anim.play("spawn")
	await anim.animation_finished
	if ace == 1:
		gun.play("ace_idle")
	else:
		gun.play("ace_sniper_idle")
	gun.show()
	hitbox.set_deferred("monitoring", true)
	can_move = true
	enemy_change()
	connect_signals()
	anim.play("idle")


func _physics_process(delta: float) -> void:
	walk()
	move_and_slide()
	update_weapon_orbit()
	if can_move:
		$AGun.shoot()



func connect_signals():
	hitbox.connect("body_entered", decrease_hp)
	texture_progress_bar.connect("value_changed", healthbar_changed)


func decrease_hp(body: Node2D) -> void:
	if body is Bullet:
		texture_progress_bar.value -= body.damage
		body.queue_free()
		var damage_indic = Label.new()
		var offset = Vector2(randf_range(-50, 50), -60)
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
		$"..".wave_progress -= cost
		var explosion = EXPLOSION.instantiate()
		explosion.position = Global.ground.to_local(global_position)
		explosion.animation_finished.connect(explosion.queue_free)
		$"../Boom".play()
		Global.ground.add_child.call_deferred(explosion)
		queue_free()


func walk():
	if not is_instance_valid(Global.player) or not can_move:
		return
	var distance = global_position.distance_to(player.global_position)
	var direction = global_position.direction_to(player.global_position)
	if distance > dis:
		velocity = direction * speed
		anim.play("walk")
	else:
		velocity = Vector2.ZERO
		anim.play("idle")

func update_weapon_orbit():
	if not is_instance_valid(Global.player):
		return
	var direction = (player.global_position - global_position).normalized()
	$AGun.global_position = global_position + (direction * orbit_radius)
	$AGun.look_at(player.global_position)
	if direction.x < 0:
		$AGun.flip_v = true
	else:
		$AGun.flip_v = false

func enemy_change():
	if $"..".wave >= 7:
		$TextureProgressBar.value += 3
	if roll2 == null:
		return
	if roll2 <= 20:
		$AnimatedSprite2D.modulate = Color(1.0, 0.6, 0.6)
		change = 1
		scale = Vector2(1.1, 1.1)
		$TextureProgressBar.value += 3
	if 20 < roll2 and roll2 <= 40:
		$AnimatedSprite2D.modulate = Color(0.6, 0.6, 1.0)
		speed = 150
		change = 2

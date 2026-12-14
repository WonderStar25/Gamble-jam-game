extends CharacterBody2D

class_name Chip

var roll2 := 60
@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar
@onready var hitbox: Area2D = $Hitbox
@onready var player = $"../Player"
@export var speed = 250
@export var damage = 1
@export var pause_time: float = 1.8
const EXPLOSION = preload("uid://fk2e226ny50o")
var rotation_speed: float = 7
var paused: bool = false
@onready var sprite = $AnimatedSprite2D2
@onready var sprite2 = $AnimatedSprite2D
@export var orbit_radius: float = 35.0
var can_move := false
@export var ghost_time: float = 2.0


func _ready() -> void:
	chip_change()
	connect_signals()
	sprite.play("spawn")
	await sprite.animation_finished
	hitbox.set_deferred("monitoring", true)
	sprite2.show()
	can_move = true
	sprite.play("idle")


func _physics_process(delta: float) -> void:
	if can_move and not paused:
		rotation += rotation_speed * delta
	roll()
	move_and_slide()
	for i in get_slide_collision_count():
		var collider = get_slide_collision(i).get_collider()
		if collider == player and not paused:
			player.decrease_hp(self)
			pause()
			ghost()
	update_woosh_orbit()


func connect_signals():
	hitbox.connect("body_entered", on_hitbox_entered)
	texture_progress_bar.connect("value_changed", healthbar_changed)


func on_hitbox_entered(body: Node2D) -> void:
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


func pause() -> void:
	if paused:
		return
	paused = true
	await get_tree().create_timer(pause_time, false).timeout
	if not is_inside_tree():
		return
	paused = false


func healthbar_changed(value: float) -> void:
	if value <= 0:
		$"..".wave_progress -= 2
		var explosion = EXPLOSION.instantiate()
		explosion.position = Global.ground.to_local(global_position)
		explosion.animation_finished.connect(explosion.queue_free)
		$"../Boom".play()
		Global.ground.add_child.call_deferred(explosion)
		queue_free()


func roll():
	if not can_move:
		velocity = Vector2.ZERO
		return
	if paused or not is_instance_valid(player):
		velocity = Vector2.ZERO
		sprite2.play("default")
		return
	sprite2.play("woosh")
	var direction = global_position.direction_to(player.global_position)
	velocity = direction * speed

func update_woosh_orbit():
	if is_instance_valid(player):
		var player_pos = player.global_position
		var direction = (player_pos - sprite2.global_position).normalized()
		sprite2.global_position = global_position - (direction * orbit_radius)
		sprite2.look_at(player_pos)
		if direction.x < 0:
			sprite2.flip_v = true
		else:
			sprite2.flip_v = false

func chip_change():
	if $"..".wave >= 7:
		$TextureProgressBar.value += 3
	if roll2 <= 20:
		sprite.modulate = Color(1.0, 0.6, 0.6)
		scale = Vector2(1.1, 1.1)
		speed = 220
		damage = 2
		$TextureProgressBar.value += 3
	if 20 < roll2 and roll2 <= 40:
		sprite.modulate = Color(0.6, 0.6, 1.0)
		speed = 280

func ghost() -> void:
	add_collision_exception_with(player)
	player.add_collision_exception_with(self)
	await get_tree().create_timer(ghost_time, false).timeout
	if is_instance_valid(player):
		remove_collision_exception_with(player)
		player.remove_collision_exception_with(self)

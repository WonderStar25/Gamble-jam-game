extends CharacterBody2D


@export var speed = 350
@export var health: int = 6
@onready var hitbox = $Hitbox
var health2: int = 6
var invincible: bool = false
var bounds1 = Vector2(-1250.0, -1300.0)
var bounds2 = Vector2(1260.0, 1250.0)
@export var orbit_radius: float = 35.0
@onready var health_bar: TextureProgressBar = $"../CanvasLayer/Control/Health_bar"
@export var roll_speed: float = 400.0
@export var roll_time: float = 0.7
var rolling: bool = false
var roll_direction: Vector2 = Vector2.ZERO
var can_roll := true
var current_dir = "NONE"

func _ready():
	add_to_group("Player")
	$AnimatedSprite2D.play("idle_down")
	Global.player = self
	connect_signals()

func _physics_process(delta: float) -> void:
	player_movement(delta)
	invincibility_frames()
	global_position = global_position.clamp(bounds1, bounds2)
	update_weapon_orbit()
	if Input.is_action_pressed("left_click") and not rolling:
		get_node("Gun").shoot()


func player_movement(delta):
	var input_direction = Input.get_vector("left", "right", "up", "down")
	if Input.is_action_just_pressed("right_click"):
		roll()
	var diffrence: Vector2 = get_global_mouse_position() - global_position
	if abs(diffrence.x) > abs(diffrence.y):
		if diffrence.x > 0:
			current_dir = "RIGHT"
		else:
			current_dir = "LEFT"
	else:
		if diffrence.y > 0:
			current_dir = "DOWN"
		else:
			current_dir = "UP"
	
	if rolling:
		velocity = roll_direction * roll_speed
		$AnimatedSprite2D.play("roll")
	else:
		velocity = input_direction * speed
		if input_direction != Vector2.ZERO:
			play_anim(1)
		else:
			play_anim(0)
	move_and_slide()


func play_anim(movement):
	var dir = current_dir
	var anim = $AnimatedSprite2D
	if dir == "RIGHT":
		anim.flip_h = true
		if movement == 1:
			anim.play("walk_side")
		else:
			anim.play("idle_side")
	if dir == "LEFT":
		anim.flip_h = false
		if movement == 1:
			anim.play("walk_side")
		else:
			anim.play("idle_side")
	if dir == "DOWN":
		if movement == 1:
			anim.play("walk_down")
		else:
			anim.play("idle_down")
	if dir == "UP":
		if movement == 1:
			anim.play("walk_up")
		else:
			anim.play("idle_up")


func invincibility_frames():
	if health2 > health:
		health2 = health
		invincible = true
		hitbox.set_deferred("monitoring", false)
		var tween = get_tree().create_tween()
		for i in range(3):
			tween.tween_property($AnimatedSprite2D, "modulate:a", 0.3, 0.3)
			tween.tween_property($AnimatedSprite2D, "modulate:a", 1.0, 0.3)
		await tween.finished
		hitbox.set_deferred("monitoring", true)
		invincible = false


func update_weapon_orbit():
	var mouse_pos = get_global_mouse_position()
	var direction = (mouse_pos - global_position).normalized()
	$Gun.global_position = global_position + (direction * orbit_radius)
	$Gun.look_at(mouse_pos)
	if direction.x < 0:
		$Gun.flip_v = true
	else:
		$Gun.flip_v = false


func connect_signals():
	hitbox.connect("body_entered", decrease_hp)
	health_bar.connect("value_changed", healthbar_changed)


func healthbar_changed(value: float) -> void:
	if value <= 0:
		get_tree().paused = true
		Global.can_pause = false
		$AnimatedSprite2D.play("death")
		await $AnimatedSprite2D.animation_finished
		$"../CanvasLayer/Control/Death_screen".show()


func decrease_hp(body: Node2D) -> void:
	if body is Bullet:
		var bullet := body as Bullet
		health -= bullet.damage
		health_bar.value = health
		bullet.queue_free()
	if body is Slam:
		var slam := body as Slam
		health -= slam.damage
		health_bar.value = health
		slam.queue_free()
	if body is Chip:
		if invincible:
			return
		var chip := body as Chip
		health -= chip.damage
		health_bar.value = health

func roll() -> void:
	if can_roll == false:
		return
	if rolling:
		return
	var input_dir := Input.get_vector("left", "right", "up", "down")
	if input_dir == Vector2.ZERO:
		return
	$AnimatedSprite2D.play("roll")
	$Gun.hide()
	hitbox.set_deferred("monitoring", false)
	var angle := snappedf(input_dir.angle(), PI / 4.0) 
	roll_direction = Vector2.from_angle(angle)
	rolling = true
	$AnimatedSprite2D.rotation = roll_direction.angle()
	await get_tree().create_timer(roll_time, false).timeout
	$Gun.show()
	if invincible == false:
		hitbox.set_deferred("monitoring", true)
	$AnimatedSprite2D.rotation = 0.0
	rolling = false
	can_roll = false
	await get_tree().create_timer(0.4, false).timeout
	can_roll = true

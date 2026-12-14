extends AnimatedSprite2D

@onready var player = get_tree().get_first_node_in_group("Player")
@onready var gun = get_tree().get_first_node_in_group("Gun")
var rng = RandomNumberGenerator.new()
var roll = rng.randi_range(1, 7)
var tween: Tween
var hovered := false
const CARD_BULLET_SPEED = preload("uid://ccc8tijigoipi")
const CARD_DAMAGE = preload("uid://raaev0yt7oa2")
const CARD_DOUBLE = preload("uid://7f38m6n2san5")
const CARD_FIRERATE = preload("uid://khgousd3knyg")
const CARD_HEALTH = preload("uid://qukosfc5r471")
const CARD_SIZE = preload("uid://84t1ehb72o8w")
const CARD_SPEED = preload("uid://bd831gok47lry")


func _ready() -> void:
	while (roll == 3 and gun.bullets >= 3) or (roll == 2 and gun.fire_rate < 0.15):
		roll = rng.randi_range(1, 7)
	card_assigner2()
	add_to_group("cards")


func _mouse_over() -> bool:
	var tex: Texture2D = sprite_frames.get_frame_texture("speed", 0)
	if tex == null:
		return false
	var half: Vector2 = tex.get_size() * scale / 2.0
	var center: Vector2 = get_global_transform_with_canvas().origin
	var d: Vector2 = (get_viewport().get_mouse_position() - center).abs()
	return d.x <= half.x and d.y <= half.y


func _process(_delta: float) -> void:
	var hit := _mouse_over()
	if hit != hovered:
		hovered = hit
		if tween:
			tween.kill()
		tween = create_tween()
		tween.tween_property(self, "scale", Vector2(0.65, 0.65) if hovered else Vector2(0.45, 0.45), 0.3)



func card_assigner():
	match roll:
		1:
			gun.damage += 1
		2:
			gun.fire_rate -= 0.1
		3:
			gun.bullets += 1
		4:
			gun.speed += 300
		5:
			gun.scale2 += 0.2
		6:
			player.health = 6
			player.health2 = 6
		7:
			player.speed += 100
			player.roll_speed += 100

func card_assigner2():
	match roll:
		1:
			play("damage")
		2:
			play("firerate")
		3:
			play("double")
		4:
			play("bullet_speed")
		5:
			play("size")
		6:
			play("health")
		7:
			play("speed")

func slide_back() -> Tween:
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(self, "global_position:y", global_position.y + 400.0, 0.5)
	tween.finished.connect(queue_free)
	return tween

func _input(event: InputEvent) -> void:
	if hovered and Global.can_pick and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Global.can_pick = false
		card_assigner()
		var last_tween: Tween
		for c in get_tree().get_nodes_in_group("cards"):
			last_tween = c.slide_back()
		last_tween.finished.connect(_on_slide_finished)

func _on_slide_finished() -> void:
	get_tree().paused = false
	Global.can_pause = true

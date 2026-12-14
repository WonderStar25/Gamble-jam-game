extends Node2D

var roll2 = 0
var wave = 0
var wave_cost = 0
var wave_costmax = 0
var wave_progress = 0
var wave_able: bool = false
var rng = RandomNumberGenerator.new()
var minx := -1000.0
var maxx := 1000.0
var miny := -1000.0
var maxy := 1000.0
var cards := 3
const DIE = preload("uid://dvaoucc0nxnbv")
const ACE_SNIPER = preload("uid://csej6f7frwf7a")
const CHIP = preload("uid://b0idl4jkq31qr")
const ENEMY = preload("uid://bb5733kkutlaw")
const CARD = preload("uid://b3l1x6gh8tfln")
const JOCKER = preload("uid://dleixslq624gw")
const JOKER_THEME = preload("uid://bbd0mv4ekbrnj")
var wave_starting := false
var timer := 0.0
const MIN_SPAWN_DISTANCE := 350
@onready var markers: Array[Marker2D] = [$CanvasLayer/Control/Marker2D, $CanvasLayer/Control/Marker2D2, $CanvasLayer/Control/Marker2D3]
var boss = false



func _ready() -> void:
	Global.ground = self
	Global.first_time = false
	await get_tree().create_timer(3, false).timeout
	wave_cost = 10
	wave_costmax = 10
	wave += 1
	wave_progress = 10
	timer = 1.5
	wave_able = true
	wave_encounters()

func _physics_process(_delta: float) -> void:
	if wave_progress <= 0 and wave >= 1 and not wave_starting and not boss:
		wave_starting = true
		await get_tree().create_timer(3, false).timeout
		wave_progress = 0
		count_wave()
		wave_starting = false

func count_wave():
	wave += 1
	if wave == 11:
		wave_progress = 1
		wave_costmax = 1
		var alert = $CanvasLayer/Control/Alert
		alert.show()
		var tween = get_tree().create_tween()
		for i in range(5):
			tween.tween_property(alert, "modulate:a", 0.5, 0.5)
			tween.tween_property(alert, "modulate:a", 0.0, 0.5)
		await tween.finished
		alert.hide()
		get_tree().paused = true
		Global.can_pause = false
		$Music.stop()
		var tween2 = create_tween().set_parallel()
		tween2.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween2.tween_property($CanvasLayer/Control/ProgressBar, "global_position:y", 100.0, 1.0).as_relative()
		tween2.tween_property($CanvasLayer/Control/Label, "global_position:y", 100.0, 1.0).as_relative()
		await tween2.finished
		_spawn(JOCKER, get_side_position())
		boss = true
		var tween3 = create_tween().set_parallel()
		tween3.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween3.tween_property($CanvasLayer/Control/ProgressBar, "global_position:y", -100.0, 1.0).as_relative()
		tween3.tween_property($CanvasLayer/Control/Label, "global_position:y", -100.0, 1.0).as_relative()
		await tween3.finished
		var joker := get_tree().get_first_node_in_group("joker") as Node2D
		var sprite: AnimatedSprite2D = joker.get_node("AnimatedSprite2D")
		var player := get_tree().get_first_node_in_group("Player") as Node2D
		var direction: float = signf(player.global_position.x - joker.global_position.x)
		var target_x := player.global_position.x - direction * 500.0
		sprite.flip_h = direction < 0
		sprite.play("walk")
		var tween4 = create_tween()
		tween4.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween4.tween_property(joker, "global_position:x", target_x, 5.0)
		await tween4.finished
		sprite.play("laugh")
		$Laugh.play()
		await get_tree().create_timer(4).timeout
		$Music.stream = JOKER_THEME
		$Music.play()
		joker.process_mode = Node.PROCESS_MODE_INHERIT
		get_tree().paused = false
		Global.can_pause = true
		await get_tree().create_timer(1.0).timeout
		joker.activate()
		return
	if wave <= 6:
		timer -= 0.2
	wave_cost += 10 * wave
	wave_progress = wave_cost
	wave_costmax = wave_cost
	wave_able = true
	if wave % 2 == 0:
		get_tree().paused = true
		Global.can_pause = false
		for i in cards:
			var card = CARD.instantiate()
			var m = markers[i]
			m.get_parent().add_child(card)
			card.process_mode = Node.PROCESS_MODE_ALWAYS
			card.global_position = m.global_position
			var tween = card.create_tween()
			tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			tween.tween_property(card, "global_position:y", m.global_position.y - 400.0, 0.5)
		Global.can_pick = true
	wave_encounters()


func wave_encounters():
	while wave_able:
		if wave_cost == 0:
			wave_able = false
			break
		var random_position = get_spawn_position()
		var roll = rng.randi_range(1, 3)
		if wave >= 4:
			roll2 = rng.randi_range(1, 100)
		if roll > wave_cost:
			roll -= 1
			if roll > wave_cost:
				roll -=1
		match roll:
			1:
				_spawn(ENEMY, random_position)
			2:
				_spawn(CHIP if rng.randi_range(1, 2) == 1 else DIE, random_position)
			3:
				_spawn(ACE_SNIPER, random_position)
		wave_cost -= roll
		await get_tree().create_timer(timer, false).timeout

func _spawn(scene: PackedScene, pos: Vector2) -> void:
	var inst = scene.instantiate()
	if wave >= 4:
		if "roll2" in inst:
			inst.roll2 = roll2
	inst.global_position = pos
	add_child(inst)

func get_spawn_position() -> Vector2:
	var player := get_tree().get_first_node_in_group("Player") as Node2D
	var pos := Vector2.ZERO
	for i in 20:
		pos = Vector2(
			rng.randf_range(minx, maxx),
			rng.randf_range(miny, maxy)
		)
		if player == null or pos.distance_to(player.global_position) >= MIN_SPAWN_DISTANCE:
			return pos
	return pos

func get_side_position(distance: float = 1650) -> Vector2:
	var player := get_tree().get_first_node_in_group("Player") as Node2D
	if player == null:
		return get_spawn_position()
	var pos := player.global_position + Vector2(distance, 0)
	if pos.x > maxx:
		pos.x = player.global_position.x - distance
	return pos

func get_random_point() -> Vector2:
	var local_point := Vector2(
	randf_range(500, -500),
	randf_range(500, -500)
	)
	return to_global(local_point)

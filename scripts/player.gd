extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died

@export var speed := 300.0
@export var max_health := 100
@export var fire_rate := 0.15
@export var bullet_scene: PackedScene
@export var shoot_sound: AudioStream
@export var hurt_sound: AudioStream

var health: int

@onready var muzzle: Marker2D = $Muzzle
@onready var shoot_timer: Timer = $ShootTimer
var touch_controls = null
var using_touch := false

func _ready() -> void:
	health = max_health
	shoot_timer.wait_time = fire_rate
	add_to_group("player")

func _physics_process(_delta: float) -> void:
	_apply_tier()
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_controls == null:
		touch_controls = get_tree().get_first_node_in_group("touch_controls")
	using_touch = touch_controls != null and touch_controls.visible
	if using_touch and touch_controls.move_vector.length() > 0.1:
		dir = touch_controls.move_vector
	velocity = dir * speed
	move_and_slide()
	position = position.clamp(Vector2(-1136, -1136), Vector2(1136, 1136))
	if using_touch:
		var target := _nearest_enemy()
		if target != null:
			look_at(target.global_position)
		elif dir.length() > 0.1:
			rotation = dir.angle()
	else:
		look_at(get_global_mouse_position())

	if (Input.is_action_pressed("shoot") or (using_touch and touch_controls.firing)) and shoot_timer.is_stopped():
		shoot()

func shoot() -> void:
	shoot_timer.start()
	Game.play_sfx(shoot_sound, -10.0)
	var bullet := bullet_scene.instantiate()
	var tier := _tier()
	bullet.damage = [10, 15, 20, 25][tier]
	bullet.speed = [800.0, 850.0, 900.0, 950.0][tier]
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = muzzle.global_position
	bullet.rotation = rotation

func take_damage(amount: int) -> void:
	Game.play_sfx(hurt_sound)
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)
	$Camera2D.shake(10.0)
	if health == 0:
		died.emit()
		queue_free()
func heal(amount: int) -> void:
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)
func _tier() -> int:
	var s := Game.score
	if s >= 300:
		return 3
	if s >= 200:
		return 2
	if s >= 100:
		return 1
	return 0

func _apply_tier() -> void:
	var tier := _tier()
	speed = [300.0, 330.0, 360.0, 400.0][tier]
	var rate : float = [0.15, 0.14, 0.13, 0.12][tier]
	if shoot_timer.wait_time != rate:
		shoot_timer.wait_time = rate
func _nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var best := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var e := enemy as Node2D
		var d := global_position.distance_squared_to(e.global_position)
		if d < best:
			best = d
			nearest = e
	return nearest

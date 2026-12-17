extends Area2D

@export var speed := 800.0
@export var damage := 10

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if damage >= 25:
		$Polygon2D.color = Color(1, 0.3, 0.1)
	elif damage >= 20:
		$Polygon2D.color = Color(1, 0.6, 0.1)
	elif damage >= 15:
		$Polygon2D.color = Color(1, 1, 0.4)
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position += Vector2.RIGHT.rotated(rotation) * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		body.take_damage(damage)
		queue_free()

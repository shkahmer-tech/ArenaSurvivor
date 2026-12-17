extends Area2D
# Health pickup: heals the player +25 HP (never above 100) when touched.
# It pulses so the player can see it, and disappears after 10 seconds
# if nobody picks it up. Spawned by enemy.gd when an enemy dies.

@export var heal_amount := 25
@export var lifetime := 10.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var pulse := create_tween().set_loops()
	pulse.tween_property(self, "scale", Vector2(1.15, 1.15), 0.4)
	pulse.tween_property(self, "scale", Vector2.ONE, 0.4)
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.heal(heal_amount)
		queue_free()

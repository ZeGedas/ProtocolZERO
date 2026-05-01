extends Area2D

@export var speed: float = 800.0
var direction: Vector2 = Vector2.UP

func _process(delta: float) -> void:
	position += direction * speed * delta

func _on_screen_exited() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("asteroids"):
		if body.has_method("die"):
			body.call_deferred("die")
		queue_free()

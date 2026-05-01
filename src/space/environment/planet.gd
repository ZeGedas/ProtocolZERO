extends Area2D

@export var planet_resource: PlanetData 

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerShip" and planet_resource:
		Events.emit_signal("near_planet", planet_resource)

func _on_body_exited(body: Node2D) -> void:
	if body.name == "PlayerShip":
		Events.emit_signal("left_planet")

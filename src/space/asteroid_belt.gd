extends Node2D

@export var asteroid_scene: PackedScene = preload("res://src/space/environment/Asteroid.tscn")
@export var asteroid_count: int = 50
@export var radius_min: float = 1200.0
@export var radius_max: float = 1500.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(asteroid_count):
		var asteroid = asteroid_scene.instantiate()
		
		var angle = randf() * TAU
		var distance = randf_range(radius_min, radius_max)
		
		asteroid.position = Vector2.RIGHT.rotated(angle) * distance
		add_child(asteroid)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

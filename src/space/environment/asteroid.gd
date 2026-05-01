extends StaticBody2D

@export var textures: Array[Texture2D] 
var asteroid_scene = load("res://src/space/environment/Asteroid.tscn")
@export var explosion_scene: PackedScene
@export var can_split: bool = true

var rotation_speed: float

func _ready() -> void:
	if textures.size() > 0:
		$Sprite2D.texture = textures.pick_random()
	
	var tint = randf_range(0.8, 1.0)
	self_modulate = Color(tint, tint, tint)

	var random_scale = randf_range(0.8, 1.5)
	scale = Vector2(random_scale, random_scale)
	
	rotation_degrees = randf_range(0, 360)
	
	rotation_speed = randf_range(-1.5, 1.5)

func _process(delta: float) -> void:
	rotation += rotation_speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerShip":
		print("Contact")

func die():
	var explosion = explosion_scene.instantiate()
	get_parent().add_child(explosion)
	explosion.global_position = self.global_position
	explosion.scale = 2 * self.scale
	
	var player = get_tree().current_scene.find_child("PlayerShip", true, false)
	if player and player.has_node("Camera2D"):
		player.get_node("Camera2D").apply_shake(10)
	
	if can_split and scale.x > 0.9:
		spawn_mini_asteroids(2)
	
	queue_free()

func spawn_mini_asteroids(amount: int):
	var parent_node = get_parent()
	if not parent_node: return
	var spawn_pos = global_position 
	for i in range(amount):
		var mini = asteroid_scene.instantiate()
		mini.can_split = false
		parent_node.add_child(mini)
		var random_direction = Vector2.RIGHT.rotated(randf_range(0, TAU))
		mini.global_position = spawn_pos + random_direction * 30.0
		mini.scale = Vector2(0.5, 0.5)

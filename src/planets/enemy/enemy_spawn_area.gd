extends Node2D

@export var enemy_scene: PackedScene
@export var enemy_count: int = 3
@export var area_size: Vector2 = Vector2(500, 500)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_enemies()


func spawn_enemies() -> void:
	if enemy_scene == null:
		print("Error: no selected enemy")
		return
	
	for i in range(enemy_count):
		var unique_id = "PlanetEnemy_" + str(i)
		
		if unique_id in BattleManager.defeated_enemies:
			continue
			
		var enemy = enemy_scene.instantiate()
		enemy.name = unique_id
		
		var random_pos = Vector2(
			randf_range(0, area_size.x),
			randf_range(0, area_size.y)
		)
		add_child(enemy)
		enemy.position = random_pos
		enemy.speed = randf_range(40.0, 80.0)

func _draw() -> void:
	if Engine.is_editor_hint() or OS.is_debug_build():
		draw_rect(
			Rect2(Vector2.ZERO, area_size),
			Color(1, 0, 0, 0.2),
			false,
			2.0
			)

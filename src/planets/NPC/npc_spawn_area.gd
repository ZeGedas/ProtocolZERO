extends Node2D

@export var npc_scene: PackedScene
@export var npc_count: int = 5
@export var area_size: Vector2 = Vector2(500, 500)

func _ready() -> void:
	spawn_npcs()

func spawn_npcs() -> void:
	if npc_scene == null:
		push_error("Error: NPC scena nepriskirta NPCSpawnArea!")
		return
	
	for i in range(npc_count):
		var npc = npc_scene.instantiate()
		
		var random_pos = Vector2(
			randf_range(0, area_size.x),
			randf_range(0, area_size.y)
		)
		npc.start_position = random_pos
		add_child(npc)
		npc.position = random_pos
		
		if "speed" in npc:
			npc.speed = randf_range(30.0, 50.0)

func _draw() -> void:
	if Engine.is_editor_hint() or OS.is_debug_build():
		draw_rect(
			Rect2(Vector2.ZERO, area_size),
			Color(0, 1, 0, 0.2),
			false,
			2.0
		)

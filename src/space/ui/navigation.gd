extends CanvasLayer

@export var player: CharacterBody2D
@export var planets: Array[Node2D]
@onready var pointers = [$ZenithPointer, $MeridianPointer, $XeroxPointer]

func _process(_delta: float) -> void:
	if not player: return
	
	var canvas_size = get_viewport().get_visible_rect().size
	var center = canvas_size / 2
	
	for i in range(planets.size()):
		var planet = planets[i]
		var pointer = pointers[i]
		
		var direction = planet.global_position - player.global_position
		
		if get_viewport().get_camera_2d().get_screen_center_position().distance_to(planet.global_position) < center.length():
			pointer.visible = false
		else:
			pointer.visible = true
			
			var angle = direction.angle()
			pointer.rotation = angle
			
			var pos = center + Vector2.RIGHT.rotated(angle) * (center.y - 50)
			pointer.position = pos

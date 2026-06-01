extends CharacterBody2D

@export var follower_id: int = 1
var sprite: Sprite2D

var char_name: String = ""
var target_player: CharacterBody2D = null

func setup(id: int, character_name: String, player_node: CharacterBody2D) -> void:
	follower_id = id
	char_name = character_name
	target_player = player_node
	
	sprite = $Sprite2D
	
	var texture_path = "res://assets/sprites/characters/" + char_name.to_lower() + ".png"
	if FileAccess.file_exists(texture_path):
		sprite.texture = load(texture_path)
	else:
		sprite.texture = load("res://assets/sprites/characters/Remus.png")
		if "gamma" in char_name.to_lower():
			sprite.modulate = Color(0.6, 0.8, 1.0)
		else:
			sprite.modulate = Color(0.7, 0.7, 0.7)

func _physics_process(_delta: float) -> void:
	if not target_player or not is_instance_valid(target_player) or not sprite: return
	
	var history = target_player.position_history
	var delay_frames = follower_id * 15
	
	if history.size() > delay_frames:
		var target_pos = history[history.size() - 1 - delay_frames]
		global_position = global_position.lerp(target_pos, 0.2)
		
		if global_position.x < target_pos.x - 1:
			sprite.flip_h = false
		elif global_position.x > target_pos.x + 1:
			sprite.flip_h = true

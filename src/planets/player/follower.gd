extends CharacterBody2D

@export var follower_id: int = 1
@onready var anim_player = $AnimationPlayer
@onready var sprite = $Sprite2D 

var char_name: String = ""
var target_player: CharacterBody2D = null

func setup(id: int, character_name: String, player_node: CharacterBody2D) -> void:
	follower_id = id
	char_name = character_name
	target_player = player_node

func _physics_process(_delta: float) -> void:
	if not target_player or not is_instance_valid(target_player) or not anim_player: return
	
	var history = target_player.position_history
	var delay_frames = follower_id * 15
	
	if history.size() > delay_frames:
		var target_pos = history[history.size() - 1 - delay_frames]
		
		var distance_to_target = global_position.distance_to(target_pos)
		
		if distance_to_target > 2.0:
			var direction = (target_pos - global_position).normalized()
			global_position = global_position.lerp(target_pos, 0.2)
			
			update_animation(direction)
		else:
			anim_player.pause()

func update_animation(direction: Vector2):
	var angle = direction.angle()
	var anim = ""

	if angle > -PI/8 and angle <= PI/8:
		anim = "walk_right"
	elif angle > PI/8 and angle <= 3*PI/8:
		anim = "walk_down_right"
	elif angle > 3*PI/8 and angle <= 5*PI/8:
		anim = "walk_down"
	elif angle > 5*PI/8 and angle <= 7*PI/8:
		anim = "walk_down_left"
	elif angle > 7*PI/8 or angle <= -7*PI/8:
		anim = "walk_left"
	elif angle > -7*PI/8 and angle <= -5*PI/8:
		anim = "walk_up_left"
	elif angle > -5*PI/8 and angle <= -3*PI/8:
		anim = "walk_up"
	elif angle > -3*PI/8 and angle <= -PI/8:
		anim = "walk_up_right"

	if anim_player.current_animation != anim or not anim_player.is_playing():
		anim_player.play(anim)

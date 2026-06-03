extends CharacterBody2D

@export var speed: float = 250.0
@export var acceleration: float = 1500.0
@export var friction: float = 1200.0

@onready var anim_player = $AnimationPlayer
@onready var sprite = $Sprite2D 

var position_history: Array[Vector2] = []
const MAX_HISTORY = 100

func _ready() -> void:
	if BattleManager.player_world_position != Vector2.ZERO:
		global_position = BattleManager.player_world_position
	
	if BattleManager.is_encounter_on_cooldown:
		trigger_invincibility_visual()
	
	spawn_party_followers()

func _physics_process(delta: float) -> void:
	var input_vector = Input.get_vector("left", "right", "up", "down")
	
	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * speed, acceleration * delta)
		update_animation(input_vector)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		# Sustabdome animaciją ties esamu kadru
		anim_player.pause()
		
	move_and_slide()
	
	if velocity != Vector2.ZERO or position_history.size() == 0:
		position_history.append(global_position)
		if position_history.size() > MAX_HISTORY:
			position_history.remove_at(0)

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

	# Paleidžiame animaciją, jei ji pasikeitė ARBA buvo sustabdyta (pauzėje)
	if anim_player.current_animation != anim or not anim_player.is_playing():
		anim_player.play(anim)

func spawn_party_followers() -> void:
	for child in get_parent().get_children():
		if child.is_in_group("Follower"):
			child.queue_free()

	var follower_scene = load("res://src/planets/player/Follower.tscn")
	if not follower_scene: return
	
	for i in range(1, PartyManager.get_active_party_names().size()):
		var member_name = PartyManager.active_party[i]
		var follower_instance = follower_scene.instantiate()
		
		follower_instance.add_to_group("Follower")
		get_parent().call_deferred("add_child", follower_instance)
		follower_instance.global_position = global_position
		
		follower_instance.setup(i, member_name, self)

func trigger_invincibility_visual() -> void:
	var tween = create_tween().set_loops(6)
	tween.tween_property(sprite, "modulate:a", 0.2, 0.25)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.25)
	tween.tween_callback(func(): sprite.modulate.a = 1.0)

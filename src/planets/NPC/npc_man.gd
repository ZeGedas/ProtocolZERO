extends CharacterBody2D

var rng = RandomNumberGenerator.new()

@export var speed: float = 40.0
@export var wander_radius: float = 100.0

@onready var anim_player = $AnimationPlayer
@onready var wander_timer = $WanderTimer

var start_position: Vector2
var target_position: Vector2
var is_moving: bool = false
var is_handling_collision: bool = false

var last_position: Vector2
var stuck_timer: float = 0.0

func _ready() -> void:
	rng.randomize()
	
	if start_position == Vector2.ZERO:
		start_position = global_position
	target_position = start_position
	
	wander_timer.timeout.connect(_set_new_target)
	wander_timer.start(rng.randf_range(1.0, 5.0))

func _physics_process(delta: float) -> void:
	if is_moving:
		if global_position.distance_to(last_position) < 0.5:
			stuck_timer += delta
		else:
			stuck_timer = 0.0
		
		last_position = global_position
		
		if stuck_timer > 0.5 and not is_handling_collision:
			_handle_collision()
			return

		var direction = global_position.direction_to(target_position)
		velocity = direction * speed
		update_animation(direction)
		
		move_and_slide()
		
		if global_position.distance_to(target_position) < 2.0:
			_stop_moving()
			
		if get_slide_collision_count() > 0 and not is_handling_collision:
			_handle_collision()
	else:
		velocity = Vector2.ZERO
		if anim_player.is_playing():
			anim_player.pause()

func _handle_collision():
	is_handling_collision = true
	target_position = global_position + (velocity.normalized() * -50)
	await get_tree().create_timer(0.2).timeout
	_set_new_target()
	is_handling_collision = false
	stuck_timer = 0.0

func update_animation(direction: Vector2):
	var angle = direction.angle()
	var anim = ""
	if angle > -PI/8 and angle <= PI/8: anim = "walk_right"
	elif angle > PI/8 and angle <= 3*PI/8: anim = "walk_down_right"
	elif angle > 3*PI/8 and angle <= 5*PI/8: anim = "walk_down"
	elif angle > 5*PI/8 and angle <= 7*PI/8: anim = "walk_down_left"
	elif angle > 7*PI/8 or angle <= -7*PI/8: anim = "walk_left"
	elif angle > -7*PI/8 and angle <= -5*PI/8: anim = "walk_up_left"
	elif angle > -5*PI/8 and angle <= -3*PI/8: anim = "walk_up"
	elif angle > -3*PI/8 and angle <= -PI/8: anim = "walk_up_right"

	if anim_player.current_animation != anim or not anim_player.is_playing():
		anim_player.play(anim)

func _set_new_target() -> void:
	var space_state = get_world_2d().direct_space_state
	var found_target = false
	
	for i in range(5):
		var angle = rng.randf() * TAU
		var distance = rng.randf_range(20, wander_radius)
		var new_target = start_position + Vector2(cos(angle), sin(angle)) * distance
		
		var query = PhysicsRayQueryParameters2D.create(global_position, new_target)
		query.exclude = [self.get_rid()]
		query.collision_mask = 4
		
		if space_state.intersect_ray(query).is_empty():
			target_position = new_target
			found_target = true
			break
			
	if not found_target:
		target_position = global_position + Vector2(rng.randf_range(-40, 40), rng.randf_range(-40, 40))
		
	is_moving = true

func _stop_moving() -> void:
	is_moving = false
	wander_timer.start(rng.randf_range(2.0, 6.0))

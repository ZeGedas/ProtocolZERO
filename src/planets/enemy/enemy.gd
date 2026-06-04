extends CharacterBody2D

var rng = RandomNumberGenerator.new()

@export var speed: float = 60.0
@export var wander_radius: float = 150.0
@export var combat_group: EnemyGroup

@onready var anim_player = $AnimationPlayer
@onready var wander_timer = $WanderTimer
@onready var encounter_zone = $EncounterZone

var start_position: Vector2
var target_position: Vector2
var is_moving: bool = false
var is_handling_collision: bool = false

# Įstrigimo detektoriaus kintamieji
var last_position: Vector2
var stuck_timer: float = 0.0

func _ready() -> void:
	rng.randomize()
	if BattleManager.defeated_enemies.has(String(get_path())):
		queue_free()
		return
	
	start_position = global_position
	target_position = global_position
	
	encounter_zone.body_entered.connect(_on_player_entered_encounter)
	wander_timer.timeout.connect(_set_new_target)
	
	await get_tree().create_timer(rng.randf_range(0.1, 2.0)).timeout
	_set_new_target()

func _physics_process(delta: float) -> void:
	if is_moving:
		# Įstrigimo detektorius: jei nejudame, bet norime judėti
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
		
		if global_position.distance_to(target_position) < 5.0:
			_stop_moving()
	else:
		velocity = Vector2.ZERO
		if anim_player.is_playing():
			anim_player.pause()

func _handle_collision():
	is_handling_collision = true
	# Atšokam atgal nuo sienos
	target_position = global_position + (velocity.normalized() * -50)
	await get_tree().create_timer(0.3).timeout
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
		var distance = rng.randf_range(30, wander_radius)
		var new_target = start_position + Vector2(cos(angle), sin(angle)) * distance
		
		var query = PhysicsRayQueryParameters2D.create(global_position, new_target)
		query.exclude = [self.get_rid()]
		query.collision_mask = 4 # Įsitikink, kad tai tavo sienų sluoksnis
		
		if space_state.intersect_ray(query).is_empty():
			target_position = new_target
			found_target = true
			break
			
	if not found_target:
		start_position = global_position
		target_position = global_position + Vector2(rng.randf_range(-50, 50), rng.randf_range(-50, 50))
	
	is_moving = true

func _stop_moving() -> void:
	is_moving = false
	wander_timer.start(rng.randf_range(0.5, 1.5))

func _on_player_entered_encounter(body: Node2D) -> void:
	if BattleManager.is_encounter_on_cooldown: return
	if body.is_in_group("Player") or body.name == "Player":
		start_battle()

func start_battle() -> void:
	var enemy_names = []
	if combat_group and combat_group.enemies.size() > 0:
		for stats in combat_group.enemies: enemy_names.append(stats.name)
	else: enemy_names = ["nso_private"]
	
	var players = PartyManager.get_active_party_names()
	set_physics_process(false)
	var unique_enemy_id = String(get_path())
	var player_node = get_tree().current_scene.find_child("Player", true, false)
	var player_pos = player_node.global_position if player_node else Vector2.ZERO
	BattleManager.setup_battle(players, enemy_names, get_tree().current_scene.scene_file_path, unique_enemy_id, player_pos)

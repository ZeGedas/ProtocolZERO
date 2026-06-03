extends CharacterBody2D

@export var speed: float = 60.0
@export var wander_radius: float = 200.0
@export var fight_scene_path: String = "res://src/planets/battle/battle_scene.tscn"
@export var combat_group: EnemyGroup

@onready var anim_player = $AnimationPlayer
@onready var sprite = $Sprite2D

@onready var wander_timer = $WanderTimer
@onready var encounter_zone = $EncounterZone

var start_position: Vector2
var target_position: Vector2
var is_moving: bool = false

func _ready() -> void:
	if BattleManager.defeated_enemies.has(String(get_path())):
		queue_free()
		return
	
	start_position = global_position
	target_position = global_position
	
	encounter_zone.body_entered.connect(_on_player_entered_encounter)
	wander_timer.timeout.connect(_set_new_target)
	
	is_moving = false
	wander_timer.start(randf_range(0.5, 4.0))

func _physics_process(delta: float) -> void:
	if BattleManager.is_encounter_on_cooldown:
		if is_moving:
			var direction = global_position.direction_to(target_position)
			velocity = direction * speed
			update_animation(direction)
			if global_position.distance_to(target_position) < 2.0:
				_stop_moving()
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			anim_player.pause()
		return

	if is_moving:
		var direction = global_position.direction_to(target_position)
		velocity = direction * speed
		update_animation(direction)
		if global_position.distance_to(target_position) < 2.0:
			_stop_moving()
		move_and_slide()
	else:
		velocity = Vector2.ZERO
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

func _set_new_target() -> void:
	var angle = randf() * TAU
	var distance = randf() * wander_radius
	var random_offset = Vector2(cos(angle), sin(angle)) * distance
	
	target_position = start_position + random_offset
	is_moving = true

func _stop_moving() -> void:
	is_moving = false
	wander_timer.start(randf_range(2.0, 5.0))

func _on_player_entered_encounter(body: Node2D) -> void:
	if BattleManager.is_encounter_on_cooldown:
		print("Žaidėjas ką tik grįžo iš kovos, NSO ignoruoja jį.")
		return
	
	if body.is_in_group("Player") or body.name == "Player":
		start_battle()

func start_battle() -> void:
	var enemy_names = []
	
	if combat_group and combat_group.enemies.size() > 0:
		for stats in combat_group.enemies:
			enemy_names.append(stats.name)
	else:
		enemy_names = ["nso_private"]
		print("Warning: No combat_group assigned to enemy!")
	
	var players = PartyManager.get_active_party_names()
	
	set_physics_process(false)
	
	var unique_enemy_id = String(get_path())
	
	var player_node = get_tree().current_scene.find_child("Player", true, false)
	var player_pos = player_node.global_position if player_node else Vector2.ZERO
	
	BattleManager.setup_battle(players, enemy_names, get_tree().current_scene.scene_file_path, unique_enemy_id, player_pos)

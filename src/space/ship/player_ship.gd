extends CharacterBody2D

@onready var flame = $ThrusterFlame

@onready var ship_energy_bar = $ShipEnergyBar
@export var max_energy: float = 100.0
var current_energy: float = 100.0
@export var energy_drain_speed: float = 20.0
@export var energy_regen_speed: float = 10.0

@export var rotation_speed: float = 3.0 
@export var acceleration: float = 500.0 
@export var max_speed: float = 400.0
@export var friction: float = 0.5 

@onready var ship_cooldown_bar = $ShipCooldownBar
var shoot_timer: float = 0.0
@export var fire_rate: float = 1
var can_shoot: bool = true
@export var recoil_strength = 80

@export var laser_scene: PackedScene

var energy_bar_offset: Vector2

func _ready() -> void:
	if ship_energy_bar:
		energy_bar_offset = ship_energy_bar.position

func _physics_process(delta: float) -> void:
	var rotation_dir = Input.get_axis("left", "right")
	rotation += rotation_dir * rotation_speed * delta
	
	var is_thrusting = Input.is_action_pressed("up") and current_energy > 0
	
	if is_thrusting:
		velocity += Vector2.UP.rotated(rotation) * acceleration * delta
		update_flame(true)
		current_energy -= energy_drain_speed * delta
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction)
		update_flame(false)
		current_energy += energy_regen_speed * delta
	velocity = velocity.limit_length(max_speed)
	current_energy = clamp(current_energy, 0, max_energy)
	
	if shoot_timer > 0:
		shoot_timer -= delta
	
	update_ship_ui(delta)
	
	if current_energy <= 0:
		update_flame(false)
	
	move_and_slide()
	
	$Camera2D.update_effects(velocity, delta, max_speed)
	
	if Input.is_action_just_pressed("shoot") and can_shoot:
		shoot()
		start_cooldown()

func update_ship_ui(delta: float):
	if ship_energy_bar:
		ship_energy_bar.max_value = max_energy
		ship_energy_bar.value = current_energy
		
		var target_pos = global_position + energy_bar_offset.rotated(rotation)
		ship_energy_bar.global_position = ship_energy_bar.global_position.lerp(target_pos, 15.0 * delta)
		
		ship_energy_bar.rotation = lerp_angle(ship_energy_bar.rotation, rotation, 10.0 * delta)
	
	if ship_cooldown_bar:
		ship_cooldown_bar.max_value = fire_rate
		ship_cooldown_bar.value = fire_rate - shoot_timer

func update_flame(is_thrusting: bool):
	var tween = create_tween().set_parallel(true)
	
	if is_thrusting:
		var speed_factor = velocity.length() / max_speed
		var target_scale = lerp(0.5, 1.5, speed_factor) * randf_range(0.8, 1.3)
		
		tween.tween_property(flame, "scale", Vector2(target_scale, target_scale), 0.1)
		tween.tween_property(flame, "modulate:a", 1.0, 0.1)
	else:
		tween.tween_property(flame, "scale", Vector2.ZERO, 0.2)
		tween.tween_property(flame, "modulate:a", 0.0, 0.2)


func start_cooldown():
	can_shoot = false
	shoot_timer = fire_rate
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true
	shoot_timer = 0

func shoot():
	var laser = laser_scene.instantiate()
	var offset_distance = 30.0
	var offset = Vector2.UP.rotated(rotation) * offset_distance
	
	laser.position = position + offset
	laser.direction = Vector2.UP.rotated(rotation)
	laser.rotation = rotation
	
	get_tree().current_scene.add_child(laser)
	
	var recoil_direction = -Vector2.UP.rotated(rotation)
	velocity += recoil_direction * recoil_strength

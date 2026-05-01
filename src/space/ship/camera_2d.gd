extends Camera2D

@export var min_zoom: Vector2 = Vector2(1.0, 1.0)
@export var max_zoom: Vector2 = Vector2(0.7, 0.7)
@export var zoom_speed: float = 2.0

var shake_strength: float = 0.0
var shake_fade: float = 5.0

var velocity_offset: Vector2 = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	shake_strength = lerp(shake_strength, 0.0, shake_fade * delta)
	var shake_vector = Vector2(
		randf_range(-shake_strength, shake_strength),
		randf_range(-shake_strength, shake_strength)
	)
	
	offset = velocity_offset + shake_vector

func apply_shake(strength: float):
	shake_strength = strength

func update_effects(player_velocity: Vector2, delta: float, max_speed: float):
	var speed_ratio = player_velocity.length() / max_speed
	var target_zoom = lerp(min_zoom, max_zoom, speed_ratio)
	zoom = zoom.lerp(target_zoom, zoom_speed * delta)
	
	var target_velocity_offset = player_velocity * 0.3
	velocity_offset = velocity_offset.lerp(
		target_velocity_offset, 2.0 * delta
	)

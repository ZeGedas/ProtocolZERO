extends Node2D

@onready var zenith_orbit = $ZenithOrbit
@onready var meridian_orbit = $MeridianOrbit
@onready var xerox_orbit = $XeroxOrbit
@onready var asteroid_belt_orbit = $AsteroidBeltOrbit

@export var zenith_speed: float = 5.0
@export var meridian_speed: float = 3.0
@export var xerox_speed: float = 1.0
@export var asteroid_belt_speed: float = 4.0

func _process(delta: float) -> void:
	global_rotation = 0
	zenith_orbit.rotation_degrees += zenith_speed * delta
	meridian_orbit.rotation_degrees += meridian_speed * delta
	xerox_orbit.rotation_degrees += xerox_speed * delta
	asteroid_belt_orbit.rotation_degrees += asteroid_belt_speed * delta

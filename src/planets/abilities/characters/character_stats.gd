extends Resource
class_name CharacterStats

@export var name: String = ""
@export var max_hp: int = 100
@export var max_ap: int = 50


@export var base_level: int = 1
@export var base_xp_to_next: int = 100

@export var abilities: Array[Ability] = []

@export var pool_level_5: Array[Ability] = []
@export var pool_level_10: Array[Ability] = []
@export var pool_level_15: Array[Ability] = []

func get_pool_for_level(level: int) -> Array[Ability]:
	match level:
		5: return pool_level_5
		10: return pool_level_10
		15: return pool_level_15
		_: return []

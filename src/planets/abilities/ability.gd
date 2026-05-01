extends Resource
class_name Ability

@export var name: String = ""
@export var ap_cost: int = 10
@export_multiline var description: String = ""
@export var icon: Texture2D

func execute(caster: Node2D, target: Node2D) -> void:
	print(caster.name, " used ", name, " against ", target.name)

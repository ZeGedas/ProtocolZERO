extends Node

var party_data = {}

func _ready() -> void:
	register_member(load("res://src/planets/abilities/characters/remus_stats.tres"))

func register_member(stats: CharacterStats):
	if not party_data.has(stats.name):
		party_data[stats.name] = {
			"current_hp": stats.max_hp,
			"current_ap": stats.max_ap,
			"stats": stats
		}

func update_member_stats(char_name: String, new_hp: int, new_ap: int):
	if party_data.has(char_name):
		party_data[char_name].current_hp = new_hp
		party_data[char_name].current_ap = new_ap

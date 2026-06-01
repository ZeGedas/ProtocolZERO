extends Node

var party_data = {}

var active_party: Array[String] = ["Remus", "Gamma"]

func _ready() -> void:
	register_member(load("res://src/planets/abilities/characters/remus_stats.tres"))
	register_member(load("res://src/planets/abilities/characters/gamma_stats.tres"))

func register_member(stats: CharacterStats):
	if stats and not party_data.has(stats.name):
		party_data[stats.name] = {
			"current_hp": stats.max_hp,
			"current_ap": stats.max_ap,
			"stats": stats
		}

func update_member_stats(char_name: String, new_hp: int, new_ap: int):
	if party_data.has(char_name):
		party_data[char_name].current_hp = new_hp
		party_data[char_name].current_ap = new_ap

# IŠKVIETIMAS SIUŽETE: Kai prie tavęs prisijungia naujas narys (pvz., PartyManager.add_member_to_party("Gamma"))
func add_member_to_party(char_name: String) -> void:
	if active_party.has(char_name): return # Kad nepridėtume dvigubai
	
	var path = ""
	if char_name == "Gamma":
		path = "res://src/planets/abilities/characters/gamma_stats.tres"
	elif char_name == "Synthetic #127":
		path = "res://src/planets/abilities/characters/synthetic_stats.tres"
	
	if FileAccess.file_exists(path):
		var stats_res = load(path)
		if stats_res:
			register_member(stats_res)
			active_party.append(char_name)
			print(char_name, " prisijungė prie komandos!")
			
			# Atnaujiname sekėjus žemėlapyje realiu laiku
			var player = get_tree().current_scene.find_child("Player", true, false)
			if player and player.has_method("spawn_party_followers"):
				player.spawn_party_followers()

func get_active_party_names() -> Array:
	return active_party

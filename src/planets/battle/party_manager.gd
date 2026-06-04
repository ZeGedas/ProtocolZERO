extends Node

var party_data = {}
var active_party: Array[String] = ["Remus", "Syn"]
var credits: int = 0

var level_up_queue: Array[Dictionary] = []

signal character_level_up(char_name: String, new_level: int)
signal level_up_choice_ready()
signal party_data_changed()

func _ready() -> void:
	register_member(load("res://src/planets/abilities/characters/remus_stats.tres"))
	register_member(load("res://src/planets/abilities/characters/syn_stats.tres"))

func register_member(stats: CharacterStats):
	if stats and not party_data.has(stats.name):
		party_data[stats.name] = {
			"level": stats.base_level,
			"current_xp": 0,
			"xp_to_next_level": stats.base_xp_to_next,
			"current_hp": stats.max_hp,
			"current_ap": stats.max_ap,
			"stats": stats
		}

func update_member_stats(char_name: String, new_hp: int, new_ap: int):
	if party_data.has(char_name):
		party_data[char_name].current_hp = new_hp
		party_data[char_name].current_ap = new_ap
		party_data_changed.emit()

func update_party_state(new_party_stats: Dictionary):
	for char_name in new_party_stats:
		if party_data.has(char_name):
			party_data[char_name].current_hp = new_party_stats[char_name].hp
			party_data[char_name].current_ap = new_party_stats[char_name].ap

func award_battle_rewards(xp_amount: int, credits_amount: int) -> void:
	credits += credits_amount
	
	for char_name in active_party:
		if party_data.has(char_name):
			_gain_xp(char_name, xp_amount)
			
	party_data_changed.emit()

func award_defeat_rewards(xp_amount: int) -> void:
	for char_name in active_party:
		if party_data.has(char_name):
			_gain_xp(char_name, xp_amount)

func _gain_xp(char_name: String, amount: int) -> void:
	var data = party_data[char_name]
	data["current_xp"] += amount
	
	while data["current_xp"] >= data["xp_to_next_level"]:
		data["current_xp"] -= data["xp_to_next_level"]
		data["level"] += 1
		
		data["xp_to_next_level"] = int(data["xp_to_next_level"] * 1.25)
		
		var stats = data["stats"]
		stats.max_hp += 15
		data["current_hp"] = stats.max_hp
		
		
		_check_automatic_ability_unlocks(char_name, data["level"])
		
		if data["level"] in [5, 10, 15]:
			level_up_queue.append({ "char_name": char_name, "level": data["level"] })
		
		character_level_up.emit(char_name, data["level"])
	
	if level_up_queue.size() > 0:
		level_up_choice_ready.emit()
	
	party_data_changed.emit()

func _check_automatic_ability_unlocks(char_name: String, current_level: int) -> void:
	var stats = party_data[char_name].stats
	
	if current_level in [5, 10, 15]: return
	
	if "level_unlocks" in stats and stats.level_unlocks.has(current_level):
		var new_ability = stats.level_unlocks[current_level]
		if not new_ability in stats.abilities:
			stats.abilities.append(new_ability)

func learn_ability(char_name: String, ability: Ability):
	if party_data.has(char_name):
		var stats = party_data[char_name].stats
		if not ability in stats.abilities:
			stats.abilities.append(ability)

func add_member_to_party(char_name: String) -> void:
	if active_party.has(char_name): return 
	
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
			
			var player = get_tree().current_scene.find_child("Player", true, false)
			if player and player.has_method("spawn_party_followers"):
				player.spawn_party_followers()

func get_active_party_names() -> Array:
	return active_party

func remove_member_from_party(char_name: String) -> void:
	if active_party.has(char_name):
		active_party.erase(char_name)
		print(char_name, " paliko komandą.")
		
		var player = get_tree().current_scene.find_child("Player", true, false)
		if player and player.has_method("spawn_party_followers"):
			player.spawn_party_followers()
		
		party_data_changed.emit()

func get_remus_level() -> int:
	if party_data.has("Remus"):
		return party_data["Remus"]["level"]
	return 0

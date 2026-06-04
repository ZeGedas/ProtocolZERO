extends Node

const SAVE_PATH = "user://savegame.json"

func save_game():
	var save_data = {
		"party_data": _get_serializable_party_data(),
		"credits": PartyManager.credits,
		"active_party": PartyManager.active_party,
		"inventory": InventoryManager.player_inventory,
		"defeated_enemies": BattleManager.defeated_enemies,
		"current_scene": get_tree().current_scene.scene_file_path,
		"player_pos": _get_player_position()
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(save_data))
	print("Žaidimas išsaugotas scenoje: ", save_data["current_scene"])

func _get_serializable_party_data():
	var data = {}
	for char_name in PartyManager.party_data:
		var original = PartyManager.party_data[char_name]
		data[char_name] = {
			"current_hp": original.current_hp,
			"current_ap": original.current_ap,
			"level": original.level
		}
	return data

func _get_player_position() -> Vector2:
	var player = get_tree().current_scene.find_child("Player", true, false)
	return player.global_position if player else Vector2.ZERO

func load_game():
	if not FileAccess.file_exists(SAVE_PATH): 
		print("KLAIDA: Nėra išsaugojimo failo!")
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var json = JSON.parse_string(file.get_as_text())
	file.close()
	
	if json == null:
		print("KLAIDA: Nepavyko išskaityti JSON!")
		return
	
	# DEBUG: Atspausdinam ką iš tikrųjų kraunam
	var target = json["current_scene"]
	print("DEBUG: Kraunama scena (iš JSON): ", target)
	
	# Duomenų atstatymas
	PartyManager.credits = int(json["credits"])
	var loaded_party = json["active_party"]
	PartyManager.set("active_party", loaded_party)
	InventoryManager.player_inventory = json["inventory"]
	BattleManager.set("defeated_enemies", json["defeated_enemies"])
	
	for char_name in json["party_data"]:
		if PartyManager.party_data.has(char_name):
			var d = json["party_data"][char_name]
			PartyManager.party_data[char_name].current_hp = d["current_hp"]
			PartyManager.party_data[char_name].current_ap = d["current_ap"]
			PartyManager.party_data[char_name].level = d["level"]
			
	# Pozicijos atstatymas
	var pos_string = str(json["player_pos"])
	BattleManager.player_world_position = str_to_var("Vector2" + pos_string)
	
	# DEBUG: Dar vienas patikrinimas prieš pat keitimą
	print("DEBUG: Vykdomas SceneManager.change_scene su: ", target)
	
	SceneManager.change_scene(target)
	
	print("DEBUG: Žaidimas užkrautas (funkcija baigta)!")

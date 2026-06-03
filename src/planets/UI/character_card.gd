extends PanelContainer

@onready var portrait = $HBoxContainer/TextureRect
@onready var name_level_label = $HBoxContainer/VBoxContainer/NameLevelLabel
@onready var hp_bar = $HBoxContainer/VBoxContainer/ProgressBar
@onready var ap_label = $HBoxContainer/VBoxContainer/APLabel

func update_card(char_name: String, data: Dictionary):
	name_level_label.text = char_name + " (Level " + str(data.level) + ")"
	hp_bar.max_value = data.stats.max_hp 
	hp_bar.value = data.current_hp
	ap_label.text = "AP: " + str(data.current_ap)
	
	var texture_path = "res://assets/sprites/characters/portraits/" + char_name.to_lower() + ".png"
	if FileAccess.file_exists(texture_path):
		portrait.texture = load(texture_path)
	else:
		portrait.texture = load("res://assets/sprites/portraits/default.png")

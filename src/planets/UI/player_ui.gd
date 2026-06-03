extends CanvasLayer

@onready var character_list = $MarginContainer/PanelContainer/VBoxContainer/CharacterList
@onready var credits_label = $MarginContainer/PanelContainer/VBoxContainer/CreditsLabel

var card_scene = preload("res://src/planets/UI/character_card.tscn")

func _ready() -> void:
	refresh_ui()
	PartyManager.party_data_changed.connect(refresh_ui)

func refresh_ui():
	for card in character_list.get_children():
		card.queue_free()
	
	credits_label.text = "Credits: " + str(PartyManager.credits)
	
	for char_name in PartyManager.active_party:
		var data = PartyManager.party_data[char_name]
		var new_card = card_scene.instantiate()
		character_list.add_child(new_card)
		
		print("UI Debug: ", char_name, " HP: ", data.current_hp, " AP: ", data.current_ap)
		
		new_card.update_card(char_name, data)

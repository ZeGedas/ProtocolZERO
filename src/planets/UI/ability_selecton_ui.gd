extends Control

signal ability_selected(character_name: String, chosen_ability: Ability)

@onready var title_label = $CanvasLayer/PanelContainer/VBoxContainer/TitleLabel
@onready var abilities_container = $CanvasLayer/PanelContainer/VBoxContainer/ScrollContainer/AbilitiesContainer
@onready var canvas_layer = $CanvasLayer

@export var ability_card_scene: PackedScene

var current_char_name: String = ""

func _ready() -> void:
	canvas_layer.hide()
	hide()

func setup_selection(char_name: String, current_level: int, available_abilities: Array[Ability]):
	print("DEBUG: setup_selection() fired for ", char_name, " with ", available_abilities.size(), " abilities.")
	current_char_name = char_name
	title_label.text = char_name + " reached level " + str(current_level) + "!"
	
	for child in abilities_container.get_children():
		child.queue_free()
		
	for ability in available_abilities:
		var card = ability_card_scene.instantiate()
		abilities_container.add_child(card)
		
		card.get_node("MarginContainer/VBoxContainer/NameLabel").text = ability.name
		var description = "AP: " + str(ability.ap_cost)
		if ability is DamageAbility:
			description += "\nDMG: " + str(ability.damage)
		card.get_node("MarginContainer/VBoxContainer/DescLabel").text = description
		
		card.pressed.connect(_on_card_pressed.bind(ability))
	
	show()
	canvas_layer.show()
	print("DEBUG: AbilitySelectionUI visible is now: ", visible, " and CanvasLayer visible is: ", canvas_layer.visible)

func _on_card_pressed(ability: Ability):
	ability_selected.emit(current_char_name, ability)
	canvas_layer.hide()
	hide()

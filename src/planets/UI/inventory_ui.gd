extends Control

var is_open: bool = false
var is_in_battle: bool = false

@onready var canvas_layer = $CanvasLayer
@onready var item_list = $CanvasLayer/PanelContainer/VBoxContainer/ScrollContainer/ItemList
@onready var description_label = $CanvasLayer/PanelContainer/VBoxContainer/DescriptionLabel
@onready var close_button = $CanvasLayer/PanelContainer/VBoxContainer/CloseButton

signal item_used_in_battle
signal item_selected_for_target(item_id: String)
signal inventory_closed

func _ready():
	canvas_layer.hide()
	is_open = false
	close_button.pressed.connect(_on_close_button_pressed)

func _input(event):
	if not is_in_battle and event.is_action_pressed("ui_inventory"):
		toggle_inventory()

func toggle_inventory(battle_mode: bool = false):
	is_in_battle = battle_mode
	
	if is_open:
		canvas_layer.hide()
		is_open = false
		if not is_in_battle: get_tree().paused = false
		if is_in_battle: inventory_closed.emit()
	else:
		canvas_layer.show()
		is_open = true
		if not is_in_battle: get_tree().paused = true
		populate_inventory()

func populate_inventory():
	item_list.add_theme_constant_override("separation", 8)
	
	for child in item_list.get_children():
		child.queue_free()
		
	for item_id in InventoryManager.player_inventory:
		var count = InventoryManager.player_inventory[item_id]
		if count <= 0: continue
		
		var item_data = InventoryManager.item_database[item_id]
		
		var btn = Button.new()
		btn.text = item_data["name"] + " (x" + str(count) + ")"
		btn.alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.theme = self.theme 
		
		btn.mouse_entered.connect(func(): description_label.text = item_data["description"])
		
		btn.pressed.connect(func():
			if is_in_battle:
				canvas_layer.hide()
				is_open = false
				item_selected_for_target.emit(item_id)
			else:
				print("Pasaulyje daiktų naudojimą išjungėme, naudok kovoje!")
		)
		
		item_list.add_child(btn)

func _on_close_button_pressed():
	toggle_inventory(is_in_battle)

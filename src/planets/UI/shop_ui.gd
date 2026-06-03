# res://src/ui/shop/ShopUI.gd
extends Control

var is_open: bool = false
var current_shop_id: String = ""
var just_bought: bool = false

var shop_inventories = {
	"general_store": [
		{"item_id": "medkit20", "price": 15},
		{"item_id": "medkit50", "price": 35},
		{"item_id": "ap_pack20", "price": 20},
		{"item_id": "revive50", "price": 60},
		{"item_id": "medkit100", "price": 100},
		{"item_id": "ap_pack100", "price": 90},
		{"item_id": "revive100", "price": 150}
	]
}

@onready var canvas_layer = $CanvasLayer
@onready var item_list = $CanvasLayer/PanelContainer/VBoxContainer/ScrollContainer/ItemList
@onready var credits_label = $CanvasLayer/PanelContainer/VBoxContainer/CreditsLabel
@onready var description_label = $CanvasLayer/PanelContainer/VBoxContainer/DescriptionLabel
@onready var close_button = $CanvasLayer/PanelContainer/VBoxContainer/CloseButton

func _ready():
	canvas_layer.hide()
	is_open = false
	close_button.pressed.connect(_on_close_button_pressed)

func _input(event: InputEvent) -> void:
	if not is_open: return
	
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		toggle_shop(current_shop_id)

func toggle_shop(shop_id: String = "general_store"):
	current_shop_id = shop_id
	
	if is_open:
		canvas_layer.hide()
		is_open = false
		get_tree().paused = false
	else:
		canvas_layer.show()
		is_open = true
		get_tree().paused = true
		description_label.text = "" 
		just_bought = false
		populate_shop()

func populate_shop():
	item_list.add_theme_constant_override("separation", 8)
	credits_label.text = "Credits: " + str(PartyManager.credits)
	
	for child in item_list.get_children():
		child.queue_free()
		
	if not shop_inventories.has(current_shop_id): return
	
	for product in shop_inventories[current_shop_id]:
		var item_id = product["item_id"]
		var price = product["price"]
		var item_data = InventoryManager.item_database[item_id]
		
		var btn = Button.new()
		btn.text = item_data["name"] + " (" + str(price) + " CR)"
		btn.alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.theme = self.theme 
		
		btn.mouse_entered.connect(func(): 
			if just_bought:
				just_bought = false
				return
				
			description_label.add_theme_color_override("font_color", Color(1, 1, 1))
			description_label.text = item_data["description"]
		)
		
		btn.pressed.connect(func():
			if PartyManager.credits >= price:
				PartyManager.credits -= price
				
				if InventoryManager.player_inventory.has(item_id):
					InventoryManager.player_inventory[item_id] += 1
				else:
					InventoryManager.player_inventory[item_id] = 1
					
				print("Nupirkta: ", item_data["name"], ". Liko kreditų: ", PartyManager.credits)
				
				just_bought = true
				description_label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.4))
				description_label.text = "Item \"" + item_data["name"] + "\" bought!"
				
				populate_shop()
			else:
				just_bought = false
				description_label.add_theme_color_override("font_color", Color(0.9, 0.2, 0.2))
				description_label.text = "NOT ENOUGH CREDITS!"
		)
		
		item_list.add_child(btn)

func _on_close_button_pressed():
	toggle_shop(current_shop_id)

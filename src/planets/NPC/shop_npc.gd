extends Interactable

@export var shop_id: String = "general_store"
@onready var shop_ui = get_tree().current_scene.find_child("ShopUI", true, false)

func _ready() -> void:
	super._ready()
	
	if prompt_message == "Interact":
		prompt_message = "trade"

func _interact() -> void:
	if shop_ui:
		Events.interaction_prompt_cleared.emit()
		
		shop_ui.toggle_shop(shop_id)

extends Interactable

@export var dialog_key: String = "post_battle"

func _ready() -> void:
	super._ready()
	if prompt_message == "Interact":
		prompt_message = "Talk"

func _interact() -> void:
	Events.interaction_prompt_cleared.emit()
	
	DialogManager.start_dialog(dialog_key)
	
	set_process_input(false)
	set_collision_mask_value(4, false)

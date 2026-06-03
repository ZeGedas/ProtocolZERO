extends CanvasLayer

@onready var label: Label = $Control/Label

func _ready() -> void:
	visible = false
	
	Events.interaction_prompt_requested.connect(_on_prompt_requested)
	Events.interaction_prompt_cleared.connect(_on_prompt_cleared)

func _on_prompt_requested(prompt_text: String) -> void:
	label.text = prompt_text
	visible = true

func _on_prompt_cleared() -> void:
	visible = false

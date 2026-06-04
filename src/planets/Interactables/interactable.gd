class_name Interactable
extends Area2D

@export var prompt_message: String = "Interact"
var is_player_inside: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _input(event: InputEvent) -> void:
	var dialog_box = get_tree().current_scene.find_child("DialogBox", true, false)
	if dialog_box and dialog_box.visible:
		return

	if is_player_inside and event.is_action_pressed("interact"):
		_interact()
		get_viewport().set_input_as_handled()

func _interact() -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_player_inside = true
		Events.interaction_prompt_requested.emit("Press [E] to " + prompt_message)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_player_inside = false
		Events.interaction_prompt_cleared.emit()

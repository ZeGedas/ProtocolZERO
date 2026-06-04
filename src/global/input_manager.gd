extends Node

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		var current_scene = get_tree().current_scene
		if current_scene.has_node("MenuUI"):
			current_scene.get_node("MenuUI").toggle_menu()

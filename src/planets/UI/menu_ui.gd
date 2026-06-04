extends CanvasLayer

signal menu_closed

@export var is_main_menu: bool = true

func _ready():
	_connect_button("VBoxContainer/ResumeButton", _on_resume_button_pressed)
	_connect_button("VBoxContainer/StartButton", _on_start_button_pressed)
	_connect_button("VBoxContainer/ContinueButton", _on_continue_button_pressed)
	_connect_button("VBoxContainer/MainButton", _on_main_button_pressed)
	_connect_button("VBoxContainer/SaveButton", _on_save_button_pressed)
	_connect_button("VBoxContainer/SettingsButton", _on_settings_button_pressed)
	_connect_button("VBoxContainer/QuitButton", _on_quit_button_pressed)
	
	setup_menu_buttons()
	if is_main_menu:
		show()
	else:
		hide()

func _connect_button(path: String, callable: Callable):
	if has_node(path):
		var btn = get_node(path)
		if not btn.pressed.is_connected(callable):
			btn.pressed.connect(callable)

func setup_menu_buttons():
	var buttons = {
		"Resume": $VBoxContainer/ResumeButton if has_node("VBoxContainer/ResumeButton") else null,
		"Start": $VBoxContainer/StartButton if has_node("VBoxContainer/StartButton") else null,
		"Continue": $VBoxContainer/ContinueButton if has_node("VBoxContainer/ContinueButton") else null,
		"Main": $VBoxContainer/MainButton if has_node("VBoxContainer/MainButton") else null,
		"Save": $VBoxContainer/SaveButton if has_node("VBoxContainer/SaveButton") else null,
		"Settings": $VBoxContainer/SettingsButton if has_node("VBoxContainer/SettingsButton") else null,
		"Quit": $VBoxContainer/QuitButton if has_node("VBoxContainer/QuitButton") else null
	}
	
	for key in buttons:
		if buttons[key] != null:
			if is_main_menu:
				if key in ["Resume", "Main", "Save"]: buttons[key].hide()
			else:
				if key in ["Start", "Continue"]: buttons[key].hide()

func toggle_menu():
	if visible:
		hide()
		get_tree().paused = false
		menu_closed.emit()
	else:
		show()
		get_tree().paused = true


func _on_start_button_pressed():
	get_tree().paused = false
	SceneManager.change_scene("res://src/space/SpaceView.tscn")

func _on_resume_button_pressed():
	toggle_menu()

func _on_continue_button_pressed():
	SaveManager.load_game()
	toggle_menu()

func _on_main_button_pressed():
	get_tree().paused = false
	SceneManager.change_scene("res://src/planets/UI/main_menu.tscn")

func _on_save_button_pressed():
	SaveManager.save_game()
	toggle_menu()

func _on_settings_button_pressed():
	print("Settings paspaustas")

func _on_quit_button_pressed():
	get_tree().quit()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		if not is_main_menu:
			toggle_menu()
			get_viewport().set_input_as_handled()

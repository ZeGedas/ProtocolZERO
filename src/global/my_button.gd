extends Button
class_name MyButton

func _ready():
	pressed.connect(_on_pressed)

func _on_pressed():
	AudioManager.play_click_sfx()

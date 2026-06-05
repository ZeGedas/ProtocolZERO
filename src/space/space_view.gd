extends Node2D

func _ready() -> void:
	AudioManager.play_music("res://assets/music/Space.wav")
	await get_tree().create_timer(1.0).timeout
	
	DialogManager.start_dialog("intro")
	
	await get_tree().create_timer(10.0).timeout

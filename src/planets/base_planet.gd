extends Node2D

func _ready() -> void:
	AudioManager.play_music("res://assets/music/PlanetZenith.wav")
	if BattleManager.player_world_position != Vector2.ZERO:
		call_deferred("_restore_player_position")

func _restore_player_position():
	var player = find_child("Player", true, false)
	if player:
		player.global_position = BattleManager.player_world_position
		print("Žaidėjo pozicija sėkmingai atstatyta planetoje: ", name)
		BattleManager.player_world_position = Vector2.ZERO
	else:
		print("KLAIDA: Žaidėjas nerastas, pozicija nebus atstatyta.")

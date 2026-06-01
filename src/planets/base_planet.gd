extends Node2D

func _ready() -> void:
	if BattleManager.player_world_position != Vector2.ZERO:
		var player = find_child("Player", true, false)
		if player:
			player.global_position = BattleManager.player_world_position
			print("Žaidėjo pozicija sėkmingai atstatyta planetoje: ", name)
			
			BattleManager.player_world_position = Vector2.ZERO

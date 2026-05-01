extends Node

var player_team = []
var enemy_team = []
var return_scene: String = ""

func setup_battle(p_team: Array, e_team: Array, back_path: String):
	player_team = p_team
	enemy_team = e_team
	return_scene = back_path
	get_tree().change_scene_to_file("res://src/planets/battle/battle_scene.tscn")

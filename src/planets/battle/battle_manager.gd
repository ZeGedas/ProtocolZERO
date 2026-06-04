extends Node

var player_team = []
var enemy_team = []
var return_scene: String = ""

var player_world_position: Vector2 = Vector2.ZERO
var defeated_enemies: Array[String] = []
var active_enemy_id: String = ""

var is_encounter_on_cooldown: bool = false

var total_enemies_killed: int = 0
var total_enemies_spared: int = 0

func is_pacifist_run() -> bool:
	return total_enemies_killed > total_enemies_spared

func setup_battle(p_team: Array, e_team: Array, back_path: String, enemy_id: String, player_pos: Vector2):
	player_team = p_team
	enemy_team = e_team
	return_scene = back_path
	active_enemy_id = enemy_id
	player_world_position = player_pos
	SceneManager.change_scene("res://src/planets/battle/battle_scene.tscn")

func report_victory():
	if active_enemy_id != "":
		defeated_enemies.append(active_enemy_id)
	active_enemy_id = ""
	start_encounter_cooldown()

func report_defeat():
	print(BattleManager.active_enemy_id)
	if BattleManager.active_enemy_id == "zero_event":
		PartyManager.remove_member_from_party("Syn")
	active_enemy_id = ""
	start_encounter_cooldown()

func start_encounter_cooldown() -> void:
	is_encounter_on_cooldown = true
	await get_tree().create_timer(3.0).timeout
	is_encounter_on_cooldown = false
	print("Cooldown ended")

extends Node
class_name BattleTurnManager

signal turn_changed(active_fighter)

var turn_queue: Array = []
var battle_scene: Node2D

func setup(scene: Node2D, players: Array, enemies: Array) -> void:
	battle_scene = scene
	turn_queue.clear()
	turn_queue.append_array(players)
	turn_queue.append_array(enemies)
	
	# Pavyzdys, kaip padaryti įdomiau: galime išrikiuoti pagal greitį, 
	# bet jei skubi, paliekam paprastą eilę.

func start_battle() -> void:
	start_turn()

func start_turn() -> void:
	if turn_queue.size() == 0 or battle_scene.battle_ending: return
	
	var active_fighter = turn_queue[0]
	
	if not is_instance_valid(active_fighter):
		turn_queue.pop_front()
		start_turn()
		return
		
	if active_fighter.fighter_data.current_hp <= 0 or active_fighter.hp_bar.value <= 0:
		print(active_fighter.fighter_data.name, " yra miręs. Praleidžiamas ėjimas...")
		var dead_fighter = turn_queue.pop_front()
		turn_queue.push_back(dead_fighter)
		battle_scene._restore_player_turn_ui() 
		start_turn()
		return
		
	active_fighter.fighter_data.current_ap = min(
		active_fighter.fighter_data.current_ap + 5,
		active_fighter.fighter_data.max_ap
	)
	turn_changed.emit(active_fighter)

func end_turn() -> void:
	if battle_scene.battle_ending: return
	if turn_queue.size() > 0:
		var last_fighter = turn_queue.pop_front()
		turn_queue.push_back(last_fighter)
	start_turn()

func remove_from_queue(fighter) -> void:
	turn_queue.erase(fighter)

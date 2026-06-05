extends Node2D

@export var fighter_preview_scene: PackedScene
@export var ability_card_scene: PackedScene
@export var turn_icon_scene: PackedScene

@onready var turn_manager: BattleTurnManager = $TurnManager
@onready var battle_ai: BattleAI = $BattleAI

@onready var turn_order_list = $CanvasLayer/MarginContainer/TurnOrderList
@onready var abilities_list = $CanvasLayer/BattleHUD/MarginContainer/MainHBox/ScrollContainer/AbilitiesList
@onready var portrait_ui = $CanvasLayer/BattleHUD/MarginContainer/MainHBox/Portrait

@onready var moral_choice_ui = $CanvasLayer/MoralChoiceUI
@onready var spare_button = $CanvasLayer/MoralChoiceUI/PanelContainer/VBoxContainer/HBoxContainer/SpareButton
@onready var kill_button = $CanvasLayer/MoralChoiceUI/PanelContainer/VBoxContainer/HBoxContainer/KillButton

@onready var guard_button = $CanvasLayer/BattleHUD/MarginContainer/MainHBox/GuardButton
@onready var items_button = $CanvasLayer/BattleHUD/MarginContainer/MainHBox/ItemsButton
@onready var inventory_ui = $InventoryUI

@onready var ability_selection_ui = $AbilitySelectionUI

var player_fighters = []
var enemy_fighters = []
var battle_ending: bool = false
var current_target: Node2D = null

var is_selecting_item_target: bool = false
var selected_item_id: String = ""

func _ready() -> void:
	AudioManager.play_music("res://assets/music/Battle.wav")
	spawn_teams()
	if BattleManager.active_enemy_id == "zero_event":
		DialogManager.start_dialog("pre_battle")
	guard_button.pressed.connect(_on_guard_pressed)
	items_button.pressed.connect(_on_items_pressed)
	
	inventory_ui.item_used_in_battle.connect(_on_item_used_success)
	inventory_ui.item_selected_for_target.connect(_on_item_intent_selected)
	inventory_ui.inventory_closed.connect(_on_inventory_closed_without_selection)
	
	turn_manager.turn_changed.connect(_on_turn_changed)
	turn_manager.setup(self, player_fighters, enemy_fighters)
	
	update_turn_queue_visuals()
	turn_manager.start_battle()

func _on_turn_changed(active_fighter) -> void:
	update_turn_queue_visuals()
	cancel_item_selection()
	
	active_fighter.fighter_data["is_guarding"] = false 
	print(active_fighter.fighter_data.name, " gynyba išjungta, laukia veiksmų.")
	
	if active_fighter.fighter_data.is_player:
		update_character_ui(active_fighter.fighter_data.name)
		active_fighter.update_ui_elements()
		abilities_list.show()
		guard_button.show()
		items_button.show()
	else:
		abilities_list.hide()
		guard_button.hide()
		items_button.hide()
		_process_enemy_turn(active_fighter)

func _process_enemy_turn(attacker) -> void:
	print("Enemy ", attacker.fighter_data.name, " turn...")
	await get_tree().create_timer(1.0).timeout
	
	battle_ai.execute_enemy_turn(attacker, player_fighters, enemy_fighters)
	
	await get_tree().create_timer(1.0).timeout
	turn_manager.end_turn()

func _on_item_intent_selected(item_id: String):
	is_selecting_item_target = true
	selected_item_id = item_id
	
	var item_data = InventoryManager.item_database[item_id]
	print("Pasirinktas daiktas: ", item_data["name"], ". Pasirinkite komandos narį.")
	
	abilities_list.hide()
	guard_button.hide()
	items_button.hide()
	
	for fighter in player_fighters:
		if is_instance_valid(fighter):
			fighter.set_selection(true) 
			fighter.modulate = Color(0.6, 0.8, 1.0)

func cancel_item_selection():
	is_selecting_item_target = false
	selected_item_id = ""
	for fighter in player_fighters:
		if is_instance_valid(fighter):
			fighter.set_selection(false)
			if fighter.fighter_data.current_hp <= 0:
				fighter.modulate = Color(0.4, 0.4, 0.4, 0.3)
			else:
				fighter.modulate = Color(1, 1, 1, 1.0)

func _on_ability_selected(ability: Ability, caster_name: String):
	if current_target == null: return
	
	var active_fighter = turn_manager.turn_queue[0]
	
	active_fighter.fighter_data.current_ap -= ability.ap_cost
	print(active_fighter.fighter_data.name, " left AP: ", active_fighter.fighter_data.current_ap)
	
	active_fighter.update_ui_elements()
	
	if ability is DamageAbility:
		current_target.take_damage(ability.damage)
		
	abilities_list.hide()
	await get_tree().create_timer(1.0).timeout
	turn_manager.end_turn()

func _on_guard_pressed() -> void:
	var active_fighter = turn_manager.turn_queue[0]
	if active_fighter and active_fighter.fighter_data.is_player:
		active_fighter.fighter_data["is_guarding"] = true
		print(active_fighter.fighter_data.name, " pasirinko gynybinę pozą. Žala mažės 50%.")
		
		abilities_list.hide()
		guard_button.hide()
		
		await get_tree().create_timer(0.8).timeout
		turn_manager.end_turn()

func _on_items_pressed() -> void:
	var active_fighter = turn_manager.turn_queue[0]
	if active_fighter and active_fighter.fighter_data.is_player:
		abilities_list.hide()
		guard_button.hide()
		items_button.hide()
		
		inventory_ui.toggle_inventory(true)

func _on_inventory_closed_without_selection():
	if not is_selecting_item_target:
		_restore_player_turn_ui()

# --- SĄRAŠŲ IR MIGRACIJOS LOGIKA ---

func spawn_teams() -> void:
	for i in range(BattleManager.player_team.size()):
		var p_name = BattleManager.player_team[i]
		var pos = $PlayerPositions.get_child(i).global_position
		create_fighter(p_name, pos, true)
	
	for i in range(BattleManager.enemy_team.size()):
		var e_name = BattleManager.enemy_team[i]
		if i < $EnemyPositions.get_child_count():
			var pos = $EnemyPositions.get_child(i).global_position
			create_fighter(e_name, pos, false)

func create_fighter(fighter_name: String, pos: Vector2, is_player: bool):
	var fighter = fighter_preview_scene.instantiate()
	var stats = null
	var current_hp = 0
	var max_hp = 0
	
	if is_player:
		var p_data = PartyManager.party_data[fighter_name]
		stats = p_data.stats
		current_hp = p_data.current_hp
		max_hp = stats.max_hp
	else:
		var path = "res://src/planets/abilities/characters/" + fighter_name + ".tres"
		if FileAccess.file_exists(path):
			var base_stats = load(path)
			if base_stats:
				stats = base_stats.duplicate()
				current_hp = stats.max_hp
				max_hp = stats.max_hp
		else:
			current_hp = 50
			max_hp = 50
	
	var max_ap = stats.max_ap if stats and "max_ap" in stats else 5
	
	fighter.fighter_data = {
		"name": fighter_name,
		"current_hp": current_hp,
		"max_hp": max_hp,
		"current_ap": max_ap,
		"max_ap": max_ap,
		"is_player": is_player,
		"is_guarding": false
	}
	
	fighter.global_position = pos
	add_child(fighter)
	
	fighter.defeated.connect(_on_fighter_defeated)
	fighter.clicked.connect(_on_fighter_clicked)
	
	if is_player: 
		player_fighters.append(fighter)
	else: 
		enemy_fighters.append(fighter)
		if enemy_fighters.size() == 1:
			select_target(fighter)

func generate_ability_buttons(fighter_name: String):
	for child in abilities_list.get_children():
		child.queue_free()
	
	var data = PartyManager.party_data[fighter_name]
	var abilities = data.stats.abilities
	
	var active_fighter = turn_manager.turn_queue[0]
	var current_ap = active_fighter.fighter_data.current_ap
	
	for ability in abilities:
		var card = ability_card_scene.instantiate()
		abilities_list.add_child(card)
		
		card.get_node("MarginContainer/VBoxContainer/NameLabel").text = ability.name
		var description = "AP: " + str(ability.ap_cost)
		if ability is DamageAbility:
			description += "\nDMG: " + str(ability.damage)
		card.get_node("MarginContainer/VBoxContainer/DescLabel").text = description
		
		if current_ap < ability.ap_cost:
			card.disabled = true
			card.modulate = Color(0.5, 0.5, 0.5, 0.7)
		else:
			card.pressed.connect(_on_ability_selected.bind(ability, fighter_name))

func _on_fighter_defeated(fighter):
	if fighter == current_target:
		current_target = null
		
	if fighter in enemy_fighters:
		enemy_fighters.erase(fighter)
		turn_manager.remove_from_queue(fighter)
		fighter.queue_free()
		if enemy_fighters.size() > 0:
			select_target(enemy_fighters[0])
	elif fighter in player_fighters:
		print(fighter.fighter_data.name, " krito, bet lieka ekrane laukti prikėlimo.")
		fighter.modulate = Color(0.4, 0.4, 0.4, 0.3)
		if fighter.has_method("set_selection"):
			fighter.set_selection(false)
			
	check_battle_status()
	update_turn_queue_visuals()

func _on_fighter_clicked(fighter):
	if is_selecting_item_target:
		if fighter in player_fighters:
			_apply_item_to_fighter(fighter)
	else:
		if fighter in enemy_fighters:
			select_target(fighter)

func _apply_item_to_fighter(target_fighter_node):
	var was_dead = target_fighter_node.fighter_data.current_hp <= 0
	var success = InventoryManager.use_item(selected_item_id, target_fighter_node.fighter_data)
	
	if success:
		print("Sėkmingai panaudotas ", selected_item_id, " ant ", target_fighter_node.fighter_data.name)
		
		if was_dead and target_fighter_node.fighter_data.current_hp > 0:
			target_fighter_node.modulate = Color(1, 1, 1, 1.0)
			if turn_manager.has_method("add_to_queue"):
				turn_manager.add_to_queue(target_fighter_node)
				
		cancel_item_selection()
		inventory_ui.item_used_in_battle.emit()
	else:
		print("Nepavyko panaudoti daikto!")
		cancel_item_selection()
		inventory_ui.toggle_inventory(true)

func _on_item_used_success() -> void:
	print("Kova užfiksavo daikto panaudojimą. Atnaujiname UI ir baigiame ėjimą.")
	
	for fighter in player_fighters:
		if is_instance_valid(fighter) and fighter.has_method("update_ui_elements"):
			fighter.update_ui_elements()
			if fighter.fighter_data.current_hp <= 0:
				fighter.modulate = Color(0.4, 0.4, 0.4, 0.3)
			else:
				fighter.modulate = Color(1, 1, 1, 1.0)
				
	abilities_list.hide()
	guard_button.hide()
	items_button.hide()
	
	await get_tree().create_timer(0.8).timeout
	turn_manager.end_turn()

func select_target(fighter):
	if current_target: current_target.set_selection(false)
	current_target = fighter
	current_target.set_selection(true)

func update_character_ui(fighter_name: String):
	var portrait_path = "res://assets/sprites/characters/portraits/" + fighter_name.to_lower() + ".png"
	portrait_ui.texture = load(portrait_path) if FileAccess.file_exists(portrait_path) else null
	generate_ability_buttons(fighter_name)

func update_turn_queue_visuals():
	for child in turn_order_list.get_children(): child.queue_free()
	
	for i in range(turn_manager.turn_queue.size()):
		var fighter = turn_manager.turn_queue[i]
		if not is_instance_valid(fighter): continue
		
		var icon = turn_icon_scene.instantiate()
		turn_order_list.add_child(icon)
		icon.get_node("TextureRect").texture = fighter.sprite.texture
		
		if not fighter.fighter_data.is_player:
			icon.modulate = Color(1, 0.5, 0.5)
		
		if i == 0:
			icon.custom_minimum_size = Vector2(80, 80)
			icon.modulate.a = 1.0
		else:
			icon.modulate.a = 0.7

# --- KLAIDŲ IR BAIGTIES VALDYMAS ---

func _unhandled_input(event):
	if is_selecting_item_target and (event.is_action_pressed("ui_cancel") or event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
		print("Daikto pasirinkimas atšauktas, grįžtama į inventorių.")
		cancel_item_selection()
		inventory_ui.toggle_inventory(true)

func check_battle_status():
	if battle_ending: return true
	
	var alive_players = player_fighters.filter(func(f): return f.fighter_data.current_hp > 0)
	
	if alive_players.size() == 0:
		battle_ending = true
		lose_battle()
		return true
	if enemy_fighters.size() == 0:
		battle_ending = true
		win_battle()
		return true
	return false

func win_battle():
	var final_stats = {}
	for p in player_fighters:
		if is_instance_valid(p):
			final_stats[p.fighter_data.name] = { 
				"hp": p.fighter_data.current_hp, 
				"ap": p.fighter_data.current_ap 
			}

	PartyManager.update_party_state(final_stats)
	
	await SceneManager.fade_to_black(0.4)
	$CanvasLayer/BattleHUD.hide()
	$CanvasLayer/MarginContainer/TurnOrderList.hide()
	
	for fighter in player_fighters + enemy_fighters:
		if is_instance_valid(fighter): 
			fighter.hide()

	var xp_gained = randi_range(50, 85)
	var credits_gained = randi_range(20, 50)
	PartyManager.award_battle_rewards(xp_gained, credits_gained)
	
	_setup_moral_choice_elements(xp_gained, credits_gained)
	
	await SceneManager.fade_from_black(0.4)

func lose_battle():
	$CanvasLayer/BattleHUD.hide()
	$CanvasLayer/MarginContainer/TurnOrderList.hide()

	var defeat_stats = {}
	for p in player_fighters:
		if is_instance_valid(p):
			defeat_stats[p.fighter_data.name] = { "hp": 1, "ap": 0 }
	
	PartyManager.update_party_state(defeat_stats)
	
	PartyManager.award_defeat_rewards(20)
	
	BattleManager.report_defeat()
	
	for fighter in player_fighters:
		if is_instance_valid(fighter):
			fighter.hide()
	
	await get_tree().create_timer(1.5).timeout
	
	_check_and_trigger_level_ups()

func _setup_moral_choice_elements(xp_gained: int, credits_gained: int):
	var enemy_count = enemy_fighters.size()
	if enemy_count == 0:
		enemy_count = BattleManager.enemy_team.size()
	
	var desc_label = $CanvasLayer/MoralChoiceUI/PanelContainer/VBoxContainer/Label2
	if desc_label:
		desc_label.text = "Gained: +" + str(xp_gained) + " XP and " + str(credits_gained) + " Credits.\n\nDecide the fate of the NSO remnants..."
	
	moral_choice_ui.modulate.a = 1.0
	moral_choice_ui.show()
	
	if spare_button.pressed.is_connected(_on_spare_pressed): spare_button.pressed.disconnect(_on_spare_pressed)
	if kill_button.pressed.is_connected(_on_kill_pressed): kill_button.pressed.disconnect(_on_kill_pressed)
	
	spare_button.pressed.connect(_on_spare_pressed.bind(enemy_count))
	kill_button.pressed.connect(_on_kill_pressed.bind(enemy_count))

# --- PATRAUKLI MIGRACIJOS IR PEREIDAMUMO LOGIKA ---

func _check_and_trigger_level_ups():
	if PartyManager.level_up_queue.size() == 0:
		print("DEBUG_LEVEL_UP: No level ups, returning to world.")
		SceneManager.change_scene(BattleManager.return_scene)
		return
		
	await SceneManager.fade_from_black(0.3)
	
	if is_instance_valid(ability_selection_ui):
		if ability_selection_ui.ability_selected.is_connected(_on_character_chosen_ability):
			ability_selection_ui.ability_selected.disconnect(_on_character_chosen_ability)
		
		ability_selection_ui.ability_selected.connect(_on_character_chosen_ability)
			
		_process_next_level_up()
	else:
		print("DEBUG_LEVEL_UP: ERROR - ability_selection_ui invalid! Returning anyway.")
		SceneManager.change_scene(BattleManager.return_scene)

func _process_next_level_up():
	if PartyManager.level_up_queue.size() == 0:
		print("DEBUG_LEVEL_UP: All level ups processed, changing scene via SceneManager.")
		SceneManager.change_scene(BattleManager.return_scene)
		return
		
	var choice = PartyManager.level_up_queue[0]
	var char_name = choice["char_name"]
	var level = choice["level"]
	
	var stats = PartyManager.party_data[char_name].stats
	var available_pool = stats.get_pool_for_level(level)
	
	print("DEBUG_LEVEL_UP: Checking ", char_name, " for level ", level, ". Pool size: ", available_pool.size())
	
	if available_pool.size() > 0:
		if is_instance_valid(ability_selection_ui):
			print("DEBUG_LEVEL_UP: Showing UI for ", char_name)
			var tween = create_tween()
			tween.tween_property(ability_selection_ui, "modulate:a", 0.0, 0.0)
			ability_selection_ui.setup_selection(char_name, level, available_pool)
			tween.tween_property(ability_selection_ui, "modulate:a", 1.0, 0.3) 
		else:
			print("DEBUG_LEVEL_UP: ERROR - ability_selection_ui invalid!")
			PartyManager.level_up_queue.pop_front()
			_process_next_level_up()
	else:
		print("DEBUG_LEVEL_UP: ", char_name, " has no choices for level ", level, ". Skipping.")
		PartyManager.level_up_queue.pop_front()
		_process_next_level_up()

func _on_character_chosen_ability(char_name: String, chosen_ability: Ability):
	print("DEBUG_LEVEL_UP: Character ", char_name, " chose ability: ", chosen_ability.name)
	PartyManager.learn_ability(char_name, chosen_ability)
	
	var tween = create_tween()
	tween.tween_property(ability_selection_ui, "modulate:a", 0.0, 0.2)
	await tween.finished
	
	PartyManager.level_up_queue.pop_front()
	_process_next_level_up()

func _on_spare_pressed(enemy_count: int):
	BattleManager.total_enemies_spared += enemy_count
	print("Enemies spared. Total: ", BattleManager.total_enemies_spared)
	finish_battle_migration()

func _on_kill_pressed(enemy_count: int):
	BattleManager.total_enemies_killed += enemy_count
	print("Enemies killed. Total: ", BattleManager.total_enemies_killed)
	finish_battle_migration()
	
func finish_battle_migration():
	BattleManager.report_victory()
	await SceneManager.fade_to_black(0.3)
	moral_choice_ui.hide()
	_check_and_trigger_level_ups()

func _restore_player_turn_ui():
	var active_fighter = turn_manager.turn_queue[0] if turn_manager.turn_queue.size() > 0 else null
	
	if active_fighter and is_instance_valid(active_fighter):
		if active_fighter.fighter_data.is_player and active_fighter.fighter_data.current_hp > 0:
			abilities_list.show()
			guard_button.show()
			items_button.show()
		else:
			abilities_list.hide()
			guard_button.hide()
			items_button.hide()

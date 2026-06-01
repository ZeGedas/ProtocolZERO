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

var player_fighters = []
var enemy_fighters = []
var battle_ending: bool = false
var current_target: Node2D = null

func _ready() -> void:
	spawn_teams()
	
	turn_manager.turn_changed.connect(_on_turn_changed)
	turn_manager.setup(self, player_fighters, enemy_fighters)
	
	update_turn_queue_visuals()
	turn_manager.start_battle()

func _on_turn_changed(active_fighter) -> void:
	update_turn_queue_visuals()
	
	if active_fighter.fighter_data.is_player:
		update_character_ui(active_fighter.fighter_data.name)
		active_fighter.update_ui_elements()
		abilities_list.show()
	else:
		abilities_list.hide()
		_process_enemy_turn(active_fighter)

func _process_enemy_turn(attacker) -> void:
	print("Enemy ", attacker.fighter_data.name, " turn...")
	await get_tree().create_timer(1.0).timeout
	
	battle_ai.execute_enemy_turn(attacker, player_fighters, enemy_fighters)
	
	await get_tree().create_timer(1.0).timeout
	turn_manager.end_turn()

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
		"is_player": is_player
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
	if fighter in player_fighters:
		player_fighters.erase(fighter)
	if fighter in enemy_fighters:
		enemy_fighters.erase(fighter)
		if enemy_fighters.size() > 0:
			select_target(enemy_fighters[0])
	
	turn_manager.remove_from_queue(fighter)
	check_battle_status()
	update_turn_queue_visuals()

func _on_fighter_clicked(fighter):
	if fighter in enemy_fighters:
		select_target(fighter)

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

func check_battle_status():
	if battle_ending: return true
	if player_fighters.size() == 0:
		battle_ending = true
		lose_battle()
		return true
	if enemy_fighters.size() == 0:
		battle_ending = true
		win_battle()
		return true
	return false

func win_battle():
	for p in player_fighters:
		PartyManager.update_member_stats(p.label.text, p.hp_bar.value, 0)
	
	show_moral_choice_ui()

func lose_battle():
	for p in player_fighters: 
		PartyManager.update_member_stats(p.label.text, 1, 0)
	BattleManager.report_defeat()
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file(BattleManager.return_scene)

func show_moral_choice_ui():
	var enemy_count = enemy_fighters.size()
	if enemy_count == 0:
		enemy_count = BattleManager.enemy_team.size()
	
	moral_choice_ui.show()
	
	if spare_button.pressed.is_connected(_on_spare_pressed): spare_button.pressed.disconnect(_on_spare_pressed)
	if kill_button.pressed.is_connected(_on_kill_pressed): kill_button.pressed.disconnect(_on_kill_pressed)
	
	spare_button.pressed.connect(_on_spare_pressed.bind(enemy_count))
	kill_button.pressed.connect(_on_kill_pressed.bind(enemy_count))

func _on_spare_pressed(enemy_count: int):
	BattleManager.total_enemies_spared += enemy_count
	print("Enemies spared. Total: ", BattleManager.total_enemies_spared)
	finish_battle_migration()

func _on_kill_pressed(enemy_count: int):
	BattleManager.total_enemies_killed += enemy_count
	print("Enemies killed. Total: ", BattleManager.total_enemies_killed)
	finish_battle_migration()
	
func finish_battle_migration():
	var tween = create_tween()
	tween.tween_property(moral_choice_ui, "color", Color(0, 0, 0, 1.0), 0.4)
	
	# Iškviečiame pergalės raportą
	BattleManager.report_victory()
	
	await tween.finished
	get_tree().change_scene_to_file(BattleManager.return_scene)

extends Node2D

@export var fighter_preview_scene: PackedScene
@export var ability_card_scene: PackedScene

var turn_queue = []
@export var turn_icon_scene: PackedScene
@onready var turn_order_list = $CanvasLayer/MarginContainer/TurnOrderList

@onready var abilities_list = $CanvasLayer/BattleHUD/MarginContainer/MainHBox/ScrollContainer/AbilitiesList
@onready var portrait_ui = $CanvasLayer/BattleHUD/MarginContainer/MainHBox/Portrait
var player_fighters = []
var enemy_fighters = []

var current_player_index: int = 0

var battle_ending: bool = false
var current_target: Node2D = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_teams()
	turn_queue.append_array(player_fighters)
	turn_queue.append_array(enemy_fighters)
	update_turn_queue_visuals()
	start_turn()

func start_turn():
	if turn_queue.size() == 0: return
	var active_fighter = turn_queue[0]
	if active_fighter.fighter_data.is_player:
		update_character_ui(active_fighter.fighter_data.name)
		abilities_list.show()
	else:
		abilities_list.hide()
		enemy_turn()
	update_turn_queue_visuals()

func end_turn():
	var last_fighter = turn_queue.pop_front()
	turn_queue.push_back(last_fighter)
	start_turn()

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
			push_error("Enemy recourse not found: " + path)
			current_hp = 50
			max_hp = 50
	
	fighter.fighter_data = {
		"name": fighter_name,
		"current_hp": current_hp,
		"max_hp": max_hp,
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
	
	for ability in abilities:
		var card = ability_card_scene.instantiate()
		abilities_list.add_child(card)
		card.get_node("MarginContainer/VBoxContainer/NameLabel").text = ability.name
		var description = "AP: " + str(ability.ap_cost)
		if ability is DamageAbility:
			description += "\nDMG: " + str(ability.damage)
		card.get_node("MarginContainer/VBoxContainer/DescLabel").text = description
		card.pressed.connect(_on_ability_selected.bind(ability, fighter_name))

func _on_ability_selected(ability: Ability, caster_name: String):
	if current_target == null:
		return
	if ability is DamageAbility:
		current_target.take_damage(ability.damage)
	abilities_list.hide()
	await get_tree().create_timer(1.0).timeout
	end_turn()

func enemy_turn():
	print("Enemy turn...")
	if enemy_fighters.size() == 0 or player_fighters.size() == 0:
		return
	
	var attacker = turn_queue[0]
	var target = player_fighters.pick_random()
	await get_tree().create_timer(1.0).timeout
	
	var damage = 10
	target.take_damage(damage)
	
	await get_tree().create_timer(1.0).timeout
	end_turn()

func next_player_turn():
	current_player_index += 1
	if current_player_index >= BattleManager.player_team.size():
		current_player_index = 0
		enemy_turn()
	else:
		var next_name = BattleManager.player_team[current_player_index]
		update_character_ui(next_name)
		abilities_list.show()

func check_battle_status():
	if battle_ending: return true
	
	var all_enemies_dead = true
	for e in enemy_fighters:
		if e.hp_bar.value > 0:
			all_enemies_dead = false
	
	if all_enemies_dead:
		battle_ending = true
		win_battle()
		return true
	
	var all_players_dead = true
	for p in player_fighters:
		if p.hp_bar.value > 0:
			all_players_dead = false
	
	if all_players_dead:
		battle_ending = true
		lose_battle()
		return true
	
	return false
	
func win_battle():
	for p in player_fighters:
		PartyManager.update_member_stats(p.label.text, p.hp_bar.value, 0)
	await get_tree().create_timer(1.5).timeout
	
	var tree = get_tree()
	if tree:
		tree.change_scene_to_file(BattleManager.return_scene)

func lose_battle():
	for p in player_fighters: 
		PartyManager.update_member_stats(p.label.text, 1, 0)
	await get_tree().create_timer(1.5).timeout
	
	var tree = get_tree()
	if tree:
		tree.change_scene_to_file(BattleManager.return_scene)

func _on_fighter_defeated(fighter):
	if fighter == current_target:
		current_target = null
	if fighter in player_fighters:
		player_fighters.erase(fighter)
	if fighter in enemy_fighters:
		enemy_fighters.erase(fighter)
		if enemy_fighters.size() > 0:
			select_target(enemy_fighters[0])
	
	turn_queue.erase(fighter)
	update_turn_queue_visuals()
	check_battle_status()
	update_turn_queue_visuals()

func _on_fighter_clicked(fighter):
	if fighter in enemy_fighters:
		select_target(fighter)

func select_target(fighter):
	if current_target:
		current_target.set_selection(false)
	
	current_target = fighter
	current_target.set_selection(true)
	print(current_target.fighter_name_id)

func update_character_ui(fighter_name: String):
	var portrait_path = "res://assets/sprites/characters/portraits/" + fighter_name.to_lower() + ".png"
	
	if FileAccess.file_exists(portrait_path):
		portrait_ui.texture = load(portrait_path)
	else:
		portrait_ui.texture = null
		print("Portrait not found: ", portrait_path)
	
	generate_ability_buttons(fighter_name)

func update_turn_queue_visuals():
	for child in turn_order_list.get_children():
		child.queue_free()
	
	for i in range(turn_queue.size()):
		var fighter = turn_queue[i]
		var icon = turn_icon_scene.instantiate()
		turn_order_list.add_child(icon)
		
		var tex_rect = icon.get_node("TextureRect")
		tex_rect.texture = fighter.sprite.texture
		
		if not fighter.fighter_data.is_player:
			icon.modulate = Color(1, 0.5, 0.5)
		
		if i == 0:
			icon.custom_minimum_size = Vector2(80, 80)
			icon.modulate.a = 1.0
		else:
			icon.modulate.a = 0.7

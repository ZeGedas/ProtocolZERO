extends Node
class_name BattleAI

func execute_enemy_turn(attacker: Node2D, players: Array, enemies: Array) -> void:
	var enemy_name = attacker.fighter_data.name.to_lower()
	
	if "private" in enemy_name:
		var target = _get_tactical_target(players)
		if target: _logic_nso_private(attacker, target)
	elif "sergeant" in enemy_name:
		var target = _get_tactical_target(players)
		if target: _logic_nso_sergeant(attacker, target)
	elif "support" in enemy_name:
		_logic_nso_support(attacker, players, enemies)
	else:
		var target = _get_tactical_target(players)
		if target: _logic_nso_private(attacker, target)

# 60% tikimybė, kad puls silpniausią (mažiausiai HP turintį) žaidėją
# 40% tikimybė, kad puls visiškai atsitiktinį gyvą žaidėją
func _get_tactical_target(players: Array) -> Node2D:
	var alive_players = []
	for p in players:
		if is_instance_valid(p) and p.fighter_data.current_hp > 0:
			alive_players.append(p)
			
	if alive_players.size() == 0: return null
	
	var roll = randi_range(1, 100)
	
	if roll <= 60:
		var lowest_hp_target = alive_players[0]
		for p in alive_players:
			if p.fighter_data.current_hp < lowest_hp_target.fighter_data.current_hp:
				lowest_hp_target = p
		return lowest_hp_target
	else:
		return alive_players[randi() % alive_players.size()]

# 70% tikimybė gydyti tą, kurio HP procentas mažiausias
# 30% tikimybė gydyti bet kurį kitą sužeistą draugą (kurio HP < 100%)
func _get_tactical_ally(enemies: Array) -> Node2D:
	var injured_allies = []
	var lowest_hp_ally = null
	var lowest_hp_pct = 1.0
	
	for e in enemies:
		if is_instance_valid(e) and e.fighter_data.current_hp > 0:
			var hp_pct = float(e.fighter_data.current_hp) / float(e.fighter_data.max_hp)
			if hp_pct < 1.0:
				injured_allies.append(e)
			if hp_pct < lowest_hp_pct:
				lowest_hp_pct = hp_pct
				lowest_hp_ally = e
				
	if injured_allies.size() == 0: return null
	
	var roll = randi_range(1, 100)
	
	# Jei yra labai kritinė būklė, ignoruojam tikimybes ir gelbėjam jį
	if lowest_hp_pct < 0.3:
		return lowest_hp_ally
		
	if roll <= 70:
		return lowest_hp_ally
	else:
		return injured_allies[randi() % injured_allies.size()]

#NSO PRIVATE
func _logic_nso_private(attacker: Node2D, target: Node2D) -> void:
	var damage = randi_range(10, 15)
	if target.fighter_data.get("is_guarding", false):
		damage = int(damage / 2)
		print("Guarding ")
	print(attacker.fighter_data.name, " naudoja Pulsar Pistol -> ", target.fighter_data.name)
	target.take_damage(damage)

#NSO SERGEANT
func _logic_nso_sergeant(attacker: Node2D, target: Node2D) -> void:
	var damage = randi_range(20, 30)
	if target.fithter_data.get("is_guarding", false):
		damage = int(damage / 2)
		print("Guarding ")
	print(attacker.fighter_data.name, " naudoja Pulsar Rifle -> ", target.fighter_data.name)
	target.take_damage(damage)

#NSO SUPPORT
func _logic_nso_support(attacker: Node2D, players: Array, enemies: Array) -> void:
	var ally_to_heal = _get_tactical_ally(enemies)
	
	if ally_to_heal:
		print(attacker.fighter_data.name, " taktiniu sprendimu gydo ", ally_to_heal.fighter_data.name)
		var heal_amount = randi_range(15, 25)
		ally_to_heal.heal(heal_amount)
	else:
		var target = _get_tactical_target(players)
		if target:
			var damage = 8
			if target.fighter_data.get("is_guarding", false):
				damage = int(damage / 2)
			print(attacker.fighter_data.name, " atakuoja -> ", target.fighter_data.name, " (Žala: ", damage, ")")
			target.take_damage(damage)

extends Interactable

func _ready() -> void:
	super._ready()
	if prompt_message == "Interact":
		prompt_message = "Talk"

func _interact() -> void:
	if PartyManager.get_remus_level() < 10:
		DialogManager.start_dialog("guards_busy")
		return

	var player_team = PartyManager.get_active_party_names()
	var enemy_team = []
	var event_id = ""

	if BattleManager.total_enemies_spared > BattleManager.total_enemies_killed:
		DialogManager.start_dialog("gamma_betrayal_dialog")
		PartyManager.add_member_to_party("Gamma")
		enemy_team = ["Alpha", "Beta"]
		event_id = "gamma_betrayal_event"
	else:
		DialogManager.start_dialog("full_fight_dialog")
		enemy_team = ["Alpha", "Beta", "Gamma"]
		event_id = "full_fight_event"
		
	open_gate()
	
	var current_scene_path = get_tree().current_scene.scene_file_path
	
	await get_tree().create_timer(1.0).timeout 
	
	BattleManager.setup_battle(player_team, enemy_team, current_scene_path, event_id, Vector2.ZERO)
	get_tree().change_scene_to_file("res://src/scenes/BattleScene.tscn")

func open_gate():
	if has_node("StaticBody2D/CollisionShape2D"):
		$StaticBody2D/CollisionShape2D.set_deferred("disabled", true)
	
	set_process_input(false)
	set_process(false)

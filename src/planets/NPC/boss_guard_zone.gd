extends Interactable

@export var zone_event_id: String = "full_fight_event"

func _ready() -> void:
	super._ready()
	
	if zone_event_id in BattleManager.defeated_enemies:
		queue_free()
		return

	if prompt_message == "Interact":
		prompt_message = "Talk"

func _interact() -> void:
	if PartyManager.get_remus_level() < 10:
		DialogManager.start_dialog("guards_busy")
		return
	
	var player_team = PartyManager.get_active_party_names()
	var enemy_team = []
	
	if BattleManager.total_enemies_spared > BattleManager.total_enemies_killed:
		PartyManager.add_member_to_party("Gamma")
		enemy_team = ["Alpha", "Beta"]
		zone_event_id = "gamma_betrayal_event"
		DialogManager.start_dialog("gamma_betrayal_dialog")
	else:
		enemy_team = ["Alpha", "Beta", "Gamma"]
		zone_event_id = "full_fight_event"
		DialogManager.start_dialog("full_fight_dialog")
	
	await DialogManager.dialog_finished
	
	open_gate()
	
	var current_scene_path = get_tree().current_scene.scene_file_path
	BattleManager.setup_battle(player_team, enemy_team, current_scene_path, zone_event_id, Vector2.ZERO)
	get_tree().change_scene_to_file("res://src/scenes/BattleScene.tscn")

func open_gate():
	if has_node("StaticBody2D/CollisionShape2D"):
		$StaticBody2D/CollisionShape2D.set_deferred("disabled", true)
	
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.hide()
	
	set_process_input(false)
	set_process(false)

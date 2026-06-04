extends CanvasLayer

@onready var label: Label = $MainControl/Label

var current_planet_data: PlanetData = null

func _ready() -> void:
	visible = false
	
	Events.near_planet.connect(_on_near_planet)
	Events.left_planet.connect(_on_left_planet)

func _on_near_planet(data: PlanetData) -> void:
	current_planet_data = data
	label.text = "Press [E] to land on " + data.planet_name
	visible = true

func _on_left_planet() -> void:
	current_planet_data = null
	visible = false

func _process(delta: float) -> void:
	if visible and current_planet_data:
		if Input.is_action_just_pressed("interact"):
			land_on_planet()

func land_on_planet() -> void:
	if current_planet_data.planet_name == "Zenith" and not StoryManager.has_met_general_zero:
		trigger_scripted_battle()
	else:
		get_tree().change_scene_to_file(current_planet_data.scene_to_load)

func trigger_scripted_battle():
	StoryManager.has_met_general_zero = true
	
	var player_team = PartyManager.get_active_party_names()
	var enemy_team = ["General Zero"]
	
	var return_path = current_planet_data.scene_to_load
	
	BattleManager.setup_battle(player_team, enemy_team, return_path, "zero_event", Vector2.ZERO)

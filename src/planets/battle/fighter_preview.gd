extends Node2D

signal defeated(fighter)
signal clicked(fighter)

var fighter_data = null

@onready var selection_visual = $SelectionVisual
@onready var sprite = $Sprite2D
@onready var label = $Label
@onready var hp_bar = $ProgressBar

var is_player_char: bool = false
var current_ap: int = 0
var fighter_name_id: String = ""

func _ready() -> void:
	if fighter_data:
		_render_character()
	set_selection(false)

func _on_area_2d_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("Pataikyta")
		clicked.emit(self)

func set_selection(is_selected: bool):
	var visual = get_node_or_null("SelectionVisual")
	if visual:
		visual.visible = is_selected

func _render_character() -> void:
	var f_name = fighter_data.name
	var texture_path = "res://assets/sprites/characters/" + f_name.to_lower() + ".png"
	
	if FileAccess.file_exists(texture_path):
		sprite.texture = load(texture_path)
		sprite.scale = Vector2(2, 2)
	else:
		print(f_name)
	
	label.text = f_name.capitalize()
	hp_bar.max_value = fighter_data.max_hp
	hp_bar.value = fighter_data.current_hp
	
	if not fighter_data.is_player:
		sprite.flip_h = true
	
	await get_tree().process_frame
	if sprite.texture:
		var visual_height = (sprite.texture.get_height() * sprite.scale.y)
		label.position.y = -(visual_height / 2) - 60
		label.position.x = -label.size.x / 2

func take_damage(amount: int):
	hp_bar.value -= amount
	var tween = create_tween()
	tween.tween_property(sprite, "position:x", 10, 0.05)
	tween.tween_property(sprite, "position:x", -10, 0.05)
	tween.tween_property(sprite, "position:x", 0, 0.05)
	sprite.modulate = Color.RED
	tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.2)
	
	if hp_bar.value <= 0:
		die()

func die():
	print(label.text, " defeated!")
	defeated.emit(self)
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0, 0.5)
	tween.tween_callback(queue_free)

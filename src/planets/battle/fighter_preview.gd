extends Node2D

signal defeated(fighter)
signal clicked(fighter)

var fighter_data = null

@onready var selection_visual = $SelectionVisual
@onready var sprite = $Sprite2D
@onready var label = $Label
@onready var hp_bar = $VBoxContainer/HPBar
@onready var ap_label = $VBoxContainer/APLabel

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
		var tex = load(texture_path)
		sprite.texture = tex
		
		if f_name.to_lower() == "syn":
			sprite.scale = Vector2(1.0, 1.0)
		else:
			sprite.scale = Vector2(2, 2)
	else:
		print(f_name)
	
	label.text = f_name.capitalize()
	update_ui_elements()
	
	if not fighter_data.is_player:
		sprite.flip_h = true
	
	await get_tree().process_frame
	if sprite.texture:
		var visual_height = (sprite.texture.get_height() * sprite.scale.y)
		label.position.y = -(visual_height / 2) - 60
		label.position.x = -label.size.x / 2

func update_ui_elements() -> void:
	if not fighter_data: return
	
	hp_bar.max_value = fighter_data.max_hp
	hp_bar.value = fighter_data.current_hp
	
	if fighter_data.is_player:
		ap_label.show()
		ap_label.text = "AP: " + str(fighter_data.current_ap) + "/" + str(fighter_data.max_ap)
	else:
		ap_label.hide()

func take_damage(amount: int):
	fighter_data.current_hp = max(0, fighter_data.current_hp - amount)
	hp_bar.value = fighter_data.current_hp
	
	spawn_floating_text(amount, Color(1, 0.2, 0.2))
	
	var tween = create_tween()
	tween.tween_property(sprite, "position:x", 10, 0.05)
	tween.tween_property(sprite, "position:x", -10, 0.05)
	tween.tween_property(sprite, "position:x", 0, 0.05)
	sprite.modulate = Color.RED
	tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.2)
	
	if hp_bar.value <= 0:
		die()
		
func heal(amount: int):
	fighter_data.current_hp = min(fighter_data.max_hp, fighter_data.current_hp + amount)
	hp_bar.value = fighter_data.current_hp
	spawn_floating_text(amount, Color(0.2, 1, 0.2))

func spawn_floating_text(value: int, text_color: Color) -> void:
	var f_label = Label.new()
	f_label.text = str(value)
	
	var custom_font = load("res://assets/fonts/PixeloidSans.ttf")
	if custom_font:
		f_label.add_theme_font_override("font", custom_font)
	f_label.add_theme_font_size_override("font_size", 22)
	
	f_label.modulate = text_color
	
	f_label.global_position = global_position + Vector2(-15, -60)
	get_tree().current_scene.add_child(f_label)
	
	var tween = f_label.create_tween()
	tween.tween_property(f_label, "position:y", f_label.position.y - 40, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(f_label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(f_label.queue_free)
	
func die():
	print(label.text, " defeated!")
	defeated.emit(self)
	
	var tween = create_tween()
	
	if fighter_data and fighter_data.is_player:
		tween.tween_property(self, "modulate", Color(0.4, 0.4, 0.4, 0.3), 0.5)
	else:
		tween.tween_property(self, "modulate:a", 0, 0.5)
		tween.tween_callback(queue_free)

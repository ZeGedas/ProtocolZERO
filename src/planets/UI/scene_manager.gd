extends CanvasLayer

@onready var fade_rect = $FadeRect

func _ready() -> void:
	# Žaidimo pradžioje padarome stačiakampį visiškai permatomą
	fade_rect.modulate.a = 0.0
	# Užtikriname, kad jis neblokuotų pelės paspaudimų normalaus žaidimo metu
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func change_scene(target_scene_path: String, fade_duration: float = 0.5) -> void:
	var tween_out = create_tween()
	tween_out.tween_property(fade_rect, "modulate:a", 1.0, fade_duration)
	await tween_out.finished
	
	var error = get_tree().change_scene_to_file(target_scene_path)
	if error != OK:
		push_error("Nepavyko užkrauti scenos: " + target_scene_path)
		
	await get_tree().process_frame
	
	var tween_in = create_tween()
	tween_in.tween_property(fade_rect, "modulate:a", 0.0, fade_duration)
	await tween_in.finished

func fade_to_black(duration: float = 0.3) -> Signal:
	$FadeRect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween()
	tween.tween_property($FadeRect, "modulate:a", 1.0, duration)
	return tween.finished

func fade_from_black(duration: float = 0.3) -> Signal:
	var tween = create_tween()
	tween.tween_property($FadeRect, "modulate:a", 0.0, duration)
	tween.finished.connect(func(): $FadeRect.mouse_filter = Control.MOUSE_FILTER_IGNORE)
	return tween.finished

extends CanvasLayer

@onready var label = $PanelContainer/Label
@onready var timer = $PanelContainer/Timer

var dialog_queue = []
var is_typing = false

func _ready():
	hide()
	timer.timeout.connect(_on_timer_timeout)

func start_dialog(lines: Array):
	dialog_queue = lines
	show()
	next_line()

func close_dialog():
	self.hide()
	DialogManager.on_dialog_fully_closed()

func next_line():
	if dialog_queue.is_empty():
		close_dialog()
		return
		
	var line = dialog_queue.pop_front()
	label.text = line
	label.visible_ratio = 0
	is_typing = true
	timer.start(0.03)

func _on_timer_timeout():
	if label.visible_ratio < 1:
		label.visible_ratio += 0.05
	else:
		is_typing = false
		timer.stop()

func _input(event):
	if not visible:
		return
		
	if event.is_action_pressed("interact"):
		if is_typing:
			label.visible_ratio = 1
			is_typing = false
		else:
			next_line()
		
		get_viewport().set_input_as_handled()

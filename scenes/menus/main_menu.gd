extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = ""

	var solo_button = Button.new()
	solo_button.text = "SOLO"
	solo_button.gui_input.connect(_on_button_gui_input.bind(solo_button))
	buttons.add_child(solo_button)

	var queue_button = Button.new()
	queue_button.text = "QUEUE"
	queue_button.gui_input.connect(_on_button_gui_input.bind(queue_button))
	buttons.add_child(queue_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		action.emit([button.text, event.device])

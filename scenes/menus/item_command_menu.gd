extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	label.text = extra

	var give_button = Button.new()
	give_button.text = "GIVE"
	give_button.gui_input.connect(_on_button_gui_input.bind(give_button))
	buttons.add_child(give_button)

	var drop_button = Button.new()
	drop_button.text = "DROP"
	drop_button.gui_input.connect(_on_button_gui_input.bind(drop_button))
	buttons.add_child(drop_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept") and button.text == "GIVE":
		accept_event()
		print("should give")
		print(label.text)
	if event.is_action_pressed("ui_accept") and button.text == "DROP":
		accept_event()
		print("should drop")
		print(label.text)
		action.emit({"device_id": device_id, "verb": "DROP", "object": label.text})

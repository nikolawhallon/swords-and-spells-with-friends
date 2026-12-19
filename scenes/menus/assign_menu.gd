extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	label.text = "ASSIGN"

	var hotkeys = {}

	var layout = Joypad.get_layout_for_device_id(device_id)

	if layout == "SONY":
		hotkeys["CIRCLE"] = JOY_BUTTON_A
		hotkeys["CROSS"] = JOY_BUTTON_B
		hotkeys["SQUARE"] = JOY_BUTTON_X
		hotkeys["TRIANGLE"] = JOY_BUTTON_Y
	elif layout == "NINTENDO":
		hotkeys["A BUTTON"] = JOY_BUTTON_B
		hotkeys["B BUTTON"] = JOY_BUTTON_A
		hotkeys["X BUTTON"] = JOY_BUTTON_Y
		hotkeys["Y BUTTON"] = JOY_BUTTON_X
	elif layout == "MICROSOFT":
		hotkeys["A BUTTON"] = JOY_BUTTON_A
		hotkeys["B BUTTON"] = JOY_BUTTON_B
		hotkeys["X BUTTON"] = JOY_BUTTON_X
		hotkeys["Y BUTTON"] = JOY_BUTTON_Y
	else:
		hotkeys["1 KEY"] = KEY_1
		hotkeys["2 KEY"] = KEY_2
		hotkeys["3 KEY"] = KEY_3
		hotkeys["4 KEY"] = KEY_4

	for hotkey in hotkeys.keys():
		var button = Button.new()
		button.text = hotkey
		var draft_command_copy = draft_command.duplicate()
		draft_command_copy.assign = hotkeys[hotkey]
		button.set_meta("next_scene", load("res://scenes/menus/command_menu.tscn"))
		button.set_meta("draft_command", draft_command_copy)
		button.gui_input.connect(_on_button_gui_input.bind(button))
		buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(button.get_meta("next_scene"), button.get_meta("draft_command"))

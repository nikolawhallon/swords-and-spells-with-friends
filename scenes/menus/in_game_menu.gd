extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = "MENU"

	# both COMMANDS and ASSIGN take you to the command menu with a draft command that gets filled out
	var draft_command = {"assign": null, "peer_id": peer_id, "device_id": device_id, "verb": null, "object": null, "target": null, "location": null}

	var commands_button = Button.new()
	commands_button.text = "COMMANDS"
	commands_button.set_meta("next_scene", load("res://scenes/menus/command_menu.tscn"))
	var commands_draft = draft_command.duplicate()
	commands_draft.assign = false
	commands_button.set_meta("draft_command", commands_draft)
	commands_button.gui_input.connect(_on_button_gui_input.bind(commands_button))
	buttons.add_child(commands_button)

	var assign_button = Button.new()
	assign_button.text = "ASSIGN"
	assign_button.set_meta("next_scene", load("res://scenes/menus/command_menu.tscn"))
	var assign_draft = draft_command.duplicate()
	assign_draft.assign = true
	assign_button.set_meta("draft_command", assign_draft)
	assign_button.gui_input.connect(_on_button_gui_input.bind(assign_button))
	buttons.add_child(assign_button)


func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(button.get_meta("next_scene"), button.get_meta("draft_command"))

extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = "MENU"

	# both COMMANDS and ASSIGN take you to the command menu with a draft command that gets filled out
	var draft_command = {"assign": null, "peer_id": peer_id, "device_id": device_id, "verb": null, "object": null, "target": null, "location": null}

	var commands_button = Button.new()
	commands_button.text = "COMMANDS"
	commands_button.set_meta("next_scene", load("res://scenes/menus/command_menu.tscn"))
	var commands_draft = draft_command.duplicate()
	commands_draft.assign = null
	commands_button.set_meta("draft_command", commands_draft)
	commands_button.gui_input.connect(_on_button_gui_input.bind(commands_button))
	buttons.add_child(commands_button)

	var assign_button = Button.new()
	assign_button.text = "ASSIGN"
	assign_button.set_meta("next_scene", load("res://scenes/menus/assign_menu.tscn"))
	assign_button.set_meta("draft_command", draft_command.duplicate())
	assign_button.gui_input.connect(_on_button_gui_input.bind(assign_button))
	buttons.add_child(assign_button)

	var leave_button = Button.new()
	leave_button.text = "LEAVE"
	var leave_command = draft_command.duplicate()
	leave_command.verb = "LEAVE"
	leave_button.set_meta("draft_command", leave_command)
	leave_button.gui_input.connect(_on_button_gui_input.bind(leave_button))
	buttons.add_child(leave_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		var draft_command = button.get_meta("draft_command")
		if draft_command.verb == "LEAVE":
			# the command is no longer a draft!
			var command = draft_command
			action.emit(command)
		else:
			next.emit(button.get_meta("next_scene"), draft_command)

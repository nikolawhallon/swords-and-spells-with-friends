extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = "MENU"

	var button = Button.new()
	button.text = "COMMANDS"
	button.gui_input.connect(_on_button_gui_input.bind(button))
	buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept") and button.text == "COMMANDS":
		accept_event()
		next.emit(load("res://scenes/menus/command_menu.tscn"), null)

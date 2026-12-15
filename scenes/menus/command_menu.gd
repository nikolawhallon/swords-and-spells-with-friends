extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = "COMMANDS"

	var items_button = Button.new()
	items_button.text = "ITEMS"
	items_button.gui_input.connect(_on_button_gui_input.bind(items_button))
	buttons.add_child(items_button)

	var spells_button = Button.new()
	spells_button.text = "SPELLS"
	spells_button.gui_input.connect(_on_button_gui_input.bind(spells_button))
	buttons.add_child(spells_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept") and button.text == "ITEMS":
		accept_event()
		next.emit(load("res://scenes/menus/item_menu.tscn"), null)

extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	label.text = extra

	var give_recipient_exists = false
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for knight in NodeUtils.get_nodes_in_group_for_node(arena, "Knight"):
		# TODO: also check if the recipient is in this knight's view
		# and consider who makes that choice? the menu? the arena? or both?
		if knight.device_id != device_id and knight.health > 0:
			give_recipient_exists = true
			break

	var give_button = Button.new()
	give_button.text = "GIVE"
	if not give_recipient_exists:
		give_button.disabled = true
	else:
		give_button.gui_input.connect(_on_button_gui_input.bind(give_button))
	buttons.add_child(give_button)

	var drop_button = Button.new()
	drop_button.text = "DROP"
	drop_button.gui_input.connect(_on_button_gui_input.bind(drop_button))
	buttons.add_child(drop_button)

	# TODO: this makes me think we should pass in actual object references?
	# nah, that doesn't feel right since this is client code, not server code
	if extra == "CORDIAL" or extra == "ELIXIR":
		var drink_button = Button.new()
		drink_button.text = "DRINK"
		drink_button.gui_input.connect(_on_button_gui_input.bind(drink_button))
		buttons.add_child(drink_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept") and button.text == "GIVE":
		accept_event()
		next.emit(load("res://scenes/menus/item_give_menu.tscn"), label.text)
	if event.is_action_pressed("ui_accept") and button.text == "DROP":
		accept_event()
		action.emit({"device_id": device_id, "verb": "DROP", "object": label.text})
	if event.is_action_pressed("ui_accept") and button.text == "DRINK":
		accept_event()
		action.emit({"device_id": device_id, "verb": "DRINK", "object": label.text})

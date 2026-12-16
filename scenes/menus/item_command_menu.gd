extends "res://scenes/menus/inner_ui.gd"

func read_all_spells_in_category(category):
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.peer_id == peer_id and hero.device_id == device_id:
			if hero.spells_not_read_in_category(category).is_empty():
				return true

	return false

func build(extra):
	var item_name = extra
	label.text = item_name

	var give_recipient_exists = false
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		# TODO: also check if the recipient is in this hero's view
		# and consider who makes that choice? the menu? the arena? or both?
		if not (hero.peer_id == peer_id and hero.device_id == device_id) and hero.health > 0:
			give_recipient_exists = true
			break

	var give_button = Button.new()
	give_button.text = "GIVE"
	if not give_recipient_exists:
		give_button.disabled = true
	else:
		give_button.set_meta("item_name", item_name)
		give_button.set_meta("next_scene", load("res://scenes/menus/item_give_menu.tscn"))
		give_button.gui_input.connect(_on_button_gui_input.bind(give_button))
	buttons.add_child(give_button)

	var drop_button = Button.new()
	drop_button.text = "DROP"
	drop_button.set_meta("verb", "DROP")
	drop_button.set_meta("item_name", item_name)
	drop_button.gui_input.connect(_on_button_gui_input.bind(drop_button))
	buttons.add_child(drop_button)

	# TODO: this makes me think we should pass in actual object references?
	# nah, that doesn't feel right since this is client code, not server code
	if extra == "CORDIAL" or extra == "ELIXIR":
		var drink_button = Button.new()
		drink_button.text = "DRINK"
		drink_button.set_meta("verb", "DRINK")
		drink_button.set_meta("item_name", item_name)
		drink_button.gui_input.connect(_on_button_gui_input.bind(drink_button))
		buttons.add_child(drink_button)

	for category in ["POEM", "EPIC", "REQUIEM", "BLUEPRINT"]:
		if extra == category:
			var read_button = Button.new()
			read_button.text = "READ"
			if read_all_spells_in_category(category):
				read_button.disabled = true
			else:
				read_button.set_meta("verb", "READ")
				read_button.set_meta("item_name", item_name)
				read_button.gui_input.connect(_on_button_gui_input.bind(read_button))
			buttons.add_child(read_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		if button.has_meta("next_scene"):
			next.emit(button.get_meta("next_scene"), button.get_meta("item_name"))
			return
		action.emit({"peer_id": peer_id, "device_id": device_id, "verb": button.get_meta("verb"), "object": button.get_meta("item_name")})

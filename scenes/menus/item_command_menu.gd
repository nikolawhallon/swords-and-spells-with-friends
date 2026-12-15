extends "res://scenes/menus/inner_ui.gd"

func read_all_spells_in_category(category):
	var read_all_in_category = false
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.device_id == device_id:
			var all_spells_in_category_for_hero = SpellDefinitions.spells.filter(func(spell): return spell.class == hero.hero_class and spell.category == category)
			var spells_in_category_read = hero.spells_read.filter(func(spell): return spell.category == category)
			if spells_in_category_read.size() == all_spells_in_category_for_hero.size():
				read_all_in_category = true
	return read_all_in_category

func build(extra):
	label.text = extra

	var give_recipient_exists = false
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		# TODO: also check if the recipient is in this hero's view
		# and consider who makes that choice? the menu? the arena? or both?
		if hero.device_id != device_id and hero.health > 0:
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

	for category in ["POEM", "EPIC", "REQUIEM", "BLUEPRINT"]:
		if extra == category:
			var read_button = Button.new()
			read_button.text = "READ"
			if read_all_spells_in_category(category):
				read_button.disabled = true
			else:
				read_button.gui_input.connect(_on_button_gui_input.bind(read_button))
			buttons.add_child(read_button)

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
	if event.is_action_pressed("ui_accept") and button.text == "READ":
		accept_event()
		action.emit({"device_id": device_id, "verb": "READ", "object": label.text})

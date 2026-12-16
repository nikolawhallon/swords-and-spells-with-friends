extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = "COMMANDS"

	var has_items = false
	var read_spells = false
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.device_id == device_id:
			if not hero.names_of_spells_read.is_empty():
				read_spells = true
			for slot in hero.item_slots:
				if is_instance_valid(slot.item):
					has_items = true

	var items_button = Button.new()
	items_button.text = "ITEMS"
	if not has_items:
		items_button.disabled = true
	else:
		items_button.gui_input.connect(_on_button_gui_input.bind(items_button))
	buttons.add_child(items_button)

	var spells_button = Button.new()
	spells_button.text = "SPELLS"
	if not read_spells:
		spells_button.disabled = true
	else:
		spells_button.gui_input.connect(_on_button_gui_input.bind(spells_button))
	buttons.add_child(spells_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept") and button.text == "ITEMS":
		accept_event()
		next.emit(load("res://scenes/menus/item_menu.tscn"), null)
	if event.is_action_pressed("ui_accept") and button.text == "SPELLS":
		accept_event()
		next.emit(load("res://scenes/menus/spell_menu.tscn"), null)

extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	label.text = "COMMANDS"

	var has_items = false
	var read_spells = false
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.peer_id == peer_id and hero.device_id == device_id:
			if not hero.names_of_spells_read.is_empty():
				read_spells = true
			for slot in hero.item_slots:
				if get_node_or_null(slot.item_path) != null:
					has_items = true

	var items_button = Button.new()
	items_button.text = "ITEMS"
	if not has_items:
		items_button.disabled = true
	else:
		items_button.set_meta("next_scene", load("res://scenes/menus/item_menu.tscn"))
		items_button.gui_input.connect(_on_button_gui_input.bind(items_button))
	items_button.set_meta("draft_command", draft_command.duplicate())
	buttons.add_child(items_button)

	var spells_button = Button.new()
	spells_button.text = "SPELLS"
	if not read_spells:
		spells_button.disabled = true
	else:
		spells_button.set_meta("next_scene", load("res://scenes/menus/spell_menu.tscn"))
		spells_button.gui_input.connect(_on_button_gui_input.bind(spells_button))
	var spells_draft = draft_command.duplicate()
	spells_draft.verb = "CAST"
	spells_button.set_meta("draft_command", spells_draft)
	buttons.add_child(spells_button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(button.get_meta("next_scene"), button.get_meta("draft_command"))

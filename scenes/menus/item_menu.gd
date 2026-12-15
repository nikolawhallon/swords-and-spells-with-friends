extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = "ITEMS"

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.device_id == device_id:
			for slot in hero.item_slots:
				if not is_instance_valid(slot.item):
					continue

				var button = Button.new()
				# TODO: see if there is a better way to do this
				if slot.item.is_in_group("Key"):
					button.text = "KEY"
				if slot.item.is_in_group("Cordial"):
					button.text = "CORDIAL"
				if slot.item.is_in_group("Elixir"):
					button.text = "ELIXIR"
				if slot.item.is_in_group("Poem"):
					button.text = "POEM"
				button.gui_input.connect(_on_button_gui_input.bind(button))
				buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/item_command_menu.tscn"), button.text)

extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	
	label.text = "ITEMS"

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.peer_id == peer_id and hero.device_id == device_id:
			for slot in hero.item_slots:
				var item = get_node_or_null(slot.item_path)
				if item == null:
					continue

				var button = Button.new()
				# TODO: see if there is a better way to do this
				var item_name = null
				for candidate_name in ["KEY", "CORDIAL", "ELIXIR", "POEM", "EPIC", "REQUIEM", "BLUEPRINT"]:
					if item.is_in_group(candidate_name.capitalize()):
						item_name = candidate_name
						break
				if item_name != null:
					var icon_and_color = IconsAndColors.icons_and_colors[item_name]
					button.icon = load(icon_and_color.icon_path)
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						button.add_theme_color_override(color, icon_and_color.color)
				button.text = item_name
				button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
				button.alignment = HORIZONTAL_ALIGNMENT_LEFT
				button.add_theme_constant_override("h_separation", 4)
				# NOTE: spells always have verb "CAST" but the verb for item commands
				# isn't known until you pick the object (item), so the verb will be set
				# in a subsequent menu
				var item_draft = draft_command.duplicate()
				item_draft.object = item_name
				button.set_meta("draft_command", item_draft)
				button.gui_input.connect(_on_button_gui_input.bind(button))
				buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/item_command_menu.tscn"), button.get_meta("draft_command"))

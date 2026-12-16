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
					button.icon = load("res://assets/key/key-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if slot.item.is_in_group("Cordial"):
					button.text = "CORDIAL"
					button.icon = load("res://assets/cordial/cordial-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if slot.item.is_in_group("Elixir"):
					button.text = "ELIXIR"
					button.icon = load("res://assets/elixir/elixir-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if slot.item.is_in_group("Poem"):
					button.text = "POEM"
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						button.add_theme_color_override(color, Color("FFF1E8"))
					button.icon = load("res://assets/poem/poem-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if slot.item.is_in_group("Epic"):
					button.text = "EPIC"
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						button.add_theme_color_override(color, Color("FFCCAA"))
					button.icon = load("res://assets/epic/epic-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if slot.item.is_in_group("Requiem"):
					button.text = "REQUIEM"
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						button.add_theme_color_override(color, Color("754665"))
					button.icon = load("res://assets/requiem/requiem-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if slot.item.is_in_group("Blueprint"):
					button.text = "BLUEPRINT"
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						button.add_theme_color_override(color, Color("29ADFF"))
					button.icon = load("res://assets/blueprint/blueprint-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				button.gui_input.connect(_on_button_gui_input.bind(button))
				buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/item_command_menu.tscn"), button.text)

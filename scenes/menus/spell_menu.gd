extends "res://scenes/menus/inner_ui.gd"

func build(_extra):
	label.text = "SPELLS"

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.peer_id == peer_id and hero.device_id == device_id:
			for spell_name in hero.names_of_spells_read:
				var spell = SpellDefinitions.spells.filter(func(s): return s.name == spell_name)[0]

				var target_candidates = arena.get_spell_target_candidates(peer_id, spell)
				var location_candidates = arena.get_spell_location_candidates(peer_id, spell)

				var button = Button.new()
				button.text = spell.name

				if target_candidates != null and target_candidates.is_empty():
					button.disabled = true
				if location_candidates != null and location_candidates.is_empty():
					button.disabled = true

				var candidates = target_candidates

				if spell.category == "POEM":
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						if not button.disabled: button.add_theme_color_override(color, Color("FFF1E8"))
					button.icon = load("res://assets/poem/poem-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if spell.category == "EPIC":
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						if not button.disabled: button.add_theme_color_override(color, Color("FFCCAA"))
					button.icon = load("res://assets/epic/epic-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if spell.category == "REQUIEM":
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						if not button.disabled: button.add_theme_color_override(color, Color("754665"))
					button.icon = load("res://assets/requiem/requiem-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)
				if spell.category == "BLUEPRINT":
					for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
						if not button.disabled: button.add_theme_color_override(color, Color("29ADFF"))
					button.icon = load("res://assets/blueprint/blueprint-1.png")
					button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					button.add_theme_constant_override("h_separation", 4)

				# TODO: instead of setting meta one by one to send, we could start here to build the spell command itself, e.g.:
				# { "peer_id": 1, "device_id": 0, "verb": "CAST", "object": "TREMOR", "target": <null>, "location": <null> }
				# which eventually might get populated to something like:
				# { "peer_id": 1, "device_id": 0, "verb": "CAST", "object": "TREMOR", "target": <null>, "location": "BARBARIAN" }
				button.set_meta("spell_name", spell.name)
				if not button.disabled:
					button.gui_input.connect(_on_button_gui_input.bind(button))
				buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/spell_target_menu.tscn"), button.get_meta("spell_name"))

extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	var spell_name = draft_command.object
	label.text = "TARGET"

	var spell = SpellDefinitions.spells.filter(func(s): return s.name == spell_name)[0]

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")

	var check_conditions = not draft_command.assign
	var candidates = arena.get_spell_target_candidates(peer_id, spell, check_conditions)
	if candidates == null:
		# target is already null in draft_command
		replace.emit(load("res://scenes/menus/spell_location_menu.tscn"), draft_command)
		return
	for candidate in candidates:
		var button = Button.new()
		button.text = candidate

		# TODO: feel free to dedup shared logic whenever I feel like it
		if candidate in ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"]:
			button.icon = load("res://assets/heroes/%s/%s-1.png" % [candidate.to_lower(), candidate.to_lower()])
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)

		if candidate == "HEROES":
			button.icon = load("res://assets/heroes/heroes.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)

		if candidate == "POEM":
			button.icon = load("res://assets/poem/poem-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))
		if candidate == "EPIC":
			button.icon = load("res://assets/epic/epic-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFCCAA"))
		if candidate == "REQUIEM":
			button.icon = load("res://assets/requiem/requiem-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("754665"))
		if candidate == "BLUEPRINT":
			button.icon = load("res://assets/blueprint/blueprint-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("29ADFF"))

		if candidate == "GOSOH":
			button.icon = load("res://assets/gosoh/gosoh-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))
		if candidate == "SKELE":
			button.icon = load("res://assets/skele/skele-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))
		if candidate == "BLOFIRE":
			button.icon = load("res://assets/blofire/blofire-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))
		if candidate == "GLOM":
			button.icon = load("res://assets/glom/glom-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))

		if candidate == "KEY":
			button.icon = load("res://assets/key/key-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("#FFEC27"))
		if candidate == "DOOR":
			button.icon = load("res://assets/door.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("#FFEC27"))

		if candidate == "TORCH":
			button.icon = load("res://assets/torch/torch-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFEC27"))

		if candidate == "CORDIAL":
			button.icon = load("res://assets/cordial/cordial-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("#FF004D"))
		if candidate == "ELIXIR":
			button.icon = load("res://assets/elixir/elixir-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("#29ADFF"))

		if candidate == "HEALTH":
			button.icon = load("res://assets/health.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
		if candidate == "MANA":
			button.icon = load("res://assets/mana.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)

		var target_draft = draft_command.duplicate()
		target_draft.target = candidate
		button.set_meta("draft_command", target_draft)
		button.gui_input.connect(_on_button_gui_input.bind(button))
		buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/spell_location_menu.tscn"), button.get_meta("draft_command"))

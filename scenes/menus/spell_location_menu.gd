extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	label.text = "LOCATION"
	var target = draft_command.target
	var spell_name = draft_command.object

	var spell = SpellDefinitions.spells.filter(func(s): return s.name == spell_name)[0]

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	
	var check_conditions = not draft_command.assign
	var candidates = arena.get_spell_location_candidates(peer_id, spell, check_conditions)
	if candidates == null:
		# location is already null in draft_command, and the command is no longer a draft!
		var command = draft_command
		action.emit(command)
		return
	for candidate in candidates:
		var button = Button.new()
		button.text = candidate

		# TODO: feel free to dedup shared logic whenever I feel like it
		# we also need icons in other places, so we should have some table of
		# icons and colors, it could just be called "icons_and_colors"
		# and be icons_and_colors = [{"name":"POEM","icon":load("res://assets/poem/poem-1.png"),"color":Color("FFF1E8")}]
		# and it can be a singleton called IconsAndColors
		if candidate in ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"]:
			button.icon = load("res://assets/heroes/%s/%s-1.png" % [candidate.to_lower(), candidate.to_lower()])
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

		if candidate == "WEST":
			button.icon = load("res://assets/west.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))
		if candidate == "EAST":
			button.icon = load("res://assets/east.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))
		if candidate == "NORTH":
			button.icon = load("res://assets/north.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))
		if candidate == "SOUTH":
			button.icon = load("res://assets/south.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFF1E8"))

		if candidate == "TORCH":
			button.icon = load("res://assets/torch/torch-1.png")
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("FFEC27"))

		var location_draft = draft_command.duplicate()
		location_draft.location = candidate
		button.set_meta("draft_command", location_draft)
		button.gui_input.connect(_on_button_gui_input.bind(button))
		buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		# the command is no longer a draft!
		var command = button.get_meta("draft_command")
		action.emit(command)

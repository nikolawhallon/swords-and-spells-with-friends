extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	label.text = "LOCATION"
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

		if IconsAndColors.icons_and_colors.has(candidate):
			var icon_and_color = IconsAndColors.icons_and_colors[candidate]
			button.icon = load(icon_and_color.icon_path)
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, icon_and_color.color)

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

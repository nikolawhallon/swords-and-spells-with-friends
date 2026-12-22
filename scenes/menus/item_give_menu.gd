extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	var item_name = draft_command.object
	label.text = "GIVE " + item_name + " TO"

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if not hero.health > 0:
			continue
		# TODO: also check if the recipient is in this hero's view
		# and consider who makes that choice? the menu? the arena? or both?
		# TODO: it needs to be both - we need validation at both the client and server sides
		# that way server errors can inform clients, and clients can display command errors (and/or successes?)
		if not (hero.peer_id == peer_id and hero.device_id == device_id) and hero.health > 0:
			var button = Button.new()
			# TODO: consider fallen Heroes or the White Wizard
			var icon_and_color = IconsAndColors.icons_and_colors[hero.hero_class]
			button.icon = load(icon_and_color.icon_path)
			button.text = hero.hero_class
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			var give_draft = draft_command.duplicate()
			give_draft.location = hero.hero_class.to_upper()
			button.set_meta("draft_command", give_draft)
			button.gui_input.connect(_on_button_gui_input.bind(button))
			buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		# the command is no longer a draft!
		var command = button.get_meta("draft_command")
		action.emit(command)

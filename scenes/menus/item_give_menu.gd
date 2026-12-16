extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var item_name = extra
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
			button.icon = load("res://assets/heroes/%s/%s-1.png" % [hero.hero_class.to_lower(), hero.hero_class.to_lower()])
			button.text = hero.hero_class
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 4)
			button.set_meta("location", {"type": "ALIVE_HERO", "value": [hero.peer_id, hero.device_id]})
			button.set_meta("item_name", item_name)
			button.gui_input.connect(_on_button_gui_input.bind(button))
			buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		action.emit({"peer_id": peer_id, "device_id": device_id, "verb": "GIVE", "object": button.get_meta("item_name"), "location": button.get_meta("location")})

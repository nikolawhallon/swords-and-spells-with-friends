extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var spell_name = extra
	label.text = "TARGET"

	var spell = SpellDefinitions.spells.filter(func(s): return s.name == spell_name)[0]

	if spell.target_types.is_empty():
		replace.emit(load("res://scenes/menus/spell_location_menu.tscn"), [spell.name, null])
		return

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")

	for target_type in spell.target_types:
		if target_type == "HERO":
			for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
				# TODO: for now skip dead Heroes - we will introduce DEAD_HERO
				# as a target type for Revive, and could separately have ALIVE_HERO
				# and HERO (you should be able to Scout dead or alive Heroes,
				# can only Heal alive Heroes, and can only Revive dead Heroes)
				if not hero.health > 0:
					continue

				# TODO: extract - this will be used over and over again
				# Arena could have an "in_view(position, view_type)" function
				# this also means renaming "view" to "view_type" for spells
				var in_view = false
				if spell.view == null:
					in_view = true
				elif spell.view == "SELF":
					for view in NodeUtils.get_nodes_in_group_for_node(arena, "View"):
						if view.peer_id == peer_id:
							if view.get_rect().has_point(hero.global_position):
								in_view = true
								break
				elif spell.view == "ANY":
					for view in NodeUtils.get_nodes_in_group_for_node(arena, "View"):
						if view.get_rect().has_point(hero.global_position):
							in_view = true
							break
				if not in_view:
					continue

				var button = Button.new()
				button.icon = load("res://assets/heroes/%s/%s-1.png" % [hero.hero_class.to_lower(), hero.hero_class.to_lower()])
				button.text = hero.hero_class
				button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
				button.alignment = HORIZONTAL_ALIGNMENT_LEFT
				button.add_theme_constant_override("h_separation", 4)
				button.set_meta("target", {"type": "HERO", "value": [hero.peer_id, hero.device_id]})
				button.set_meta("spell_name", spell.name)
				button.gui_input.connect(_on_button_gui_input.bind(button))
				buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/spell_location_menu.tscn"), [button.get_meta("spell_name"), button.get_meta("target")])

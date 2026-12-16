extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	label.text = "TARGET"

	var spell = SpellDefinitions.spells.filter(func(s): return s.name == extra)[0]

	if spell.targets.is_empty():
		replace.emit(load("res://scenes/menus/spell_location_menu.tscn"), [extra, null])
		return

	for target in spell.targets:
		if target == "HERO":
			var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
			for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
				# TODO: check the view using spell.view
				var button = Button.new()
				button.text = hero.hero_class
				button.set_meta("target", {"type": "HERO", "value": [hero.peer_id, hero.device_id]})
				button.set_meta("spell_name", spell.name)
				button.gui_input.connect(_on_button_gui_input.bind(button))
				buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/spell_location_menu.tscn"), [button.get_meta("spell_name"), button.get_meta("target")])

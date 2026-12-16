extends "res://scenes/menus/inner_ui.gd"

var item

func build(extra):
	item = extra
	label.text = "GIVE " + item + " TO"

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		# TODO: also check if the recipient is in this hero's view
		# and consider who makes that choice? the menu? the arena? or both?
		if not (hero.peer_id == peer_id and hero.device_id == device_id) and hero.health > 0:
			var button = Button.new()
			button.text = str(hero.peer_id) + ":" + str(hero.device_id)
			button.set_meta("target_peer_id", hero.peer_id)
			button.set_meta("target_device_id", hero.device_id)
			button.gui_input.connect(_on_button_gui_input.bind(button))
			buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		action.emit({"peer_id": peer_id, "device_id": device_id, "verb": "GIVE", "object": item, "location": [button.get_meta("target_peer_id"), button.get_meta("target_device_id")]})

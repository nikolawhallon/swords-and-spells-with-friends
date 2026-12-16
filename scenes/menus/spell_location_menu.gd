extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	label.text = "LOCATION"
	var target = extra[1]

	var spell = SpellDefinitions.spells.filter(func(spell): return spell.name == extra[0])[0]

	if spell.locations.is_empty():
		action.emit({"peer_id": peer_id, "device_id": device_id, "verb": "CAST", "object": extra[0], "target": extra[1], "location": null})

func _on_button_gui_input(event, spell_name, target, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		action.emit({"peer_id": peer_id, "device_id": device_id, "verb": "CAST", "object": spell_name, "target": target, "location": button.get_meta("location")})

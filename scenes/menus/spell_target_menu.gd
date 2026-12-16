extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	label.text = "TARGET"

	var spell = SpellDefinitions.spells.filter(func(s): return s.name == extra)[0]

	if spell.targets.is_empty():
		replace.emit(load("res://scenes/menus/spell_location_menu.tscn"), [extra, null])
		return
	
func _on_button_gui_input(event, spell_name, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(load("res://scenes/menus/spell_location_menu.tscn"), [spell_name, button.get_meta("target")])

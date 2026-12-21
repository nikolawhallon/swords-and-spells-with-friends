extends "res://scenes/menus/inner_ui.gd"

func build(extra):
	var draft_command = extra
	label.text = "ASSIGN"

	var hotkeys = {}
	var hotkey_spell_names = {}
	hotkey_spell_names[JOY_BUTTON_A] = ""
	hotkey_spell_names[JOY_BUTTON_B] = ""
	hotkey_spell_names[JOY_BUTTON_X] = ""
	hotkey_spell_names[JOY_BUTTON_Y] = ""

	hotkey_spell_names[KEY_0] = ""
	hotkey_spell_names[KEY_1] = ""
	hotkey_spell_names[KEY_2] = ""
	hotkey_spell_names[KEY_3] = ""
	hotkey_spell_names[KEY_4] = ""
	hotkey_spell_names[KEY_5] = ""
	hotkey_spell_names[KEY_6] = ""
	hotkey_spell_names[KEY_7] = ""
	hotkey_spell_names[KEY_8] = ""
	hotkey_spell_names[KEY_9] = ""

	var layout = Joypad.get_layout_for_device_id(device_id)

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
		if hero.peer_id == peer_id and hero.device_id == device_id:
			for hotkey in hero.hotkeys.keys():
				hotkey_spell_names[hotkey] = hero.hotkeys[hotkey].object

	if layout == "SONY":
		hotkeys[JOY_BUTTON_B] = {"button_text": hotkey_spell_names[JOY_BUTTON_B], "icon_path": "res://assets/glyphs/sony-circle.png"}
		hotkeys[JOY_BUTTON_A] = {"button_text": hotkey_spell_names[JOY_BUTTON_A], "icon_path": "res://assets/glyphs/sony-cross.png"}
		hotkeys[JOY_BUTTON_X] = {"button_text": hotkey_spell_names[JOY_BUTTON_X], "icon_path": "res://assets/glyphs/sony-square.png"}
		hotkeys[JOY_BUTTON_Y] = {"button_text": hotkey_spell_names[JOY_BUTTON_Y], "icon_path": "res://assets/glyphs/sony-triangle.png"}
	elif layout == "NINTENDO":
		hotkeys[JOY_BUTTON_B] = {"button_text": hotkey_spell_names[JOY_BUTTON_B], "icon_path": "res://assets/glyphs/nintendo-a.png"}
		hotkeys[JOY_BUTTON_A] = {"button_text": hotkey_spell_names[JOY_BUTTON_A], "icon_path": "res://assets/glyphs/nintendo-b.png"}
		hotkeys[JOY_BUTTON_Y] = {"button_text": hotkey_spell_names[JOY_BUTTON_Y], "icon_path": "res://assets/glyphs/nintendo-x.png"}
		hotkeys[JOY_BUTTON_X] = {"button_text": hotkey_spell_names[JOY_BUTTON_X], "icon_path": "res://assets/glyphs/nintendo-y.png"}
	elif layout == "MICROSOFT":
		hotkeys[JOY_BUTTON_A] = {"button_text": hotkey_spell_names[JOY_BUTTON_A], "icon_path": "res://assets/glyphs/microsoft-a.png"}
		hotkeys[JOY_BUTTON_B] = {"button_text": hotkey_spell_names[JOY_BUTTON_B], "icon_path": "res://assets/glyphs/microsoft-b.png"}
		hotkeys[JOY_BUTTON_X] = {"button_text": hotkey_spell_names[JOY_BUTTON_X], "icon_path": "res://assets/glyphs/microsoft-x.png"}
		hotkeys[JOY_BUTTON_Y] = {"button_text": hotkey_spell_names[JOY_BUTTON_Y], "icon_path": "res://assets/glyphs/microsoft-y.png"}
	else:
		hotkeys[KEY_0] = {"button_text": hotkey_spell_names[KEY_0], "icon_path": "res://assets/glyphs/keyboard-0.png"}
		hotkeys[KEY_1] = {"button_text": hotkey_spell_names[KEY_1], "icon_path": "res://assets/glyphs/keyboard-1.png"}
		hotkeys[KEY_2] = {"button_text": hotkey_spell_names[KEY_2], "icon_path": "res://assets/glyphs/keyboard-2.png"}
		hotkeys[KEY_3] = {"button_text": hotkey_spell_names[KEY_3], "icon_path": "res://assets/glyphs/keyboard-3.png"}
		hotkeys[KEY_4] = {"button_text": hotkey_spell_names[KEY_4], "icon_path": "res://assets/glyphs/keyboard-4.png"}
		hotkeys[KEY_5] = {"button_text": hotkey_spell_names[KEY_5], "icon_path": "res://assets/glyphs/keyboard-5.png"}
		hotkeys[KEY_6] = {"button_text": hotkey_spell_names[KEY_6], "icon_path": "res://assets/glyphs/keyboard-6.png"}
		hotkeys[KEY_7] = {"button_text": hotkey_spell_names[KEY_7], "icon_path": "res://assets/glyphs/keyboard-7.png"}
		hotkeys[KEY_8] = {"button_text": hotkey_spell_names[KEY_8], "icon_path": "res://assets/glyphs/keyboard-8.png"}
		hotkeys[KEY_9] = {"button_text": hotkey_spell_names[KEY_9], "icon_path": "res://assets/glyphs/keyboard-9.png"}

	for hotkey in hotkeys.keys():
		var button = Button.new()
		if hotkeys[hotkey].button_text == "":
			button.text = "UNASSIGNED"
			for color in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
				button.add_theme_color_override(color, Color("83769C"))
		else:
			button.text = hotkeys[hotkey].button_text
		if hotkeys[hotkey].icon_path != "":
			button.icon = load(hotkeys[hotkey].icon_path)
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var draft_command_copy = draft_command.duplicate()
		draft_command_copy.assign = hotkey
		button.set_meta("next_scene", load("res://scenes/menus/command_menu.tscn"))
		button.set_meta("draft_command", draft_command_copy)
		button.gui_input.connect(_on_button_gui_input.bind(button))
		buttons.add_child(button)

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept"):
		accept_event()
		next.emit(button.get_meta("next_scene"), button.get_meta("draft_command"))

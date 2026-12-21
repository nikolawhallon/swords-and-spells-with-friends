extends Node

const FACE_BUTTONS = [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y]

func get_layout_for_device_id(device_id):
	if not device_id in Input.get_connected_joypads():
		return "KEYBOARD"

	var joy_info = Input.get_joy_info(device_id)

	if joy_info.is_empty():
		return "MICROSOFT"

	if not joy_info.has("vendor_id"):
		return "MICROSOFT"
		
	if joy_info.vendor_id == "1356":
		return "SONY"
	elif joy_info.vendor_id == "1406":
		return "NINTENDO"
	else:
		return "MICROSOFT"

func _clear_face_buttons_for_action_on_device(action, device_id):
	for event in InputMap.action_get_events(action):
		if not event is InputEventJoypadButton:
			continue
		if event.device != device_id:
			continue
		if not event.button_index in FACE_BUTTONS:
			continue
	
		InputMap.action_erase_event(action, event)

func _add_button_for_action_on_device(button, action, device_id):
	var event = InputEventJoypadButton.new()
	event.device = device_id
	event.button_index = button
	InputMap.action_add_event(action, event)

func _ready():
	_clear_face_buttons_for_action_on_device(&"ui_accept", -1)
	_clear_face_buttons_for_action_on_device(&"ui_cancel", -1)
	
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	
	for device_id in Input.get_connected_joypads():
		_register_device(device_id)

func _on_joy_connection_changed(device_id, connected):
	if connected:
		_register_device(device_id)
	else:
		_unregister_device(device_id)

func _register_device(device_id):
	_unregister_device(device_id)

	var layout = get_layout_for_device_id(device_id)

	if layout == "SONY":
		_add_button_for_action_on_device(JOY_BUTTON_A, &"ui_accept", device_id)
		_add_button_for_action_on_device(JOY_BUTTON_B, &"ui_cancel", device_id)
	elif layout == "NINTENDO":
		_add_button_for_action_on_device(JOY_BUTTON_B, &"ui_accept", device_id)
		_add_button_for_action_on_device(JOY_BUTTON_A, &"ui_cancel", device_id)
	elif layout == "MICROSOFT":
		_add_button_for_action_on_device(JOY_BUTTON_A, &"ui_accept", device_id)
		_add_button_for_action_on_device(JOY_BUTTON_B, &"ui_cancel", device_id)

func _unregister_device(device_id):
	_clear_face_buttons_for_action_on_device(&"ui_accept", device_id)
	_clear_face_buttons_for_action_on_device(&"ui_cancel", device_id)

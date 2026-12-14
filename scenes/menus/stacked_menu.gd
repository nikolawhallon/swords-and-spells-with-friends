extends Control

signal ui_cancel_pressed
signal command

var menu_stack: Array[Control] = []

var device_id = -1

func init(initial_device_id):
	device_id = initial_device_id

func push_menu(menu_scene, extra):
	if not menu_stack.is_empty():
		var current = menu_stack.back()
		current.hide()
		current.process_mode = Node.PROCESS_MODE_DISABLED

	var new_menu = menu_scene.instantiate()
	add_child(new_menu)
	new_menu.init(device_id, extra)
	menu_stack.append(new_menu)
	new_menu.next.connect(_on_menu_next)
	new_menu.ui_cancel_pressed.connect(_on_menu_ui_cancel_pressed)
	new_menu.command.connect(_on_menu_command)

func _on_menu_next(menu_scene, extra):
	push_menu(menu_scene, extra)

func _on_menu_ui_cancel_pressed():
	pop_menu()
	if menu_stack.is_empty():
		emit_signal("ui_cancel_pressed")

func _on_menu_command(command):
	emit_signal("command", command)

func pop_menu() -> void:
	if menu_stack.is_empty():
		return

	var top_menu = menu_stack.pop_back()
	remove_child(top_menu)
	top_menu.queue_free()

	if not menu_stack.is_empty():
		var previous = menu_stack.back()
		previous.show()
		previous.process_mode = Node.PROCESS_MODE_INHERIT
		previous.default_focus()

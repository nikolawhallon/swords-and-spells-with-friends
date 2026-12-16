extends Control

signal closed
signal action(payload)

var menu_stack: Array[Control] = []

var peer_id = -1
var device_id = -1

func init(initial_peer_id, initial_device_id):
	peer_id = initial_peer_id
	device_id = initial_device_id

func push_menu(menu_scene, extra):
	if not menu_stack.is_empty():
		var current = menu_stack.back()
		current.hide()
		current.process_mode = Node.PROCESS_MODE_DISABLED

	var new_menu = menu_scene.instantiate()
	new_menu.next.connect(_on_menu_next)
	new_menu.back.connect(_on_menu_back)
	new_menu.action.connect(_on_menu_action)
	# in case a menu needs to swap for another one, without existing on the stack
	new_menu.replace.connect(_on_menu_replace.bind(new_menu), CONNECT_DEFERRED)
	add_child(new_menu)
	new_menu.init(peer_id, device_id, extra)
	menu_stack.append(new_menu)

func _on_menu_next(menu_scene, extra):
	push_menu(menu_scene, extra)

func _on_menu_back():
	pop_menu()
	if menu_stack.is_empty():
		closed.emit()

func _on_menu_action(payload):
	action.emit(payload)

func _on_menu_replace(menu_scene, extra, menu):
	menu_stack.erase(menu)
	remove_child(menu)
	menu.queue_free()
	push_menu(menu_scene, extra)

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

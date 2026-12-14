extends Control

signal next
signal ui_cancel_pressed
signal command

var device_id = -1

# TODO: all my menus need this block - extract or subclass?
func _input(event: InputEvent) -> void:
	if event.device != device_id:
		if (event.is_action("ui_up") or event.is_action("ui_down") or
			event.is_action("ui_left") or event.is_action("ui_right") or
			event.is_action("ui_accept") or event.is_action("ui_cancel")):
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		emit_signal("ui_cancel_pressed")

func default_focus():
	if get_viewport().gui_get_focus_owner() == null and $OuterContainer/InnerContainer/LabelAndButtons/Buttons.get_child_count() > 0:
		$OuterContainer/InnerContainer/LabelAndButtons/Buttons.get_child(0).grab_focus()

func init(initial_device_id, label):
	device_id = initial_device_id
	
	$OuterContainer/InnerContainer/LabelAndButtons/Label.text = label

	var give_button = Button.new()
	give_button.text = "GIVE"
	give_button.gui_input.connect(_on_button_gui_input.bind(give_button))
	$OuterContainer/InnerContainer/LabelAndButtons/Buttons.add_child(give_button)

	var drop_button = Button.new()
	drop_button.text = "DROP"
	drop_button.gui_input.connect(_on_button_gui_input.bind(drop_button))
	$OuterContainer/InnerContainer/LabelAndButtons/Buttons.add_child(drop_button)

	default_focus()

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept") and button.text == "GIVE":
		accept_event()
		print("should give")
		print($OuterContainer/InnerContainer/LabelAndButtons/Label.text)
	if event.is_action_pressed("ui_accept") and button.text == "DROP":
		accept_event()
		print("should drop")
		print($OuterContainer/InnerContainer/LabelAndButtons/Label.text)
		var command = {"device_id" = device_id, "verb" = "DROP", "object" = $OuterContainer/InnerContainer/LabelAndButtons/Label.text}
		emit_signal("command", command)

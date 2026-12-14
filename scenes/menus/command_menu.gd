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

func init(initial_device_id, _extra):
	device_id = initial_device_id
	
	var items_button = Button.new()
	items_button.text = "ITEMS"
	items_button.gui_input.connect(_on_button_gui_input.bind(items_button))
	$OuterContainer/InnerContainer/LabelAndButtons/Buttons.add_child(items_button)

	var spells_button = Button.new()
	spells_button.text = "SPELLS"
	spells_button.gui_input.connect(_on_button_gui_input.bind(spells_button))
	$OuterContainer/InnerContainer/LabelAndButtons/Buttons.add_child(spells_button)

	default_focus()

func _on_button_gui_input(event, button):
	if event.is_action_pressed("ui_accept") and button.text == "ITEMS":
		accept_event()
		emit_signal("next", load("res://scenes/menus/item_menu.tscn"), null)

extends Control

# these signals are only used by scenes that inherit this one
@warning_ignore("unused_signal")
signal next(scene, extra)
signal back
@warning_ignore("unused_signal")
signal action(payload)
@warning_ignore("unused_signal")
signal replace(scene, extra)

const MAX_W = 240
const MAX_H = 114
var peer_id = -1
var device_id = -1

@onready var scroll := $OuterContainer/InnerContainer/LabelAndButtons/ScrollContainer
@onready var buttons := $OuterContainer/InnerContainer/LabelAndButtons/ScrollContainer/ButtonsMargin/Buttons
@onready var label := $OuterContainer/InnerContainer/LabelAndButtons/Label

func _input(event: InputEvent) -> void:
	if device_id != -1 and event.device != device_id:
		if (event.is_action("ui_up") or event.is_action("ui_down") or
			event.is_action("ui_left") or event.is_action("ui_right") or
			event.is_action("ui_accept") or event.is_action("ui_cancel")):
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		emit_signal("back")

func default_focus():
	if get_viewport().gui_get_focus_owner() == null and buttons.get_child_count() > 0:
		buttons.get_child(0).grab_focus()
		scroll.ensure_control_visible(buttons.get_child(0))

func clamp_size():
	scroll.custom_minimum_size.y = min(buttons.get_parent().get_combined_minimum_size().y, MAX_H - $OuterContainer.get_combined_minimum_size().y)
	if $OuterContainer.size.x > MAX_W:
		scroll.custom_minimum_size.x = max(0, scroll.size.x - ($OuterContainer.size.x - MAX_W))

func init(initial_peer_id, initial_device_id, extra):
	peer_id = initial_peer_id
	device_id = initial_device_id
	build(extra)
	label.visible = label.text != ""
	await get_tree().process_frame
	clamp_size()
	await get_tree().process_frame
	default_focus()

func build(_extra):
	pass

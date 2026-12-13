extends Node2D

@export var view_size = Vector2(320, 240)
var peer_id = -1
var camera_edge = 16

func _enter_tree() -> void:
	peer_id = name.trim_prefix("View_").to_int()
	$ClientToServerSynchronizer.set_multiplayer_authority(peer_id)

func _ready():
	if peer_id == multiplayer.get_unique_id():
		get_viewport().size_changed.connect(_on_viewport_size_changed)
		_on_viewport_size_changed()

func _on_viewport_size_changed():
	view_size = get_viewport().get_visible_rect().size

func get_rect():
	return Rect2(position - view_size / 2.0, view_size)

func get_inner_rect():
	return get_rect().grow(-camera_edge)

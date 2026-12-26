extends Area2D

# TODO: add multiplayer spawn and sync

var souls = []

func _ready():
	if not multiplayer.is_server():
		return

	for i in 4:
		#var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
		var soul = load("res://scenes/soul.tscn").instantiate()
		#arena.get_node("World/Replicated").add_child(soul, true)
		add_child(soul, true)
		souls.append(soul)

func _physics_process(_delta):
	if not multiplayer.is_server():
		return

	var angles = [0, 45, 90, 135, 180, 225, 270, 315]
	for soul in souls:
		if soul.angle_degrees != null and soul.transients.is_empty():
			soul.angle_degrees = null
		if soul.angle_degrees != null and not soul.transients.is_empty():
			angles.erase(soul.angle_degrees)
	for soul in souls:
		if soul.transients.is_empty():
			var angle_degrees = angles.pick_random()
			angles.erase(angle_degrees)
			soul.angle_degrees = angle_degrees
			soul.distance = 16.0
			soul.start_transient("SOUL_APPEARING", soul.SOUL_APPEARING_TIME)

extends AnimatedSprite2D

@export var type = "blofire"

# TODO: note that if a dweller spawner spawned a dweller that is afraid
# of torch light, it could still target Knights in torch light, which is
# normally illegal
func _on_dweller_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	var living_knights = arena.get_living_knights()
	if living_knights.is_empty():
		return

	for knight in living_knights:
		if self.global_position.distance_to(knight.global_position) < 64:
			var dweller = load("res://scenes/%s.tscn" % type).instantiate()
			dweller.init(global_position)
			dweller.killed.connect(arena._on_dweller_killed)
			dweller.target = knight
			arena.get_node("World/Replicated").add_child(dweller, true)

			return

extends AnimatedSprite2D

@export var type = "blofire"

# TODO: note that if a dweller spawner spawned a dweller that is afraid
# of torch light, it could still target Heroes in torch light, which is
# normally illegal
func _on_dweller_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	var living_heroes = arena.get_living_heroes()
	if living_heroes.is_empty():
		return

	for hero in living_heroes:
		if self.global_position.distance_to(hero.global_position) < 64:
			var dweller = load("res://scenes/%s.tscn" % type).instantiate()
			dweller.init(global_position)
			dweller.killed.connect(arena._on_dweller_killed)
			dweller.target = hero
			arena.get_node("World/Replicated").add_child(dweller, true)

			return

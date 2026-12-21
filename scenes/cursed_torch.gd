extends AnimatedSprite2D

func _on_blofire_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	var living_heroes = arena.get_living_heroes()
	if living_heroes.is_empty():
		return

	for hero in living_heroes:
		if hero.transients.has("VANISH"):
			continue

		if self.global_position.distance_to(hero.global_position) < 64:
			var dweller = load("res://scenes/blofire.tscn").instantiate()
			dweller.init(global_position)
			dweller.killed.connect(arena._on_dweller_killed)
			dweller.target = hero
			arena.get_node("World/Replicated").add_child(dweller, true)

			return

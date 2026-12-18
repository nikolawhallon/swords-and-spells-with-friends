extends Node2D

func _on_area_2d_area_entered(area: Area2D) -> void:
	if not multiplayer.is_server():
		return

	if area.get_parent().is_in_group("Dweller"):
		var dweller = area.get_parent()
		var collision_direction = (dweller.global_position - global_position).normalized()
		dweller.move_and_collide(4.0 * collision_direction)
		dweller.target = null
		dweller.start_transient("FLEE", dweller.FLEE_TIME)
		dweller.flee_from = global_position

	if area.get_parent().is_in_group("Hero"):
		var hero = area.get_parent()

		var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
		for dweller in NodeUtils.get_nodes_in_group_for_node(arena, "Dweller"):
			if dweller.target == hero:
				dweller.target = null

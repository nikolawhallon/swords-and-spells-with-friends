extends AnimatedSprite2D


func _on_area_2d_area_entered(area: Area2D) -> void:
	var is_area_dweller = area.is_in_group("Dweller")
	var is_body_dweller = area.get_parent().is_in_group("Dweller")
	if (is_area_dweller or is_body_dweller):
		var dweller = area if area.is_in_group("Dweller") else area.get_parent()
		if dweller.is_in_group("ScaredOfTorchLight"):
			var collision_direction = (dweller.global_position - global_position).normalized()
			if is_area_dweller:
				dweller.global_position += 4.0 * collision_direction
			if is_body_dweller:
				dweller.move_and_collide(4.0 * collision_direction)
			dweller.target = null

	if area.get_parent().is_in_group("Knight"):
		var knight = area.get_parent()
		knight.in_torch_light = true

		var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
		for other_dweller in NodeUtils.get_nodes_in_group_for_node(arena, "Dweller"):
			if other_dweller.target == knight:
				other_dweller.target = null

func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.get_parent().is_in_group("Knight"):
		var knight = area.get_parent()
		knight.in_torch_light = false

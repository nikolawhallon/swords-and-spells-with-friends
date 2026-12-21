extends Area2D

func get_carrier():
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for carrier in NodeUtils.get_nodes_in_group_for_node(arena, "Carrier"):
		for slot in carrier.item_slots:
			if slot.item_path == get_path():
				return carrier
	return null

func remove_carrier():
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for carrier in NodeUtils.get_nodes_in_group_for_node(arena, "Carrier"):
		for slot in carrier.item_slots:
			if slot.item_path == get_path():
				slot.item_path = NodePath()
	return null

# TODO: add a check where if the item is in a wall
# it blinks and respawns at a random ground tile

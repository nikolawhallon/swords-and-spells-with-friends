extends Area2D

func get_carrier():
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for carrier in NodeUtils.get_nodes_in_group_for_node(arena, "Carrier"):
		for slot in carrier.item_slots:
			if slot.item == self:
				return carrier
	return null

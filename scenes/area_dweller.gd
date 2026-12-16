extends Area2D

signal killed

var speed = 50.0
var velocity = Vector2.ZERO
var target = null

var item_slots = [
	{"offset" = Vector2(0, -8), "item_path" = NodePath()}
]

func init(initial_global_position):
	global_position = initial_global_position

func _process(delta):
	if not multiplayer.is_server():
		return

	if not is_instance_valid(target):
		target = null
		return

	velocity = speed * (target.global_position - global_position).normalized()
	position += velocity * delta

	for slot in item_slots:
		var item = get_node_or_null(slot.item_path)
		if item != null:
			item.position = position + slot.offset

func _on_area_entered(area: Area2D) -> void:
	if not multiplayer.is_server():
		return

	if area.is_in_group("Sword"):
		emit_signal("killed")
		queue_free()

func _on_target_timer_timeout():
	if not multiplayer.is_server():
		return

	if not is_instance_valid(target):
		var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
		var heroes = arena.get_living_heroes()

		# TODO: consider, does Taunt work if you are in torch light?
		for hero in heroes:
			if not hero.get_node("TauntTimer").is_stopped():
				target = hero
				return

		if is_in_group("ScaredOfTorchLight"):
			heroes = heroes.filter(func(hero): return hero.num_torches_in == 0)
		if heroes.is_empty():
			return
		target = heroes.pick_random()

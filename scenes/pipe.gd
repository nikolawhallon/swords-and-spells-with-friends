extends Node2D

var orientation = null
var offset = null

func init(initial_global_position, initial_orientation):
	global_position = initial_global_position
	orientation = initial_orientation

	if orientation == "LEFT":
		offset = Vector2(-8, 0)
	if orientation == "RIGHT":
		offset = Vector2(8, 0)
	if orientation == "UP":
		offset = Vector2(0, -8)
	if orientation == "DOWN":
		offset = Vector2(0, 8)

func _on_glom_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	if offset == null:
		return

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	var living_heroes = arena.get_living_heroes()
	if living_heroes.is_empty():
		return

	for hero in living_heroes:
		if hero.transients.has("VANISH"):
			continue

		if self.global_position.distance_to(hero.global_position) < 64:
			var glom = load("res://scenes/glom.tscn").instantiate()
			glom.init(global_position + offset)
			glom.killed.connect(arena._on_dweller_killed)
			glom.target = hero
			arena.get_node("World/Replicated").add_child(glom, true)

			return

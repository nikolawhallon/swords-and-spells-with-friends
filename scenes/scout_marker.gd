extends Node2D

var texture = null
var target = null

func init(initial_target):
	target = initial_target

	if target == "CORDIAL":
		texture = load("res://assets/cordial/cordial-1.png")
	if target == "ELIXIR":
		texture = load("res://assets/elixir/elixir-1.png")
	if target == "POEM":
		texture = load("res://assets/poem/poem-1.png")
	if target == "EPIC":
		texture = load("res://assets/epic/epic-1.png")
	if target == "REQUIEM":
		texture = load("res://assets/requiem/requiem-1.png")
	if target == "BLUEPRINT":
		texture = load("res://assets/blueprint/blueprint-1.png")
	if target == "KEY":
		texture = load("res://assets/key/key-1.png")
	if target == "DOOR":
		texture = load("res://assets/door.png")
	if target == "TORCH":
		texture = load("res://assets/torch/torch-1.png")

	if ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"].has(target):
		var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
		for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
			if hero.hero_class == target:
				var animated_sprite = hero.get_node("AnimatedSprite2D")
				texture = animated_sprite.sprite_frames.get_frame_texture(animated_sprite.animation, animated_sprite.frame)

func _process(_delta):
	queue_redraw()

func _draw():
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for view in NodeUtils.get_nodes_in_group_for_node(arena, "View"):
		if ["CORDIAL", "ELIXIR", "POEM", "EPIC", "REQUIEM", "BLUEPRINT", "KEY", "DOOR", "TORCH"].has(target):
			for node in NodeUtils.get_nodes_in_group_for_node(arena, target.to_pascal_case()):
				var marker_position = node.global_position
				if marker_position.x < view.get_inner_rect().position.x:
					marker_position.x = view.get_inner_rect().position.x
				if marker_position.y < view.get_inner_rect().position.y:
					marker_position.y = view.get_inner_rect().position.y
				if marker_position.x > view.get_inner_rect().position.x + view.get_inner_rect().size.x:
					marker_position.x = view.get_inner_rect().position.x + view.get_inner_rect().size.x
				if marker_position.y > view.get_inner_rect().position.y + view.get_inner_rect().size.y:
					marker_position.y = view.get_inner_rect().position.y + view.get_inner_rect().size.y

				var diff = (view.get_rect().get_center() - marker_position).normalized()
				var ortho = diff.orthogonal()
				var p1 = marker_position + 12.0 * diff
				var p2 = marker_position + 12.0 * (2.0 * diff + 0.5 * ortho)
				var p3 = marker_position + 12.0 * (2.0 * diff - 0.5 * ortho)
				var tri = PackedVector2Array([p1, p2, p3])
				# TODO: get the proper color after making IconsAndColors
				draw_colored_polygon(tri, Color("29ADFF"))

				if not view.get_rect().has_point(node.global_position):
					draw_texture(texture, marker_position + 32.0 * diff - Vector2(4, 4))
		if ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"].has(target):
			for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
				if hero.hero_class == target:
					# TODO: dedup
					var marker_position = hero.global_position
					if marker_position.x < view.get_inner_rect().position.x:
						marker_position.x = view.get_inner_rect().position.x
					if marker_position.y < view.get_inner_rect().position.y:
						marker_position.y = view.get_inner_rect().position.y
					if marker_position.x > view.get_inner_rect().position.x + view.get_inner_rect().size.x:
						marker_position.x = view.get_inner_rect().position.x + view.get_inner_rect().size.x
					if marker_position.y > view.get_inner_rect().position.y + view.get_inner_rect().size.y:
						marker_position.y = view.get_inner_rect().position.y + view.get_inner_rect().size.y

					var diff = (view.get_rect().get_center() - marker_position).normalized()
					var ortho = diff.orthogonal()
					var p1 = marker_position + 12.0 * diff
					var p2 = marker_position + 12.0 * (2.0 * diff + 0.5 * ortho)
					var p3 = marker_position + 12.0 * (2.0 * diff - 0.5 * ortho)
					var tri = PackedVector2Array([p1, p2, p3])
					draw_colored_polygon(tri, Color("29ADFF"))

					if not view.get_rect().has_point(hero.global_position):
						draw_texture(texture, marker_position + 32.0 * diff - Vector2(4, 4))

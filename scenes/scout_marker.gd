extends Node2D

var texture = null
@export var target = ""

func init(initial_target):
	target = initial_target

func _process(_delta):
	queue_redraw()

func _draw():
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")

	if texture == null:
		if ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"].has(target):
			for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
				if hero.hero_class == target:
					var animated_sprite = hero.get_node("AnimatedSprite2D")
					texture = animated_sprite.sprite_frames.get_frame_texture(animated_sprite.animation, animated_sprite.frame)
		elif IconsAndColors.icons_and_colors.has(target):
			texture = load(IconsAndColors.icons_and_colors[target].icon_path)

	var marker_color = Color("FFF1E8")
	if IconsAndColors.icons_and_colors.has(target):
		marker_color = IconsAndColors.icons_and_colors[target].color

	for view in NodeUtils.get_nodes_in_group_for_node(arena, "View"):
		if ["CORDIAL", "ELIXIR", "POEM", "EPIC", "REQUIEM", "BLUEPRINT", "KEY", "DOOR", "TORCH"].has(target):
			for node in NodeUtils.get_nodes_in_group_for_node(arena, target.to_pascal_case()):
				_draw_marker(view, node.global_position, marker_color)
		if ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"].has(target):
			for hero in NodeUtils.get_nodes_in_group_for_node(arena, "Hero"):
				if hero.hero_class == target:
					_draw_marker(view, hero.global_position, marker_color)

func _draw_marker(view, target_position, marker_color):
	var marker_position = target_position
	if marker_position.x < view.get_inner_rect().position.x:
		marker_position.x = view.get_inner_rect().position.x
	if marker_position.y < view.get_inner_rect().position.y:
		marker_position.y = view.get_inner_rect().position.y
	if marker_position.x > view.get_inner_rect().position.x + view.get_inner_rect().size.x:
		marker_position.x = view.get_inner_rect().position.x + view.get_inner_rect().size.x
	if marker_position.y > view.get_inner_rect().position.y + view.get_inner_rect().size.y:
		marker_position.y = view.get_inner_rect().position.y + view.get_inner_rect().size.y

	var inward = (view.get_rect().get_center() - marker_position).normalized()
	var ortho = inward.orthogonal()
	var bob = 2.0 * sin(Time.get_ticks_msec() / 1000.0 * TAU * 2.0)
	var p1 = marker_position + (12.0 + bob) * inward
	var p2 = marker_position + (18.0 + bob) * inward + 4.0 * ortho
	var p3 = marker_position + (18.0 + bob) * inward - 4.0 * ortho
	var tri = PackedVector2Array([p1, p2, p3])
	draw_colored_polygon(tri, marker_color)

	if not view.get_rect().has_point(target_position):
		draw_texture(texture, marker_position + 26.0 * inward - Vector2(4, 4))

func _on_timer_timeout():
	if not multiplayer.is_server():
		return
	queue_free()

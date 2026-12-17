extends Area2D

func draw_arrow(head: Vector2i, target: Vector2i, length: int) -> void:
	# TODO: what if head and target are too close?
	
	var offset := Vector2(target - head).normalized() * length
	var tail := head + Vector2i(offset.round())

	var points = Geometry2D.bresenham_line(head, tail)

	draw_rect(Rect2(points[0].x, points[0].y, 1, 1), Color("#C2C3C7"))
	for point in points.slice(1, -1):
		draw_rect(Rect2(point.x, point.y, 1, 1), Color("#AB5236"))
	draw_rect(Rect2(points[-1].x, points[-1].y, 1, 1), Color("#FF004D"))

func _draw():
	draw_arrow(Vector2i(0, 0), Vector2i(3, 4), 6)

extends Area2D

var speed = 200.0
var target = null
@export var angle = 0.0

func init(initial_global_position, initial_target):
	global_position = initial_global_position
	target = initial_target

func _physics_process(delta):
	queue_redraw()

	if not multiplayer.is_server():
		return

	if is_instance_valid(target):
		global_position += delta * speed * (target.global_position - global_position).normalized()
		angle = (global_position - target.global_position).angle()
	else:
		queue_free()

func draw_arrow(angle, length):
	var offset = length * Vector2(cos(angle), sin(angle))

	var head = Vector2i.ZERO
	var tail = head + Vector2i(offset.round())

	var points = Geometry2D.bresenham_line(head, tail)

	draw_rect(Rect2(points[0].x, points[0].y, 1, 1), Color("#C2C3C7"))
	for point in points.slice(1, -1):
		draw_rect(Rect2(point.x, point.y, 1, 1), Color("#AB5236"))
	draw_rect(Rect2(points[-1].x, points[-1].y, 1, 1), Color("#FF004D"))

func _draw():
	draw_arrow(angle, 6)

func _on_area_entered(area):
	if not multiplayer.is_server():
		return

	if area.get_parent().is_in_group("Dweller"):
		var dweller = area.get_parent()
		dweller.die((dweller.global_position - global_position).normalized())
		queue_free()

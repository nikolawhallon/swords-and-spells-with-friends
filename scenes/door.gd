extends Area2D

var center = Vector2.ZERO
var velocity = Vector2.ZERO
var angle = 0.0
var angular_speed = 3.0
var radius = 20.0

func init(initial_global_position):
	global_position = initial_global_position
	center = initial_global_position
	# add a tiny drift
	velocity = Vector2.from_angle(randf() * TAU) * 6.0

func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return

	center += delta * velocity
	angle += delta * angular_speed

	position = center + radius * Vector2(cos(angle), sin(angle))

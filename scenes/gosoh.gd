extends Area2D

signal killed

var speed = 50.0
var velocity = Vector2.ZERO
var target = null

func init(initial_global_position, initial_velocity):
	global_position = initial_global_position

func _ready():
	$AnimatedSprite2D.play("default")

func _process(delta):
	if not multiplayer.is_server():
		return

	if not is_instance_valid(target):
		target = null
		return

	velocity = speed * (target.global_position - global_position).normalized()
	position += velocity * delta

func _on_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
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
		var living_knights = arena.get_living_knights()
		if living_knights.is_empty():
			return
		target = living_knights.pick_random()

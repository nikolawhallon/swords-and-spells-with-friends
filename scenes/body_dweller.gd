extends CharacterBody2D

signal killed

@export var speed = 50.0
var target = null

func init(initial_global_position):
	global_position = initial_global_position

func _physics_process(delta):
	if not multiplayer.is_server():
		return

	if not is_instance_valid(target):
		target = null
		return

	velocity = speed * (target.global_position - global_position).normalized()
	move_and_slide()

	if velocity.x < 0.0:
		$AnimatedSprite2D.flip_h = true
	elif velocity.x > 0.0:
		$AnimatedSprite2D.flip_h = false

func _on_hitbox_area_entered(area: Area2D) -> void:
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
		var knights = arena.get_living_knights()
		if is_in_group("ScaredOfTorchLight"):
			knights = knights.filter(func(knight): return not knight.in_torch_light)
		if knights.is_empty():
			return
		target = knights.pick_random()

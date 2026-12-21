extends CharacterBody2D

signal killed

@export var speed = 50.0
var drag = 5.0

var target = null

var item_slots = [
	{"offset" = Vector2(0, -8), "item_path" = NodePath()}
]

@export var transients = {}
const DIE_TIME = 1.0
# TODO: implement/use
const FLEE_TIME = 3.0 # torch, lantern, tremor
const TREMOR_TIME = 1.0 # shakes, like thaw
const FROZEN_TIME = 3.0 # can't move, apply freeze shader
const THAW_TIME = 1.0 # shakes, like tremor
const DELIRIUM_TIME = 5.0 # wanders in circles or figure eights, friendly fire on, confusion animation

var tremor_epicenter = null
var delirium_radius = 16.0
var delirium_angle = 0.0
var delirium_clockwise = true
var delirium_center = Vector2(0, 0)
var flee_from = null

func start_transient(transient_name, seconds):
	if not multiplayer.is_server():
		return
	transients[transient_name] = seconds

	if transient_name == "TREMOR" and transients.has("FROZEN"):
		die(Vector2.ZERO)

	if transient_name == "DELIRIUM":
		delirium_center = global_position + delirium_radius * Vector2(randf(), randf())
		delirium_angle = 2 * PI * randf()
		if randf() > 0.5:
			delirium_clockwise = true
		else:
			delirium_clockwise = false

func _on_transient_ended(transient_name):
	if not multiplayer.is_server():
		return

	if transient_name == "DIE":
		emit_signal("killed")
		queue_free()

	if transient_name == "TREMOR":
		start_transient("FLEE", FLEE_TIME)
		flee_from = tremor_epicenter

	if transient_name == "FROZEN":
		start_transient("THAW", THAW_TIME)
		$AnimatedSprite2D.play()

func init(initial_global_position):
	global_position = initial_global_position

func _ready():
	if is_in_group("Flyer"):
		collision_layer = 0
		collision_mask = 0

	if not multiplayer.is_server():
		return

func _physics_process(delta):
	$AnimatedSprite2D.global_position = global_position
	if transients.has("DIE"):
		$AnimatedSprite2D.material = load("res://resources/white_black_flash_material.tres")
		$AnimatedSprite2D.scale = (transients["DIE"] / DIE_TIME) * Vector2.ONE
	elif transients.has("FROZEN"):
		$AnimatedSprite2D.material = load("res://resources/freeze_material.tres")
		$AnimatedSprite2D.stop()
	elif transients.has("THAW"):
		$AnimatedSprite2D.material = load("res://resources/freeze_material.tres")
		$AnimatedSprite2D.global_position = global_position + Vector2(randf_range(-2, 2), randf_range(-2, 2))
	elif transients.has("TREMOR"):
		$AnimatedSprite2D.global_position = global_position + Vector2(randf_range(-2, 2), randf_range(-2, 2))
	else:
		$AnimatedSprite2D.material = null

	# TODO: consider
	# the way transients can stack, a dying Dweller can still be dizzy
	# this is actually pretty cool, so I don't mind right now, but noting
	# it in case I do later
	if transients.has("DELIRIUM"):
		$DizzyAnimation.visible = true
	else:
		$DizzyAnimation.visible = false

	if not multiplayer.is_server():
		return

	for transient_name in transients.keys():
		transients[transient_name] -= delta
		if not transients[transient_name] > 0.0:
			transients.erase(transient_name)
			_on_transient_ended(transient_name)

	if transients.has("DIE"):
		velocity = velocity * (1.0 - drag * delta)
		move_and_slide()
		return

	if transients.has("FROZEN") or transients.has("THAW") or transients.has("TREMOR"):
		return

	if transients.has("FLEE") and flee_from != null:
		target = null
		velocity = speed * (global_position - flee_from).normalized()
		move_and_slide()
	elif transients.has("DELIRIUM"):
		var angular_speed = speed / delirium_radius
		if not delirium_clockwise:
			angular_speed *= -1
		delirium_angle += angular_speed * delta
		var delirium_position = delirium_center + delirium_radius * Vector2(cos(delirium_angle), sin(delirium_angle))
		velocity = speed * (delirium_position - global_position).normalized()
		move_and_slide()
	elif is_instance_valid(target):
		velocity = speed * (target.global_position - global_position).normalized()
		move_and_slide()
	else:
		target = null
		return

	for slot in item_slots:
		var item = get_node_or_null(slot.item_path)
		if item != null:
			item.position = position + slot.offset

	if velocity.x < 0.0:
		$AnimatedSprite2D.flip_h = true
	elif velocity.x > 0.0:
		$AnimatedSprite2D.flip_h = false

func die(slide):
	if not multiplayer.is_server():
		return

	if transients.has("DIE"):
		return

	for slot in item_slots:
		slot.item_path = NodePath()

	$Hitbox.collision_layer = 0
	$Hitbox.collision_mask = 0
	start_transient("DIE", DIE_TIME)
	velocity = 2.0 * speed * slide

func _on_hitbox_area_entered(area: Area2D) -> void:
	if not multiplayer.is_server():
		return

	if area.is_in_group("Sword"):
		var slide = (global_position - area.global_position).normalized()
		die(slide)

	if transients.has("DELIRIUM"):
		if area.get_parent().is_in_group("Dweller"):
			var other = area.get_parent()
			var slide = (global_position - other.global_position).normalized()
			die(slide)
			other.die(-slide)

func _on_target_timer_timeout():
	if not multiplayer.is_server():
		return

	if transients.has("FLEE"):
		return

	if not is_instance_valid(target):
		var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
		var heroes = arena.get_living_heroes()

		for hero in heroes:
			if hero.transients.has("TAUNT"):
				target = hero
				return

		var candidates = heroes.filter(func(hero): return (not hero.in_lantern_light() and not hero.transients.has("VANISH")))
		if is_in_group("ScaredOfTorchLight"):
			candidates = candidates.filter(func(hero): return (hero.num_torches_in == 0))
		if not candidates.is_empty():
			target = candidates.pick_random()

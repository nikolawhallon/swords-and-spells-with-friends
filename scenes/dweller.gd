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

func start_transient(transient_name, seconds):
	if not multiplayer.is_server():
		return
	transients[transient_name] = seconds

func _on_transient_ended(transient_name):
	if not multiplayer.is_server():
		return

	if transient_name == "DIE":
		emit_signal("killed")
		queue_free()

func init(initial_global_position):
	global_position = initial_global_position

func _ready():
	if is_in_group("Glom"):
		set_collision_mask_value(4, false)
	if is_in_group("Flyer"):
		collision_layer = 0
		collision_mask = 0

func _physics_process(delta):
	if transients.has("DIE"):
		$AnimatedSprite2D.material = load("res://resources/white_black_flash_material.tres")
		$AnimatedSprite2D.scale = (transients["DIE"] / DIE_TIME) * Vector2.ONE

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

	if not is_instance_valid(target):
		target = null
		return

	velocity = speed * (target.global_position - global_position).normalized()
	move_and_slide()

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

func _on_target_timer_timeout():
	if not multiplayer.is_server():
		return

	if not is_instance_valid(target):
		var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
		var heroes = arena.get_living_heroes()

		for hero in heroes:
			if hero.transients.has("TAUNT"):
				target = hero
				return
		
		if is_in_group("ScaredOfTorchLight"):
			heroes = heroes.filter(func(hero): return hero.num_torches_in == 0)
		if heroes.is_empty():
			return
		target = heroes.pick_random()

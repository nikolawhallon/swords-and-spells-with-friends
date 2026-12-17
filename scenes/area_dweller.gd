extends Area2D

signal killed

# TODO: these could be consts, and actually they could
# be put in some global "Tunables"
var speed = 50.0
var drag = 5.0

var velocity = Vector2.ZERO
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

func _physics_process(delta):
	if transients.has("DIE"):
		$AnimatedSprite2D.material = load("res://resources/white_black_flash_material.tres")
		scale = (transients["DIE"] / DIE_TIME) * Vector2.ONE

	if not multiplayer.is_server():
		return

	for transient_name in transients.keys():
		transients[transient_name] -= delta
		if not transients[transient_name] > 0.0:
			transients.erase(transient_name)
			_on_transient_ended(transient_name)

	if transients.has("DIE"):
		velocity = velocity * (1.0 - drag * delta)
		position += velocity * delta
		return

	if not is_instance_valid(target):
		target = null
		return

	velocity = speed * (target.global_position - global_position).normalized()
	position += velocity * delta

	for slot in item_slots:
		var item = get_node_or_null(slot.item_path)
		if item != null:
			item.position = position + slot.offset

func die(slide):
	if not multiplayer.is_server():
		return

	collision_layer = 0
	collision_mask = 0
	start_transient("DIE", DIE_TIME)
	velocity = 2.0 * speed * slide

func _on_area_entered(area: Area2D) -> void:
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

		# TODO: consider, does Taunt work if you are in torch light?
		for hero in heroes:
			if hero.transients.has("TAUNT"):
				target = hero
				return

		if is_in_group("ScaredOfTorchLight"):
			heroes = heroes.filter(func(hero): return hero.num_torches_in == 0)
		if heroes.is_empty():
			return
		target = heroes.pick_random()

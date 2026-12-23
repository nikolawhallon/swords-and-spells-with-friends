extends CharacterBody2D

signal entered_door
signal killed
signal berserk_hit_tile

const SPEED = 50.0

@export var peer_id = -1
@export var device_id = -1
@export var hero_class = "BARBARIAN"
@export var names_of_spells_read = []
@export var direction = Vector2.ZERO
var rolling_angular_speed = 20
# we are using NodePaths here - the same trick we did in Data Wars
# in order to have the server and client agree about the object
# (usually this isn't needed, but here we are)
@export var item_slots = [
	{"offset" = Vector2(8, -8), "item_path" = NodePath()},
]
var camera_vote = Vector2.ZERO

@export var max_health = 3
@export var health = 3:
	set(value):
		health = value
		if is_node_ready():
			queue_redraw()
@export var health_doubled = false
@export var health_regen = false

@export var max_mana = 3
@export var mana = 3:
	set(value):
		mana = value
		if is_node_ready():
			queue_redraw()
@export var mana_doubled = false
@export var mana_regen = true

var num_torches_in = 0

@export var transients = {}

const ROLLING_TIME = 0.35
const TAUNT_TIME = 10
const SHIELD_TIME = 10
const POISE_TIME = 10
const LANTERN_TIME = 10
const LANTERN_SHRINK_TIME = 2
const EXHAUSTION_TIME = 5
const KNOCKED_TIME = 0.5
const BERSERK_TIME = 10
const VANISH_TIME = 300
const INSUFFICIENT_MANA_TIME = 0.5
const MANA_REGEN_TIME = 10
const HEALTH_REGEN_TIME = 10

var lantern = null
var will_rebirth = false
@export var reborn = false

var hotkeys = {}

func _input(event):
	if multiplayer.get_unique_id() != peer_id:
		return

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	if arena == null or arena.stacked_menu != null:
		return

	if event.device == device_id:
		if event is InputEventJoypadButton and event.pressed:
			if hotkeys.has(event.button_index):
				arena.request_process_command.rpc_id(1, hotkeys[event.button_index])

		if event is InputEventKey and event.is_pressed() and not event.is_echo():
			if hotkeys.has(event.keycode):
				arena.request_process_command.rpc_id(1, hotkeys[event.keycode])

# this is not as nice as counting on area entered/exited, but with so few Lanterns
# this is cheap, and with them popping in and out of existance, unlike torches
# (until Tubelubes/Fourways at least), necessary - that said, an audit of area
# entered/exited throughout the game would be worthwhile
func in_lantern_light():
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for l in NodeUtils.get_nodes_in_group_for_node(arena, "Lantern"):
		if global_position.distance_to(l.global_position) < l.get_node("Light/CollisionShape2D").shape.radius:
			return true
	return false

func start_transient(transient_name, seconds):
	if not multiplayer.is_server():
		return
	transients[transient_name] = seconds

	if transient_name == "LANTERN":
		if not is_instance_valid(lantern):
			lantern = load("res://scenes/lantern.tscn").instantiate()
			lantern.global_position = global_position
			var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
			arena.get_node("World/Replicated").add_child(lantern, true)

	if transient_name == "BERSERK":
		collision_layer = 0
		collision_mask = 0

	if transient_name == "VANISH":
		for slot in item_slots:
			var item = get_node_or_null(slot.item_path)
			if item != null:
				var recoil_direction = (global_position - item.global_position).normalized()
				item.global_position -= 8.0 * recoil_direction
				slot.item_path = NodePath()

func _on_transient_ended(transient_name):
	if not multiplayer.is_server():
		return
	if transient_name == "ROLLING":
		$RollCooldownTimer.start()
	if transient_name == "LANTERN":
		start_transient("LANTERN_SHRINK", LANTERN_SHRINK_TIME)
	if transient_name == "LANTERN_SHRINK":
		if is_instance_valid(lantern):
			lantern.queue_free()
			lantern = null
	if transient_name == "BERSERK":
		set_collision_layer_value(2, true)
		set_collision_mask_value(1, true)
		start_transient("EXHAUSTION", EXHAUSTION_TIME)

	if transient_name == "MANA_REGEN" and mana < max_mana and mana != 0:
		mana += 1
	if transient_name == "HEALTH_REGEN" and health < max_health and health != 0:
		health += 1

func init(initial_peer_id, initial_device_id, initial_class, initial_global_position):
	peer_id = initial_peer_id
	device_id = initial_device_id
	hero_class = initial_class
	global_position = initial_global_position

func spells_not_read_in_category(category):
	return SpellDefinitions.spells.filter(func(spell): return spell.class == hero_class and spell.category == category and not names_of_spells_read.has(spell.name))

func _ready():
	$AnimatedSprite2D.play(hero_class.to_lower())
	if hero_class == "BARBARIAN":
		max_health = 4
		health = max_health
		item_slots = [
			{"offset" = Vector2(8, 8), "item_path" = NodePath()}
		]
	elif hero_class == "RANGER":
		item_slots = [
			{"offset" = Vector2(8, -8), "item_path" = NodePath()},
			{"offset" = Vector2(-8, -8), "item_path" = NodePath()}
		]
	elif hero_class == "ROGUE":
		item_slots = [
			{"offset" = Vector2(8, -8), "item_path" = NodePath()},
			{"offset" = Vector2(-8, -8), "item_path" = NodePath()},
			{"offset" = Vector2(-8, 8), "item_path" = NodePath()},
			{"offset" = Vector2(8, 8), "item_path" = NodePath()}
		]
	elif hero_class == "WIZARD":
		max_mana = 4
		mana = max_mana
	elif hero_class == "DANCER":
		max_mana = 4
		mana = max_mana

	var spells = SpellDefinitions.spells.filter(func(spell): return spell.class == hero_class)

	for spell in spells:
		names_of_spells_read.push_back(spell.name)

	queue_redraw()

	if not multiplayer.is_server():
		return

	sheath()

func _physics_process(delta: float) -> void:
	if health == 0:
		camera_vote = Vector2.ZERO
		$AnimatedSprite2D.rotation = PI / 2
		$AnimatedSprite2D.stop()
		return

	if reborn and hero_class == "WIZARD":
		$AnimatedSprite2D.play("white_wizard")
	else:
		$AnimatedSprite2D.play(hero_class.to_lower())

	if transients.has("TAUNT"):
		queue_redraw()
	if transients.has("SHIELD"):
		queue_redraw()
	if transients.has("POISE"):
		queue_redraw()
	if transients.has("INSUFFICIENT_MANA"):
		queue_redraw()

	if transients.has("MANA_REGEN"):
		queue_redraw()
	elif mana < max_mana and mana_regen:
		start_transient("MANA_REGEN", MANA_REGEN_TIME)

	if transients.has("HEALTH_REGEN"):
		queue_redraw()
	elif health < max_health and health_regen:
		start_transient("HEALTH_REGEN", HEALTH_REGEN_TIME)

	if direction.x < 0.0:
		$AnimatedSprite2D.flip_h = true
	elif direction.x > 0.0:
		$AnimatedSprite2D.flip_h = false

	if transients.has("ROLLING"):
		if $AnimatedSprite2D.flip_h:
			$AnimatedSprite2D.rotation -= delta * rolling_angular_speed
		else:
			$AnimatedSprite2D.rotation += delta * rolling_angular_speed
	else:
		$AnimatedSprite2D.rotation = 0

	if transients.has("BERSERK"):
		scale = 2.0 * Vector2.ONE
	else:
		scale = Vector2.ONE

	# apply material according to transients
	if transients.has("VANISH"):
		$AnimatedSprite2D.material = load("res://resources/vanish_material.tres")
	elif transients.has("KNOCKED"):
		$AnimatedSprite2D.material = load("res://resources/white_flash_material.tres")
	elif transients.has("EXHAUSTION"):
		$AnimatedSprite2D.material = load("res://resources/fade_flash_material.tres")
	elif transients.has("BERSERK"):
		$AnimatedSprite2D.material = load("res://resources/berserk_material.tres")
	elif transients.has("ROLLING"):
		$AnimatedSprite2D.material = load("res://resources/white_flash_material.tres")
	else:
		if $AnimatedSprite2D.material != null:
			$AnimatedSprite2D.material = null

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")

	# handle input as long as there is no menu open in this client's arena
	if multiplayer.get_unique_id() == peer_id and arena.stacked_menu == null:
		# TODO: I don't think I need this check here, since it already
		# happens in request_start_roll anyways
		if not transients.has("ROLLING"):
			if device_id == 0:
				if Input.is_key_pressed(KEY_SHIFT):
					request_start_roll.rpc_id(1)
			if (Input.get_joy_axis(device_id, JOY_AXIS_TRIGGER_RIGHT) > 0.5 or
				Input.get_joy_axis(device_id, JOY_AXIS_TRIGGER_LEFT) > 0.5):
					request_start_roll.rpc_id(1)

		var new_direction = calculate_new_direction()

		if new_direction != direction:
			request_update_direction.rpc_id(1, new_direction)

		var should_unsheath = false
		var unsheath_angle = 0.0
		if device_id == 0:
			var keyboard_input = Vector2(
				int(Input.is_key_pressed(KEY_L)) - int(Input.is_key_pressed(KEY_J)),
				int(Input.is_key_pressed(KEY_K)) - int(Input.is_key_pressed(KEY_I))
			)
			if keyboard_input != Vector2.ZERO:
				unsheath_angle = keyboard_input.angle()
				should_unsheath = true

		var stick = Vector2(
			Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X),
			Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
		)

		var deadzone = 0.2

		if stick.length() >= deadzone:
			unsheath_angle = stick.angle()
			should_unsheath = true

		if should_unsheath:
			request_unsheath.rpc_id(1, unsheath_angle)
		else:
			request_sheath.rpc_id(1)

	if not multiplayer.is_server():
		return

	if mana == 0:
		mana_regen = false
	else:
		mana_regen = true

	if transients.has("LANTERN_SHRINK"):
		if is_instance_valid(lantern):
			lantern.scale = Vector2.ONE * transients["LANTERN_SHRINK"] / LANTERN_SHRINK_TIME

	for transient_name in transients.keys():
		transients[transient_name] -= delta
		if not transients[transient_name] > 0.0:
			transients.erase(transient_name)
			_on_transient_ended(transient_name)

	if transients.has("ROLLING"):
		sheath()
		var roll_direction = direction
		if roll_direction == Vector2.ZERO:
			if $AnimatedSprite2D.flip_h == true:
				roll_direction = Vector2.LEFT
			else:
				roll_direction = Vector2.RIGHT
		velocity = roll_direction * SPEED * 2.2
	elif transients.has("EXHAUSTION"):
		sheath()
		velocity = direction * SPEED / 2.0
	else:
		velocity = direction * SPEED

	if transients.has("BERSERK"):
		velocity *= 1.5

	var was = position
	move_and_slide()

	if is_instance_valid(lantern):
		lantern.global_position = global_position

	# the camera vote: where the Hero is trying to go, minus whatever walls stopped
	var moved = get_real_velocity()
	camera_vote = Vector2(
		0.0 if abs(moved.x) < 0.1 else moved.x,
		0.0 if abs(moved.y) < 0.1 else moved.y
	)

	# the following block is analogous to "screen_ok" in Swords With Friends
	var view = arena.get_view_for_peer(peer_id)
	if view != null:
		var inner = view.get_inner_rect()
		if (position.x < was.x and position.x < inner.position.x) or (position.x > was.x and position.x > inner.end.x):
			position.x = was.x
		if (position.y < was.y and position.y < inner.position.y) or (position.y > was.y and position.y > inner.end.y):
			position.y = was.y

	for slot in item_slots:
		var item = get_node_or_null(slot.item_path)
		if item != null:
			item.position = position + scale * slot.offset
			# Heroes can get Items a few different ways, so let's just
			# do this check here
			if transients.has("VANISH"):
				_on_transient_ended("VANISH")
				transients.erase("VANISH")

func get_points_for_polygon(vertices):
	var points = []
	for v in vertices.size():
		var segment = Geometry2D.bresenham_line(vertices[v], vertices[(v + 1) % vertices.size()])
		# pop the last point as it will be the first point of the next segment
		segment.pop_back()
		points.append_array(segment)
	return points

func get_points_for_square_around_hero_closer():
	return get_points_for_polygon([Vector2i(-5, -5), Vector2i(4, -5), Vector2i(4, 4), Vector2i(-5, 4)])

func get_points_for_square_around_hero_further():
	return get_points_for_polygon([Vector2i(-6, -6), Vector2i(5, -6), Vector2i(5, 5), Vector2i(-6, 5)])

func draw_marching_dashes_along_points(points, dash_length, gap_length, phase, color):
	for i in points.size():
		# an increase phase marches clockwise, a decreasing phase marches counter-clockwise
		if posmod(i + phase, dash_length + gap_length) < dash_length:
			draw_rect(Rect2(points[i].x, points[i].y, 1, 1), color)

func _draw():
	if health == 0:
		return

	if transients.has("TAUNT"):
		var taunt_radius = 12.0 + 4.0 * sin(10.0 * PI * transients["TAUNT"] / TAUNT_TIME)
		draw_circle(Vector2.ZERO, taunt_radius, Color("#FF004D"), false, 1.0)
	if transients.has("SHIELD"):
		var steps_per_second = 10
		var phase = int(transients["SHIELD"] * steps_per_second)
		draw_marching_dashes_along_points(get_points_for_square_around_hero_closer(), 2, 2, phase, Color("#29ADFF"))
	if transients.has("POISE"):
		var steps_per_second = 10
		var phase = -int(transients["POISE"] * steps_per_second)
		draw_marching_dashes_along_points(get_points_for_square_around_hero_further(), 2, 2, phase, Color("#FF77A8"))

	# TODO: health and mana are implemented identically, so this could be deduped
	var health_pips = max_health
	if health_doubled:
		health_pips = health_pips / 2
		
	var mana_pips = max_mana
	if mana_doubled:
		mana_pips = max_mana / 2

	var health_offset = int((health_pips * 2.0 + health_pips - 1.0) / 2.0)

	for i in health_pips:
		var color = Color("#5F574F")
		var display_health = health
		if transients.has("HEALTH_REGEN") and sin(1.0 * PI * transients["HEALTH_REGEN"]) > 0.0:
			display_health = health + 1
		if health_doubled:
			if i + 1 == (display_health + 1) / 2:
				color = Color("#008751")
			if i < display_health / 2:
				color = Color("#00E436")
		else:
			if i < display_health:
				color = Color("#00E436")

		# this technically does nothing, but I like the concept of health and mana being implemented equivalently
		if health == 0:
			color = Color("#83769C")

		draw_rect(Rect2(-health_offset + i * 3, -8, 2, 2), color)

	var mana_offset = int((mana_pips * 2.0 + mana_pips - 1.0) / 2.0)
	for i in mana_pips:
		var color = Color("#5F574F")
		var display_mana = mana
		if transients.has("MANA_REGEN") and sin(1.0 * PI * transients["MANA_REGEN"]) > 0.0:
			display_mana = mana + 1
		if mana_doubled:
			if i + 1 == (display_mana + 1) / 2:
				color = Color("#065ab5")
			if i < display_mana / 2:
				color = Color("#29ADFF")
		else:
			if i < display_mana:
				color = Color("#29ADFF")
		
		if mana == 0:
			color = Color("#83769C")

		if transients.has("INSUFFICIENT_MANA") and sin(30.0 * PI * transients["INSUFFICIENT_MANA"]) > 0.0:
			color = Color("#FFF1E8")

		draw_rect(Rect2(-mana_offset + i * 3, 6, 2, 2), color)

func calculate_new_direction():
	var keyboard_input = Vector2.ZERO

	if device_id == 0:
		keyboard_input = Vector2(
			int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
		)

	var stick = Vector2(
		Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
	)

	var dpad = Vector2(
		int(Input.is_joy_button_pressed(device_id, JOY_BUTTON_DPAD_RIGHT)) - int(Input.is_joy_button_pressed(device_id, JOY_BUTTON_DPAD_LEFT)),
		int(Input.is_joy_button_pressed(device_id, JOY_BUTTON_DPAD_DOWN)) - int(Input.is_joy_button_pressed(device_id, JOY_BUTTON_DPAD_UP))
	)

	var deadzone = 0.2

	if stick.length() >= deadzone:
		return stick.normalized()

	if dpad != Vector2.ZERO:
		return dpad.normalized()

	if keyboard_input != Vector2.ZERO:
		return keyboard_input.normalized()

	return Vector2.ZERO

@rpc("any_peer", "call_local", "unreliable")
func request_update_direction(new_direction):
	if not multiplayer.is_server():
		return

	if peer_id != multiplayer.get_remote_sender_id():
		return

	direction = new_direction

@rpc("any_peer", "call_local", "unreliable")
func request_start_roll():
	if not multiplayer.is_server():
		return

	if peer_id != multiplayer.get_remote_sender_id():
		return

	if not $RollCooldownTimer.is_stopped():
		return

	if transients.has("EXHAUSTION"):
		return

	if not transients.has("ROLLING"):
		start_transient("ROLLING", ROLLING_TIME)

@rpc("any_peer", "call_local", "unreliable")
func request_sheath():
	if not multiplayer.is_server():
		return

	if peer_id != multiplayer.get_remote_sender_id():
		return

	sheath()

@rpc("any_peer", "call_local", "unreliable")
func request_unsheath(angle):
	if not multiplayer.is_server():
		return

	if peer_id != multiplayer.get_remote_sender_id():
		return

	if transients.has("ROLLING"):
		return

	if transients.has("EXHAUSTION"):
		return

	unsheath(angle)

	if transients.has("VANISH"):
		_on_transient_ended("VANISH")
		transients.erase("VANISH")

func sheath():
	assert(multiplayer.is_server())
	$Sword.global_position = Vector2(-1024.0, -1024.0)
	$WindCut.global_position = Vector2(-1024.0, -1024.0)
	$WindCut.sheath()

func unsheath(angle):
	assert(multiplayer.is_server())
	$Sword.rotation = angle
	$Sword.global_position = global_position + 8 * Vector2(cos(angle), sin(angle)) * scale
	$WindCut.rotation = angle
	$WindCut.global_position = global_position + 12 * Vector2(cos(angle), sin(angle)) * scale
	$WindCut.unsheath()

func double_health():
	if health_doubled:
		return
	max_health *= 2
	health *= 2
	health_doubled = true

func double_mana():
	if mana_doubled:
		return
	max_mana *= 2
	mana *= 2
	mana_doubled = true

func halve_health():
	if not health_doubled:
		return
	max_health /= 2
	health /= 2
	health_doubled = false

func halve_mana():
	if not mana_doubled:
		return
	max_mana /= 2
	mana /= 2
	mana_doubled = false

func _on_hitbox_area_entered(area: Area2D) -> void:
	if not multiplayer.is_server():
		return

	if area.is_in_group("Item"):
		if area.get_carrier() == null:
			for slot in item_slots:
				if slot.item_path.is_empty():
					slot.item_path = area.get_path()
					break

	if area.is_in_group("Door"):
		for slot in item_slots:
			var item = get_node_or_null(slot.item_path)
			if item != null:
				if item.is_in_group("Key"):
					slot.item_path = NodePath()
					emit_signal("entered_door")

	var is_dweller = area.get_parent().is_in_group("Dweller")
	if is_dweller and health > 0:
		var dweller = area.get_parent()
		var collision_direction = (dweller.global_position - global_position).normalized()

		if transients.has("BERSERK"):
			dweller.die(collision_direction)
			return

		if transients.has("KNOCKED"):
			return
		if transients.has("ROLLING"):
			return
		if transients.has("SHIELD"):
			return
		if transients.has("VANISH"):
			return

		health -= 1
		start_transient("KNOCKED", KNOCKED_TIME)
		
		move_and_collide(-4.0 * collision_direction)
		dweller.move_and_collide(4.0 * collision_direction)
		dweller.target = null

		if health == 0:
			die()

func die():
	if not multiplayer.is_server():
		return

	health = 0
	for transient_name in transients.keys():
		_on_transient_ended(transient_name)
	transients = {}
	if is_instance_valid(lantern):
		lantern.queue_free()
		lantern = null

	for slot in item_slots:
		slot.item_path = NodePath()
	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
	for other_dweller in NodeUtils.get_nodes_in_group_for_node(arena, "Dweller"):
		if other_dweller.target == self:
			other_dweller.target = null

	emit_signal("killed")

func revive():
	if not multiplayer.is_server():
		return

	health = max_health

	if will_rebirth:
		will_rebirth = false
		reborn = true

func _on_hitbox_body_shape_entered(body_rid: RID, body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	if not multiplayer.is_server():
		return

	if not transients.has("BERSERK"):
		return

	if not body is TileMapLayer:
		return

	var coords = body.get_coords_for_body_rid(body_rid)
	
	emit_signal("berserk_hit_tile", coords)

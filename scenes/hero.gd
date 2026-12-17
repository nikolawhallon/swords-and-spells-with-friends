extends CharacterBody2D

signal entered_door
signal killed

const SPEED = 50.0

@export var peer_id = -1
@export var device_id = -1
@export var hero_class = "BARBARIAN"
@export var names_of_spells_read = []
@export var direction = Vector2.ZERO
@export var rolling = false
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
			update_health_visuals()

@export var max_mana = 3
@export var mana = 3:
	set(value):
		mana = value
		if is_node_ready():
			queue_redraw()

# I am using this in order to have clients start
# timers when the server starts timers - servers
# use the timers for game logic, while the client
# might rely on the timer for visuals, for example
@export var taunt_timer_active := false:
	set(value):
		if taunt_timer_active != value:
			taunt_timer_active = value
			if value == true:
				$TauntTimer.start()
			else:
				$TauntTimer.stop()
			queue_redraw()
var taunt_radius = 12.0

var num_torches_in = 0

func init(initial_peer_id, initial_device_id, initial_class, initial_global_position):
	peer_id = initial_peer_id
	device_id = initial_device_id
	hero_class = initial_class
	global_position = initial_global_position

func spells_not_read_in_category(category):
	return SpellDefinitions.spells.filter(func(spell): return spell.class == hero_class and spell.category == category and not names_of_spells_read.has(spell.name))

func update_health_visuals():
	queue_redraw()
	if health == 0:
		$AnimatedSprite2D.rotation = PI / 2
		$AnimatedSprite2D.stop()
	else:
		$AnimatedSprite2D.rotation = 0.0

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
	print(spells)
	for spell in spells:
		names_of_spells_read.push_back(spell.name)

	update_health_visuals()

	if not multiplayer.is_server():
		return

	sheath()

func _physics_process(delta: float) -> void:
	if health == 0:
		camera_vote = Vector2.ZERO
		return

	if not $TauntTimer.is_stopped():
		taunt_radius = 12.0 + 4.0 * sin(10.0 * PI * $TauntTimer.time_left / $TauntTimer.wait_time)
		queue_redraw()

	if direction.x < 0.0:
		$AnimatedSprite2D.flip_h = true
	elif direction.x > 0.0:
		$AnimatedSprite2D.flip_h = false

	if rolling:
		if $AnimatedSprite2D.material == null:
			$AnimatedSprite2D.material = load("res://resources/white_flash_material.tres")
		if $AnimatedSprite2D.flip_h:
			$AnimatedSprite2D.rotation -= delta * rolling_angular_speed
		else:
			$AnimatedSprite2D.rotation += delta * rolling_angular_speed
	else:
		if $AnimatedSprite2D.material != null:
			$AnimatedSprite2D.material = null
		$AnimatedSprite2D.rotation = 0

	var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")

	# handle input as long as there is no menu open in this client's arena
	if multiplayer.get_unique_id() == peer_id and arena.stacked_menu == null:
		if not rolling:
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

	if rolling:
		var roll_direction = direction
		
		if roll_direction == Vector2.ZERO:
			if $AnimatedSprite2D.flip_h == true:
				roll_direction = Vector2.LEFT
			else:
				roll_direction = Vector2.RIGHT

		velocity = roll_direction * SPEED * 2.2
	else:
		velocity = direction * SPEED

	var was = position
	move_and_slide()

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
			item.position = position + slot.offset

func _draw():
	if health == 0:
		return

	if not $TauntTimer.is_stopped():
		draw_circle(Vector2.ZERO, taunt_radius, Color("#FF004D"), false, 1.0)

	var health_offset = int((max_health * 2.0 + max_health - 1.0) / 2.0)
	for i in max_health:
		var color = Color("#00E436") if i < health else Color("#5F574F")
		draw_rect(Rect2(-health_offset + i * 3, -8, 2, 2), color)

	var mana_offset = int((max_mana * 2.0 + max_mana - 1.0) / 2.0)
	for i in max_mana:
		var color = Color("#29ADFF")
		if mana == 0:
			color = Color("#83769C")
		elif i > mana:
			color = Color("#5F574F")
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

	if $RollDurationTimer.is_stopped():
		$RollDurationTimer.start()
		rolling = true
		sheath()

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

	if rolling:
		return

	unsheath(angle)

func sheath():
	assert(multiplayer.is_server())
	$Sword.global_position = Vector2(-1024.0, -1024.0)
	$WindCut.global_position = Vector2(-1024.0, -1024.0)
	$WindCut.sheath()

func unsheath(angle):
	assert(multiplayer.is_server())
	$Sword.rotation = angle
	$Sword.global_position = global_position + 8 * Vector2(cos(angle), sin(angle))
	$WindCut.rotation = angle
	$WindCut.global_position = global_position + 12 * Vector2(cos(angle), sin(angle))
	$WindCut.unsheath()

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

	# there are two types of Dwellers - area (don't need move_and_slide) and body (do need move_and_slide)
	var is_area_dweller = area.is_in_group("Dweller")
	var is_body_dweller = area.get_parent().is_in_group("Dweller")
	if (is_area_dweller or is_body_dweller) and health > 0 and not rolling:
		var dweller = area if area.is_in_group("Dweller") else area.get_parent()
		health -= 1
		# TODO: make some iframes!!!
		var collision_direction = (dweller.global_position - global_position).normalized()
		move_and_collide(-4.0 * collision_direction)
		if is_area_dweller:
			dweller.global_position += 4.0 * collision_direction
		if is_body_dweller:
			dweller.move_and_collide(4.0 * collision_direction)
		dweller.target = null

		if health == 0:
			# TODO: extract this into a "die" function
			for slot in item_slots:
				slot.item_path = NodePath()
			var arena = NodeUtils.get_first_ancestor_in_group_for_node(self, "Arena")
			for other_dweller in NodeUtils.get_nodes_in_group_for_node(arena, "Dweller"):
				if other_dweller.target == self:
					other_dweller.target = null
			emit_signal("killed")

func _on_roll_duration_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	$RollCooldownTimer.start()
	rolling = false

# TODO: this feels like it will become generic
# but let's wait until we have a few timers before
# deciding on how to do that
func start_taunt_timer():
	if not multiplayer.is_server():
		return

	$TauntTimer.start()

	taunt_timer_active = true

func _on_taunt_timer_timeout():
	if not multiplayer.is_server():
		return

	taunt_timer_active = false

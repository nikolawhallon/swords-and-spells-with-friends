# the arena is a SubViewportContainer whose World SubViewport holds the whole match - every
# viewport has its own World2D, so each match gets its own physics space and matches on the same
# server never collide with each other (tiles, bodies and areas included, even ones added later)
extends SubViewportContainer

signal exit_requested
signal door_entered
signal all_knights_killed

var match_id = null

enum State {
	VOID,
	STARTING,
	PLAYING,
	GAME_OVER
}

const SPAWN_RADIUS = 64.0
const SPAWN_ATTEMPTS = 100

var state = State.VOID
var campaign_level_number = 1:
	set(value):
		campaign_level_number = value
		if is_node_ready():
			$World/CanvasLayer/MarginContainer/VBoxContainer/LevelLabel.text = "LEVEL: %d" % campaign_level_number

var score = 0:
	set(value):
		score = value
		if is_node_ready():
			$World/CanvasLayer/MarginContainer/VBoxContainer/ScoreLabel.text = "SCORE: %d" % score

var stacked_menu = null

func get_view_for_peer(peer_id):
	return $World/Replicated.get_node_or_null("View_%d" % peer_id)

func get_living_knights():
	return NodeUtils.get_nodes_in_group_for_node(self, "Knight").filter(func(knight): return knight.health > 0)

func get_knights_for_peer(peer_id):
	return NodeUtils.get_nodes_in_group_for_node(self, "Knight").filter(func(knight): return knight.peer_id == peer_id)

func get_knights_to_center_on(peer_id):
	if peer_id != null:
		var knights_for_peer = get_knights_for_peer(peer_id).filter(func(knight): return knight.health > 0)
		if not knights_for_peer.is_empty():
			return knights_for_peer

	return get_living_knights()

func get_knight_center_for_peer(peer_id):
	var knights = get_knights_to_center_on(peer_id)
	if knights.is_empty():
		return null

	var knight_center = Vector2.ZERO
	for knight in knights:
		knight_center += knight.global_position

	return knight_center / knights.size()

# near the peer's Knights (or everyone's, if the peer doesn't have any yet), anywhere if the arena is empty
func get_spawn_position_for_peer(peer_id):
	var view = get_view_for_peer(peer_id)
	if view != null:
		var inner = view.get_inner_rect()
		for i in SPAWN_ATTEMPTS:
			var pos = $World/Map.get_random_ground_position()
			if inner.has_point(pos):
				return pos

	var knights = get_knights_to_center_on(peer_id)
	if knights.is_empty():
		return $World/Map.get_random_ground_position()

	if view == null:
		var center = get_knight_center_for_peer(peer_id)
		for i in SPAWN_ATTEMPTS:
			var pos = $World/Map.get_random_ground_position()
			if pos.distance_to(center) <= SPAWN_RADIUS:
				return pos

	# the area around the center is all walls - a knight is always standing on ground,
	# so spawn on top of one of the knights the center was based on
	return knights.pick_random().global_position

func _process(_delta: float) -> void:
	if state == State.STARTING:
		state = State.PLAYING

	if Input.is_action_just_pressed("exit"):
		emit_signal("exit_requested")

	# nobody looks through a headless server's camera
	if DisplayServer.get_name() != "headless":
		var view = get_view_for_peer(multiplayer.get_unique_id())
		if view != null:
			$World/Camera2D.global_position = view.position

	$World/Camera2D.limit_left   = int($World/Map.get_map_origin().x)
	$World/Camera2D.limit_top    = int($World/Map.get_map_origin().y)
	$World/Camera2D.limit_right  = int($World/Map.get_map_origin().x + $World/Map.get_map_size().x)
	$World/Camera2D.limit_bottom = int($World/Map.get_map_origin().y + $World/Map.get_map_size().y)

	if not multiplayer.is_server():
		return

	# bounce a wandering door
	var map_start = $World/Map.get_map_origin()
	var map_end = map_start + $World/Map.get_map_size()
	for door in NodeUtils.get_nodes_in_group_for_node(self, "Door"):
		if door.center.x <= map_start.x:
			door.velocity.x = abs(door.velocity.x)
		elif door.center.x >= map_end.x:
			door.velocity.x = -abs(door.velocity.x)
		if door.center.y <= map_start.y:
			door.velocity.y = abs(door.velocity.y)
		elif door.center.y >= map_end.y:
			door.velocity.y = -abs(door.velocity.y)

func _ready():
	# run after the Knights' _physics_process, so the camera votes counted are this frame's
	process_physics_priority = 1

func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return

	for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
		var knights = get_knights_for_peer(view.peer_id).filter(func(knight): return knight.health > 0)
		move_view_by_vote(view, knights, delta)
		clamp_view_to_map(view)

# per axis, a Knight's vote only counts if it's pushing toward the half of the screen it's already in
# the majority picks the direction, and the fastest Knight voting that way sets the speed
func move_view_by_vote(view, knights, delta):
	var inner = view.get_inner_rect()
	var new_position = view.position

	for axis in 2:
		var counted = []
		var votes = 0
		for knight in knights:
			var vote = knight.camera_vote[axis]
			if (vote > 0.0 and knight.position[axis] > view.position[axis]) or (vote < 0.0 and knight.position[axis] < view.position[axis]):
				counted.append(vote)
				votes += int(sign(vote))

		var direction = sign(votes)
		var speed = 0.0
		for vote in counted:
			if sign(vote) == direction:
				speed = max(speed, abs(vote))

		var step = direction * speed * delta

		# the following block is analogous to "cam_ok" in Swords With Friends - the camera
		# doesn't move if that would push any Knight past the edge it's moving away from
		if step > 0.0 and knights.all(func(knight): return knight.position[axis] >= inner.position[axis] + step):
			new_position[axis] += step
		elif step < 0.0 and knights.all(func(knight): return knight.position[axis] <= inner.end[axis] + step):
			new_position[axis] += step

	view.position = new_position

func clamp_view_to_map(view):
	var half = view.view_size / 2.0
	var map_start = $World/Map.get_map_origin()
	var map_end = map_start + $World/Map.get_map_size()
	view.position = view.position.clamp(map_start + half, map_end - half)

func _input(event):
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_START:
			for knight in NodeUtils.get_nodes_in_group_for_node(self, "Knight"):
				if knight.device_id == event.device and knight.peer_id == multiplayer.get_unique_id():
					if is_instance_valid(stacked_menu) and stacked_menu.device_id == knight.device_id:
						remove_stacked_menu()
					else:
						add_stacked_menu(knight.device_id)

					return

			request_spawn_knight.rpc_id(1, event.device)

	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_ENTER:
			for knight in NodeUtils.get_nodes_in_group_for_node(self, "Knight"):
				if knight.device_id == event.device and knight.peer_id == multiplayer.get_unique_id():
					if not is_instance_valid(stacked_menu):
						add_stacked_menu(knight.device_id)
						# don't propagate this event to the menu
						get_viewport().set_input_as_handled()

					return

			request_spawn_knight.rpc_id(1, event.device)

func add_stacked_menu(device_id):
	stacked_menu = load("res://scenes/menus/stacked_menu.tscn").instantiate()
	stacked_menu.closed.connect(_on_stacked_menu_closed)
	stacked_menu.action.connect(_on_stacked_menu_action)
	add_child(stacked_menu, true)
	stacked_menu.init(device_id)
	stacked_menu.push_menu(load("res://scenes/menus/in_game_menu.tscn"), null)

func remove_stacked_menu():
	stacked_menu.queue_free()
	stacked_menu = null

func _on_stacked_menu_closed():
	if is_instance_valid(stacked_menu):
		stacked_menu.queue_free()
		stacked_menu = null

func _on_stacked_menu_action(command):
	if is_instance_valid(stacked_menu):
		stacked_menu.queue_free()
		stacked_menu = null
		request_process_command.rpc_id(1, command)

# why is _peers never used?
@rpc("authority", "reliable")
func announce_start_game(random_seed, level, _peers):
	state = State.STARTING
	$World/Map.init(random_seed, level)

	if not multiplayer.is_server():
		return

	# a new level - clear out the all objects from the last level except the Knights
	for group in ["Key", "Door", "Dweller", "DwellerSpawner", "Torch"]:
		for node in NodeUtils.get_nodes_in_group_for_node(self, group):
			node.queue_free()

	var key = load("res://scenes/key.tscn").instantiate()
	key.global_position = $World/Map.get_random_ground_position()
	$World/Replicated.add_child(key, true)

	var door = load("res://scenes/door.tscn").instantiate()
	door.init($World/Map.get_random_ground_position())
	$World/Replicated.add_child(door, true)

	for i in level.random.cursed_torches:
		var dweller_spawner = load("res://scenes/cursed_torch.tscn").instantiate()
		dweller_spawner.global_position = $World/Map.get_random_ground_position()
		$World/Replicated.add_child(dweller_spawner, true)

	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_LEFT_ATLAS_COORDS):
		var dweller_spawner = load("res://scenes/pipe.tscn").instantiate()
		dweller_spawner.global_position = $World/Map.map_to_local(pipe_tile)
		$World/Replicated.add_child(dweller_spawner, true)
	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_RIGHT_ATLAS_COORDS):
		var dweller_spawner = load("res://scenes/pipe.tscn").instantiate()
		dweller_spawner.global_position = $World/Map.map_to_local(pipe_tile)
		$World/Replicated.add_child(dweller_spawner, true)
	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_UP_ATLAS_COORDS):
		var dweller_spawner = load("res://scenes/pipe.tscn").instantiate()
		dweller_spawner.global_position = $World/Map.map_to_local(pipe_tile)
		$World/Replicated.add_child(dweller_spawner, true)
	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_DOWN_ATLAS_COORDS):
		var dweller_spawner = load("res://scenes/pipe.tscn").instantiate()
		dweller_spawner.global_position = $World/Map.map_to_local(pipe_tile)
		$World/Replicated.add_child(dweller_spawner, true)

	for i in level.random.torches:
		var torch = load("res://scenes/torch.tscn").instantiate()
		torch.global_position = $World/Map.get_random_ground_position()
		$World/Replicated.add_child(torch, true)

	if level.spawns.gosohs:
		$World/GosohTimer.start(level.timers.gosoh)
	else:
		$World/GosohTimer.stop()

	if level.spawns.skeles:
		$World/SkeleTimer.start(level.timers.skele)
	else:
		$World/SkeleTimer.stop()

	var knights = NodeUtils.get_nodes_in_group_for_node(self, "Knight")
	for knight in knights:
		knight.health = knight.max_health

	# the first Knight lands anywhere, then every View moves onto it, so everyone else spawns around it
	if not knights.is_empty():
		knights[0].position = $World/Map.get_random_ground_position()
		for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
			view.position = knights[0].position
		for knight in knights.slice(1):
			knight.position = get_spawn_position_for_peer(knight.peer_id)

	for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
		var center = get_knight_center_for_peer(view.peer_id)
		if center != null:
			view.position = center

@rpc("any_peer", "call_local", "reliable")
func request_spawn_knight(device_id):
	if not multiplayer.is_server():
		return

	if state != State.PLAYING:
		return

	var peer_id = multiplayer.get_remote_sender_id()
	var app = NodeUtils.get_first_ancestor_in_group_for_node(self, "App")
	if not app.get_peer_ids_for_match(match_id).has(peer_id):
		return

	var knights_for_peer = get_knights_for_peer(peer_id)

	# a peer's first knight goes into the slot they've held since joining,
	# any extra knight needs a free slot
	if not knights_for_peer.is_empty() and app.get_used_knight_slots(match_id) >= app.MAX_KNIGHTS:
		return

	# a client can send several requests before its first knight replicates back
	for knight in knights_for_peer:
		if knight.device_id == device_id:
			return

	var spawn_position = get_spawn_position_for_peer(peer_id)

	if get_view_for_peer(peer_id) == null:
		var view = load("res://scenes/helpers/view.tscn").instantiate()
		view.name = "View_%d" % peer_id
		view.position = spawn_position
		$World/Replicated.add_child(view, true)

	var knight = load("res://scenes/knight.tscn").instantiate()
	knight.init(peer_id, device_id, spawn_position)
	knight.entered_door.connect(_on_knight_entered_door, CONNECT_DEFERRED)
	knight.killed.connect(_on_knight_killed, CONNECT_DEFERRED)
	$World/Replicated.add_child(knight, true)


@rpc("any_peer", "call_local", "reliable")
func request_process_command(command):
	if not multiplayer.is_server():
		return

	if state != State.PLAYING:
		return

	var peer_id = multiplayer.get_remote_sender_id()

	var knights_for_peer = get_knights_for_peer(peer_id)

	for knight in knights_for_peer:
		if knight.device_id == command.device_id:
			match command.verb:
				"DROP":
					var object_group_name = command.object.to_pascal_case()
					for slot in knight.item_slots:
						if is_instance_valid(slot.item) and slot.item.is_in_group(object_group_name):
							# TODO: rename all those "collision_direction"s "recoil_direction"
							var recoil_direction = (knight.global_position - slot.item.global_position).normalized()
							slot.item.global_position -= 8.0 * recoil_direction
							slot.item = null
							return
				"GIVE":
					var object_group_name = command.object.to_pascal_case()
					for slot in knight.item_slots:
						if is_instance_valid(slot.item) and slot.item.is_in_group(object_group_name):
							for recipient in NodeUtils.get_nodes_in_group_for_node(self, "Knight"):
								if str(recipient.device_id) == command.location:
									for recipient_slot in recipient.item_slots:
										if recipient_slot.item == null:
											recipient_slot.item = slot.item
											slot.item = null
											return
				"DRINK":
					var object_group_name = command.object.to_pascal_case()
					for slot in knight.item_slots:
						if is_instance_valid(slot.item) and slot.item.is_in_group(object_group_name):
							slot.item.queue_free()
							slot.item = null
							if command.object == "CORDIAL":
								# TODO: have the knight handle this, including triggering some
								# animation and some shader flashes?
								knight.health = knight.max_health
								return

func _on_gosoh_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var dweller = load("res://scenes/gosoh.tscn").instantiate()
	var initial_global_position = get_random_position_around_map()
	dweller.init(initial_global_position)
	dweller.killed.connect(_on_dweller_killed)
	$World/Replicated.add_child(dweller, true)

	if randf() < 0.25:
		var item_name = null
		match randi() % 2:
			0:
				item_name = "cordial"
			1:
				item_name = "elixir"
		var item = load("res://scenes/%s.tscn" % item_name).instantiate()
		dweller.item_slots[0].item = item
		$World/Replicated.add_child(item, true)

func _on_skele_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var dweller = load("res://scenes/skele.tscn").instantiate()
	var initial_global_position = get_random_ground_position_outside_all_views()
	if initial_global_position == null:
		return
	dweller.init(initial_global_position)
	dweller.killed.connect(_on_dweller_killed)
	$World/Replicated.add_child(dweller, true)

func _on_dweller_killed():
	if not multiplayer.is_server():
		return

	score += 1
	for peer in NodeUtils.get_first_ancestor_in_group_for_node(self, "App").get_peer_ids_for_match(match_id):
		if peer == 1:
			continue
		announce_update_score.rpc_id(peer, score)

func _on_knight_entered_door():
	if not multiplayer.is_server():
		return

	campaign_level_number += 1
	for peer in NodeUtils.get_first_ancestor_in_group_for_node(self, "App").get_peer_ids_for_match(match_id):
		if peer == 1:
			continue
		announce_update_level.rpc_id(peer, campaign_level_number)

	emit_signal("door_entered")

func _on_knight_killed():
	if not multiplayer.is_server():
		return

	if get_living_knights().is_empty():
		emit_signal("all_knights_killed")

func get_random_position_in_map() -> Vector2:
	var map_size = $World/Map.get_map_size()
	var map_origin = $World/Map.get_map_origin()

	return Vector2(
		randf_range(map_origin.x, map_origin.x + map_size.x),
		randf_range(map_origin.y, map_origin.y + map_size.y)
	)

func get_random_position_around_map() -> Vector2:
	var margin = 64.0
	var map_size = $World/Map.get_map_size()
	var map_origin = $World/Map.get_map_origin()

	match randi() % 4:
		0: # top
			return Vector2(
				randf_range(map_origin.x - margin, map_origin.x + map_size.x + margin),
				map_origin.y - margin
			)
		1: # bottom
			return Vector2(
				randf_range(map_origin.x - margin, map_origin.x + map_size.x + margin),
				map_origin.y + map_size.y + margin
			)
		2: # left
			return Vector2(
				map_origin.x - margin,
				randf_range(map_origin.y - margin, map_origin.y + map_size.y + margin)
			)
		3: # right
			return Vector2(
				map_origin.x + map_size.x + margin,
				randf_range(map_origin.y - margin, map_origin.y + map_size.y + margin)
			)

	return map_origin

func get_random_ground_position_outside_all_views():
	for i in SPAWN_ATTEMPTS:
		var pos = $World/Map.get_random_ground_position()
		var pos_in_some_view = false
		for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
			if view.get_rect().has_point(pos):
				pos_in_some_view = true
				break
		if pos_in_some_view:
			continue
		else:
			return pos
	return null

@rpc("authority", "reliable")
func announce_update_score(new_score: int) -> void:
	score = new_score

@rpc("authority", "reliable")
func announce_update_level(new_campaign_level_number: int) -> void:
	campaign_level_number = new_campaign_level_number

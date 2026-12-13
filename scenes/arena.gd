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

const SPAWN_RADIUS = 128.0
const SPAWN_ATTEMPTS = 100

var state = State.VOID
var level = 1:
	set(value):
		level = value
		if is_node_ready():
			$World/CanvasLayer/MarginContainer/VBoxContainer/LevelLabel.text = "LEVEL: %d" % level
var score = 0:
	set(value):
		score = value
		if is_node_ready():
			$World/CanvasLayer/MarginContainer/VBoxContainer/ScoreLabel.text = "SCORE: %d" % score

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
	var knights = get_knights_to_center_on(peer_id)
	if knights.is_empty():
		return $World/Map.get_random_ground_position()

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
		var center = get_knight_center_for_peer(multiplayer.get_unique_id())
		# with no Knights in the arena yet, the camera just stays where it is
		if center != null:
			$World/Camera2D.global_position = center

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

func _input(event):
	if event is InputEventJoypadButton:
		if event.button_index == JOY_BUTTON_START:
			for knight in NodeUtils.get_nodes_in_group_for_node(self, "Knight"):
				if knight.device_id == event.device and knight.peer_id == multiplayer.get_unique_id():
					return

			request_spawn_knight.rpc_id(1, event.device)

	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_ENTER:
			for knight in NodeUtils.get_nodes_in_group_for_node(self, "Knight"):
				if knight.device_id == -1 and knight.peer_id == multiplayer.get_unique_id():
					return

			request_spawn_knight.rpc_id(1, -1)

@rpc("authority", "reliable")
func announce_start_game(random_seed, _peers):
	state = State.STARTING
	$World/Map.init(random_seed)

	if not multiplayer.is_server():
		return

	# a new level - clear out the all objects from the last level except the Knights
	for group in ["Key", "Door", "Gosoh"]:
		for node in NodeUtils.get_nodes_in_group_for_node(self, group):
			node.queue_free()

	var key = load("res://scenes/key.tscn").instantiate()
	key.global_position = $World/Map.get_random_ground_position()
	$World/Replicated.add_child(key, true)

	var door = load("res://scenes/door.tscn").instantiate()
	door.init($World/Map.get_random_ground_position())
	$World/Replicated.add_child(door, true)

	for knight in NodeUtils.get_nodes_in_group_for_node(self, "Knight"):
		knight.position = get_spawn_position_for_peer(knight.peer_id)
		knight.health = knight.max_health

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

	var knight = load("res://scenes/knight.tscn").instantiate()
	knight.init(peer_id, device_id, get_spawn_position_for_peer(peer_id))
	knight.entered_door.connect(_on_knight_entered_door, CONNECT_DEFERRED)
	knight.killed.connect(_on_knight_killed, CONNECT_DEFERRED)
	$World/Replicated.add_child(knight, true)

func _on_gosoh_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var gosoh = load("res://scenes/gosoh.tscn").instantiate()
	var initial_global_position = get_random_position_around_map()
	var initial_velocity = (get_random_position_in_map() - initial_global_position).normalized() * 50.0
	gosoh.init(initial_global_position, initial_velocity)
	gosoh.killed.connect(_on_gosoh_killed)
	var living_knights = get_living_knights()
	if not living_knights.is_empty():
		gosoh.target = living_knights.pick_random()
	$World/Replicated.add_child(gosoh, true)

func _on_gosoh_killed():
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

	level += 1
	for peer in NodeUtils.get_first_ancestor_in_group_for_node(self, "App").get_peer_ids_for_match(match_id):
		if peer == 1:
			continue
		announce_update_level.rpc_id(peer, level)

	emit_signal("door_entered")

func _on_knight_killed():
	if not multiplayer.is_server():
		return

	if get_living_knights().is_empty():
		emit_signal("all_knights_killed")

func get_random_position_in_map() -> Vector2:
	var size = $World/Map.get_map_size()
	var origin = $World/Map.get_map_origin()

	return Vector2(
		randf_range(origin.x, origin.x + size.x),
		randf_range(origin.y, origin.y + size.y)
	)

func get_random_position_around_map() -> Vector2:
	var margin = 64.0
	var size = $World/Map.get_map_size()
	var origin = $World/Map.get_map_origin()

	match randi() % 4:
		0: # top
			return Vector2(
				randf_range(origin.x - margin, origin.x + size.x + margin),
				origin.y - margin
			)
		1: # bottom
			return Vector2(
				randf_range(origin.x - margin, origin.x + size.x + margin),
				origin.y + size.y + margin
			)
		2: # left
			return Vector2(
				origin.x - margin,
				randf_range(origin.y - margin, origin.y + size.y + margin)
			)
		3: # right
			return Vector2(
				origin.x + size.x + margin,
				randf_range(origin.y - margin, origin.y + size.y + margin)
			)

	return origin

@rpc("authority", "reliable")
func announce_update_score(new_score: int) -> void:
	score = new_score

@rpc("authority", "reliable")
func announce_update_level(new_level: int) -> void:
	level = new_level
